#!/usr/bin/env bash
# The Forms server (WebLogic 12.2.1.4 + Forms 12.2.1.19) in an x86 Docker container, ofc-forms,
# on the same Docker network as the dev DB stack. Docker Desktop runs it through Rosetta.
#   ./server.sh up       first time: build the OS image, install the Oracle home into the
#                        ofc-forms-u01 volume (from install/media/), create the domain, start it
#   ./server.sh start    start the container and WebLogic (after a Docker / Mac restart)
#   ./server.sh stop | shell | logs
# Needs: ../stack.sh up (DB ofc-db-dev) and, for a fresh install, these in install/media/:
#   jdk-8u511-linux-x64.tar.gz  fmw_12.2.1.4.0_infrastructure_Disk1_1of1.zip  V1033708-01.zip
# The client then connects to http://127.0.0.1:9001 (./run-client.sh).
set -euo pipefail
cd "$(dirname "$0")"
STACK=${STACK:-dev}
C=ofc-forms
IMAGE=localhost/ofc-forms-os:8
DB_HOSTPORT=ofc-db-$STACK:1521   # the DB container's name on the stack network: no host port baked in

running() { [ "$(docker inspect -f '{{.State.Running}}' $C 2>/dev/null)" = true ]; }

create() {
  docker image inspect $IMAGE >/dev/null 2>&1 || docker build --platform linux/amd64 -t $IMAGE install
  docker inspect $C >/dev/null 2>&1 || docker create --name $C --hostname forms --platform linux/amd64 \
    --network ofc-$STACK -p 127.0.0.1:9001:9001 -p 127.0.0.1:7001:7001 \
    -v ofc-forms-u01:/u01 -v "$PWD/install/media:/install:ro" -v "$PWD/install:/opt/ofc-install:ro" \
    $IMAGE >/dev/null
  running || docker start $C >/dev/null
}

as_oracle() { docker exec -u oracle -e DB_HOSTPORT=$DB_HOSTPORT $C bash -c "$*"; }

case ${1:-help} in
  up)
    create
    docker exec $C bash /opt/ofc-install/install-oracle-home.sh
    if as_oracle "test -d /u01/oracle/domains/forms_domain"; then
      as_oracle "/opt/ofc-install/setup-domain.sh start"
    else
      # an Oracle home copied from another box still carries its old domain's apps dir and registry
      as_oracle "rm -rf /u01/oracle/middleware/user_projects/applications/forms_domain /u01/oracle/middleware/domain-registry.xml"
      as_oracle "/opt/ofc-install/setup-domain.sh all"
    fi ;;
  start) create; as_oracle "/opt/ofc-install/setup-domain.sh start" ;;
  stop)  docker stop -t 30 $C ;;
  shell) docker exec -it -u oracle $C bash ;;
  logs)  as_oracle "tail -n 50 /u01/oracle/domains/forms_domain/admin.out /u01/oracle/domains/forms_domain/wls_forms.out" ;;
  *) sed -n '2,11p' "$0" ;;
esac

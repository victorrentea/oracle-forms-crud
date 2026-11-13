# The x86 Oracle Linux 8 box the Forms server runs in (WebLogic 12.2.1.4 + Forms 12.2.1.19).
# Oracle software is NOT baked in: it lives in the ofc-forms-u01 volume, installed once by
# install-oracle-home.sh from the installers in forms/install/media/ (mounted at /install).
# On Apple Silicon, Docker Desktop runs it through Rosetta.
FROM --platform=linux/amd64 oraclelinux:8
RUN dnf -y install binutils bzip2-devel dejavu-sans-fonts expat-devel fontconfig fontconfig-devel \
      freetype freetype-devel gcc gcc-c++ glibc-devel hostname ksh libICE libICE-devel libSM libSM-devel \
      libX11 libX11-devel libXau libXau-devel libXext libXext-devel libXft libXft-devel libXi libXmu \
      libXmu-devel libXp libXp-devel libXrender libXrender-devel libXt libXt-devel libXtst libXv \
      libaio libaio-devel libjpeg-turbo libjpeg-turbo-devel libnsl libpng libpng-devel libstdc++-devel \
      libuuid-devel libxcb libxcb-devel libxcrypt-devel make motif motif-devel procps-ng sysstat unzip \
      which xorg-x11-server-utils xorg-x11-utils xorg-x11-xauth xorg-x11-xbitmaps xz zlib-devel \
 && dnf clean all \
 && groupadd -g 1000 oinstall && useradd -u 1000 -g oinstall -m oracle
CMD ["sleep", "infinity"]

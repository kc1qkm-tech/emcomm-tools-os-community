#!/bin/bash
# Author  : to_debian
# Date    : 3 December 2026
# Purpose : Install CommStat (JS8Call STATREPs and situational awareness)
#
# CommStat is GPL-3.0 (https://commstat.app/). EmComm Tools applies
# commstat-etc.patch; see the header of that file for the changes.
set -e
trap 'last_command=$current_command; current_command=$BASH_COMMAND' DEBUG
trap 'et-log "\"${last_command}\" command failed with exit code $?."' ERR

. ./env.sh

APP="commstat"
VERSION="5.9.2"
FILE="${APP}-${VERSION}.zip"
URL="https://commstat.app/downloads/${FILE}"
SHA256="24dfdd8bdb437762b66a36eb4f9dcc8efac334402f1027653b1b4bdc2b01821c"
INSTALL_DIR="/opt/${APP}-${VERSION}"
LINK_PATH="/opt/${APP}"

# The one Python module Debian 12 does not package.
MAIDENHEAD="maidenhead==1.8.0"
MAIDENHEAD_SHA256="ddc33fb370e0c3ce917be6040474ecb4c27ccc33b3dc9348536b73b5884bb68a"

et-log "Installing CommStat ${VERSION} dependencies..."
apt install -y \
  python3-pyqt5 \
  python3-pyqt5.qtwebengine \
  python3-pyqt5.qtmultimedia \
  libqt5multimedia5-plugins \
  python3-tk \
  python3-folium \
  python3-branca \
  python3-pandas \
  python3-numpy \
  python3-certifi \
  python3-enchant \
  python3-venv \
  unzip \
  patch

[ ! -e ${ET_DIST_DIR} ] && mkdir -v ${ET_DIST_DIR}

if [ ! -e ${ET_DIST_DIR}/${FILE} ]; then
  et-log "Downloading CommStat: ${URL}"
  curl -s -L -f -o ${ET_DIST_DIR}/${FILE} ${URL}
else
  et-log "${FILE} already downloaded. Skipping..."
fi

echo "${SHA256}  ${ET_DIST_DIR}/${FILE}" | sha256sum -c -

[[ -e ${INSTALL_DIR} ]] && rm -rf ${INSTALL_DIR}
mkdir -v -p ${INSTALL_DIR}
unzip -q ${ET_DIST_DIR}/${FILE} -d ${INSTALL_DIR}

et-log "Applying EmComm Tools changes to CommStat..."
patch -d ${INSTALL_DIR} -p1 < ./commstat-etc.patch

# Debian's Python packages plus the pinned maidenhead module.
python3 -m venv --system-site-packages ${INSTALL_DIR}/venv
REQS=$(mktemp)
echo "${MAIDENHEAD} --hash=sha256:${MAIDENHEAD_SHA256}" > ${REQS}
${INSTALL_DIR}/venv/bin/pip install --no-deps --only-binary=:all: --require-hashes -r ${REQS}
rm -f ${REQS}

chmod -R a+rX ${INSTALL_DIR}

[[ -e ${LINK_PATH} ]] && rm ${LINK_PATH}
ln -v -s ${INSTALL_DIR} ${LINK_PATH}

cp -v ${INSTALL_DIR}/radiation-32.png /usr/share/pixmaps/radiation-32.png
cp -v ../overlay/usr/share/applications/commstat.desktop /usr/share/applications/

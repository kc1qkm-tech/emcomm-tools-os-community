#!/bin/bash
# Author  : to_debian
# Date    : 3 December 2026
# Purpose : Install OpenHamClock (ham radio dashboard, single-file build)
#
# OpenHamClock is MIT licensed (https://github.com/accius/openhamclock).
# et-openhamclock runs it per user, on this computer only.
set -e
trap 'last_command=$current_command; current_command=$BASH_COMMAND' DEBUG
trap 'et-log "\"${last_command}\" command failed with exit code $?."' ERR

. ./env.sh

APP="openhamclock"
VERSION="26.11.2"
FILE="${APP}-v${VERSION}-linux-x64.tar.gz"
URL="https://github.com/accius/openhamclock/releases/download/v${VERSION}/${FILE}"
SHA256="58909155d09a4c0671d309cff77cd96d45ad568a5785792ffc64eb28530c3175"
INSTALL_DIR="/opt/${APP}-${VERSION}"
LINK_PATH="/opt/${APP}"

[ ! -e ${ET_DIST_DIR} ] && mkdir -v ${ET_DIST_DIR}

if [ ! -e ${ET_DIST_DIR}/${FILE} ]; then
  et-log "Downloading OpenHamClock: ${URL}"
  curl -s -L -f -o ${ET_DIST_DIR}/${FILE} ${URL}
else
  et-log "${FILE} already downloaded. Skipping..."
fi

echo "${SHA256}  ${ET_DIST_DIR}/${FILE}" | sha256sum -c -

[[ -e ${INSTALL_DIR} ]] && rm -rf ${INSTALL_DIR}
mkdir -v -p ${INSTALL_DIR}
tar -C ${INSTALL_DIR} -xzf ${ET_DIST_DIR}/${FILE}
chown -R root:root ${INSTALL_DIR}
chmod 755 ${INSTALL_DIR}/${APP}
chmod 644 ${INSTALL_DIR}/README.txt

[[ -e ${LINK_PATH} ]] && rm ${LINK_PATH}
ln -v -s ${INSTALL_DIR} ${LINK_PATH}

cp -v ../overlay/usr/share/applications/openhamclock.desktop /usr/share/applications/

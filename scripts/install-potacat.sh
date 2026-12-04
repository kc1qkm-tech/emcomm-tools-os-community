#!/bin/bash
# Author  : to_debian
# Date    : 3 December 2026
# Purpose : Install POTACAT (spots, rig control, ECHOCAT remote access)
#
# POTACAT is GPL-3.0 (https://github.com/Waffleslop/POTACAT). The menu
# entry runs et-potacat, which presets privacy settings on first start and
# requires a token for ECHOCAT access from the local network. A firewall rule
# (et-potacat-lan-only.service) drops ECHOCAT connections from non-private
# addresses.
set -e
trap 'last_command=$current_command; current_command=$BASH_COMMAND' DEBUG
trap 'et-log "\"${last_command}\" command failed with exit code $?."' ERR

. ./env.sh

APP="potacat"
VERSION="1.14.9"
FILE="${APP}_${VERSION}_amd64.deb"
URL="https://github.com/Waffleslop/POTACAT/releases/download/v${VERSION}/${FILE}"
SHA256="b40506f480b20a3cf4d1293fa1c2f4b63dfb88b32a7c0b554967d8eb0fe047d7"

[ ! -e ${ET_DIST_DIR} ] && mkdir -v ${ET_DIST_DIR}

if [ ! -e ${ET_DIST_DIR}/${FILE} ]; then
  et-log "Downloading POTACAT: ${URL}"
  curl -s -L -f -o ${ET_DIST_DIR}/${FILE} ${URL}
else
  et-log "${FILE} already downloaded. Skipping..."
fi

echo "${SHA256}  ${ET_DIST_DIR}/${FILE}" | sha256sum -c -

apt install -y ${ET_DIST_DIR}/${FILE}

# ECHOCAT (TCP 7300) from this computer and private networks only.
mkdir -p /etc/emcomm-tools
cp -v ../overlay/etc/emcomm-tools/potacat-lan-only.nft /etc/emcomm-tools/
cp -v ../overlay/etc/systemd/system/et-potacat-lan-only.service /etc/systemd/system/
systemctl enable et-potacat-lan-only.service

# Launch through et-potacat (keeps %U for potacat:// links).
for desktop in /usr/share/applications/potacat*.desktop; do
  [[ -e "${desktop}" ]] || continue
  sed -i 's|^Exec=.*|Exec=/opt/emcomm-tools/bin/et-potacat %U|' "${desktop}"
  et-log "Updated ${desktop} to launch et-potacat"
done

#!/bin/bash
# Author  : to_debian
# Date    : 3 December 2026
# Purpose : Install FreeDV (HF digital voice)
#
# Debian 12 package, pinned by the build's Debian snapshot. The menu entry
# runs et-freedv, which stops other EmComm Tools modems and sets up the radio's
# audio interface first.
set -e
trap 'last_command=$current_command; current_command=$BASH_COMMAND' DEBUG
trap 'et-log "\"${last_command}\" command failed with exit code $?."' ERR

. ./env.sh

et-log "Installing FreeDV (HF digital voice)..."
apt install -y freedv

for desktop in /usr/share/applications/*freedv*.desktop; do
  [[ -e "${desktop}" ]] || continue
  sed -i 's|^Exec=.*|Exec=/opt/emcomm-tools/bin/et-freedv|' "${desktop}"
  et-log "Updated ${desktop} to launch et-freedv"
done

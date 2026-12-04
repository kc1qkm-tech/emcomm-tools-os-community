#!/bin/bash
# Author  : to_debian
# Date    : 3 December 2026
# Purpose : Install QSSTV (slow-scan TV)
#
# Debian 12 package, pinned by the build's Debian snapshot. The menu entry
# runs et-qsstv, which stops other EmComm Tools modems and sets up the radio's
# audio interface first.
set -e
trap 'last_command=$current_command; current_command=$BASH_COMMAND' DEBUG
trap 'et-log "\"${last_command}\" command failed with exit code $?."' ERR

. ./env.sh

et-log "Installing QSSTV (slow-scan TV)..."
apt install -y qsstv

for desktop in /usr/share/applications/*qsstv*.desktop; do
  [[ -e "${desktop}" ]] || continue
  sed -i 's|^Exec=.*|Exec=/opt/emcomm-tools/bin/et-qsstv|' "${desktop}"
  et-log "Updated ${desktop} to launch et-qsstv"
done

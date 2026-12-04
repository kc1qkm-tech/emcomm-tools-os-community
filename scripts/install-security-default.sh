#!/bin/bash
# Author  : to_debian
# Date    : 4 December 2026
# Purpose : Apply EmComm Tools' default security level on first boot
#
# et-harden-default.service runs et-harden strong once per system (the live
# session on each boot). Users change level with ~/add-ons/security.
set -e
trap 'last_command=$current_command; current_command=$BASH_COMMAND' DEBUG
trap 'et-log "\"${last_command}\" command failed with exit code $?."' ERR

. ./env.sh

et-log "Enabling the default security level (strong) on first boot..."
cp -v ../overlay/etc/systemd/system/et-harden-default.service /etc/systemd/system/
systemctl enable et-harden-default.service

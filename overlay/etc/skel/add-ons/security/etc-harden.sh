#!/bin/bash
#
# Date    : 14 November 2026
# Purpose : Opt-in security hardening for EmComm Tools, in three levels.
#           Run again any time to change level; "undo" restores ETC's defaults.
#
#   basic        Remote access: SSH on (hardened, rate-limited); et-api, map
#                tiles and POTACAT's ECHOCAT (phone/browser, token required)
#                reachable from the local network. Firewall on.
#   strong       No remote access: SSH off; et-api and map tiles listen on
#                this machine only. Firewall on; only Reticulum peers on the
#                local network get in.
#   locked-down  Strong, plus: nothing gets in (Reticulum's local-network
#                discovery too), network discovery (avahi), printer
#                discovery (cups-browsed) and GNOME remote desktop off.
#
# All levels: rigctld listens on this machine only. Radio control and modem
# ports (rigctld, Direwolf, ARDOP) are never opened in the firewall; the modems
# have no listen-address option, so the firewall is what protects them.

SSHD_CONF=/etc/ssh/sshd_config.d/etc-hardening.conf
LAN_NETS="10.0.0.0/8 172.16.0.0/12 192.168.0.0/16"
LAN_NETS6="fe80::/10 fc00::/7"
EXTRA_SERVICES="avahi-daemon.service avahi-daemon.socket cups-browsed.service"
# Wrappers that add a listen address, found first through PATH by ETC's
# services. Drop-ins set that PATH (and et-api's address).
SHIM_DIR=/usr/local/lib/etc-harden/bin
SHIM_PATH="${SHIM_DIR}:/opt/emcomm-tools/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
DROPIN=etc-harden.conf
RIGCTLD_DROPIN_DIR=/etc/systemd/system/rigctld.service.d
API_DROPIN_DIR=/etc/systemd/user/et-service-et-api.service.d
TILES_DROPIN_DIR=/etc/systemd/user/et-service-mbtileserver.service.d

usage() {
  echo "usage: $(basename "$0") [basic | strong | locked-down | undo | status]"
  echo "  No argument: asks which level."
}

[ $EUID -ne 0 ] && exec sudo "$0" "$@"

ask_level() {
  if command -v dialog >/dev/null; then
    LEVEL=$(dialog --clear --title "EmComm Tools security" --menu \
      "Select a security level:" 14 76 3 \
      basic       "Remote access: SSH on, map and et-api on local network" \
      strong      "No remote access: SSH off, firewall blocks incoming" \
      locked-down "Strong, plus no Reticulum LAN discovery, no avahi/cups" \
      3>&1 1>&2 2>&3)
    rc=$?
    tput sgr 0 && clear
    [ $rc -ne 0 ] && { echo "Nothing changed."; exit 1; }
  else
    echo "1) basic  2) strong  3) locked-down"
    read -r -p "Security level [2]: " n
    case "${n:-2}" in 1) LEVEL=basic ;; 2) LEVEL=strong ;; 3) LEVEL=locked-down ;; *) exit 1 ;; esac
  fi
}

harden_ssh() {
  mkdir -p /etc/ssh/sshd_config.d
  cat > "${SSHD_CONF}" <<'EOF'
# ETC hardening (~/add-ons/security/etc-harden.sh). After adding your public
# key to ~/.ssh/authorized_keys, consider: PasswordAuthentication no
PermitRootLogin no
PermitEmptyPasswords no
MaxAuthTries 3
LoginGraceTime 30
X11Forwarding no
AllowAgentForwarding no
ClientAliveInterval 300
ClientAliveCountMax 2
EOF
  chmod 644 "${SSHD_CONF}"
}

# Ubuntu 22.10 (r7) starts SSH through ssh.socket; Debian through ssh.service.
ssh_on() {
  if grep -q '^ID=ubuntu' /etc/os-release && [ -e /lib/systemd/system/ssh.socket ]; then
    systemctl enable --now ssh.socket >/dev/null 2>&1
  else
    systemctl enable --now ssh.service >/dev/null 2>&1
  fi
  systemctl try-reload-or-restart ssh.service 2>/dev/null
}

# Open SSH sessions stay connected; no new ones.
ssh_off() {
  systemctl disable --now ssh.service ssh.socket >/dev/null 2>&1
}

extras_off() { systemctl disable --now ${EXTRA_SERVICES} gnome-remote-desktop.service >/dev/null 2>&1; }
extras_on()  { for u in ${EXTRA_SERVICES}; do systemctl enable --now "$u" >/dev/null 2>&1; done; }

make_shim() {   # make_shim <program> <listen-address option...>
  local name="$1"; shift
  local real
  real=$(PATH=/usr/local/bin:/usr/bin:/bin command -v "${name}") || return 0
  mkdir -p "${SHIM_DIR}"
  printf '#!/bin/sh\n# etc-harden: listen on this machine only\nexec %s %s "$@"\n' "${real}" "$*" > "${SHIM_DIR}/${name}"
  chmod 755 "${SHIM_DIR}/${name}"
}

write_dropin() {   # write_dropin <dir> <lines...>
  local dir="$1"; shift
  mkdir -p "${dir}"
  printf '[Service]\n' > "${dir}/${DROPIN}"
  printf '%s\n' "$@" >> "${dir}/${DROPIN}"
}

# Restart a service only if it's running, so new settings apply.
restart_services() {
  systemctl daemon-reload
  systemctl try-restart rigctld.service 2>/dev/null
  for uid in $(loginctl list-users --no-legend 2>/dev/null | awk '{print $1}'); do
    u=$(id -nu "${uid}" 2>/dev/null) || continue
    systemctl --user -M "${u}@" daemon-reload 2>/dev/null
    systemctl --user -M "${u}@" try-restart et-service-et-api.service et-service-mbtileserver.service 2>/dev/null
  done
}

local_only() {   # local_only basic|all
  make_shim rigctld -T 127.0.0.1
  write_dropin "${RIGCTLD_DROPIN_DIR}" "Environment=PATH=${SHIM_PATH}"
  if [ "$1" = "all" ]; then
    make_shim mbtileserver --host 127.0.0.1
    write_dropin "${TILES_DROPIN_DIR}" "Environment=PATH=${SHIM_PATH}"
    write_dropin "${API_DROPIN_DIR}" "Environment=SERVER_ADDRESS=127.0.0.1"
  else
    rm -f "${SHIM_DIR}/mbtileserver" "${TILES_DROPIN_DIR}/${DROPIN}" "${API_DROPIN_DIR}/${DROPIN}"
  fi
  restart_services
}

local_only_off() {
  rm -rf "${SHIM_DIR%/bin}"
  rm -f "${RIGCTLD_DROPIN_DIR}/${DROPIN}" "${TILES_DROPIN_DIR}/${DROPIN}" "${API_DROPIN_DIR}/${DROPIN}"
  rmdir --ignore-fail-on-non-empty "${RIGCTLD_DROPIN_DIR}" "${TILES_DROPIN_DIR}" "${API_DROPIN_DIR}" 2>/dev/null
  restart_services
}

firewall() {
  if ! command -v ufw >/dev/null; then
    echo "Installing ufw (needs internet)..."
    apt-get -o DPkg::Lock::Timeout=300 install -y ufw >/dev/null || { echo "Can't install ufw."; exit 1; }
  fi
  ufw --force reset >/dev/null
  ufw default deny incoming >/dev/null
  ufw default allow outgoing >/dev/null
  case "$1" in
    basic)
      ufw limit ssh comment 'SSH' >/dev/null
      for net in ${LAN_NETS}; do
        ufw allow proto tcp from "${net}" to any port 1981,1982 comment 'et-api, map tiles (LAN)' >/dev/null
      done
      # POTACAT's ECHOCAT (token required; et-potacat-lan-only.service also
      # limits it to local addresses).
      for net in ${LAN_NETS} ${LAN_NETS6}; do
        ufw allow proto tcp from "${net}" to any port 7300 comment 'POTACAT ECHOCAT (LAN)' >/dev/null
      done
      ;;&
    basic|strong)
      # Reticulum AutoInterface: peers on the local network (IPv6 link-local).
      ufw allow proto udp from fe80::/10 to any port 29716,42671 comment 'Reticulum (LAN)' >/dev/null
      ;;
  esac
  ufw --force enable >/dev/null
  systemctl enable ufw.service >/dev/null 2>&1
}

show_status() {
  echo "SSH: service $(systemctl is-enabled ssh.service 2>/dev/null)/$(systemctl is-active ssh.service 2>/dev/null), socket $(systemctl is-enabled ssh.socket 2>/dev/null)/$(systemctl is-active ssh.socket 2>/dev/null)"
  [ -f "${SSHD_CONF}" ] && echo "SSH hardening: on" || echo "SSH hardening: off"
  for u in avahi-daemon.service cups-browsed.service; do
    echo "${u%.service}: $(systemctl is-active "$u" 2>/dev/null)"
  done
  [ -f "${RIGCTLD_DROPIN_DIR}/${DROPIN}" ] && echo "rigctld: this machine only" || echo "rigctld: all interfaces"
  [ -f "${API_DROPIN_DIR}/${DROPIN}" ] && echo "et-api, map tiles: this machine only" || echo "et-api, map tiles: all interfaces"
  command -v ufw >/dev/null && ufw status || echo "Firewall: ufw not installed"
}

LEVEL="$1"
[ -z "${LEVEL}" ] && ask_level

case "${LEVEL}" in
  basic)
    harden_ssh; ssh_on; extras_on; local_only basic; firewall basic
    echo "Security level: basic (SSH on, rate-limited; et-api and maps on the local network; rigctld on this machine only)."
    ;;
  strong)
    harden_ssh; ssh_off; extras_on; local_only all; firewall strong
    echo "Security level: strong (SSH off; et-api, maps and rigctld on this machine only; incoming blocked except Reticulum on the local network)."
    ;;
  locked-down)
    harden_ssh; ssh_off; extras_off; local_only all; firewall locked-down
    echo "Security level: locked-down (SSH off; et-api, maps and rigctld on this machine only; all incoming blocked; avahi, cups-browsed, remote desktop off)."
    ;;
  undo)
    # ETC's Debian build ships with SSH off; basic turns it on.
    rm -f "${SSHD_CONF}"
    ssh_off; extras_on; local_only_off
    command -v ufw >/dev/null && ufw --force reset >/dev/null && ufw --force disable >/dev/null
    echo "Back to ETC defaults: SSH off, firewall off."
    exit 0
    ;;
  status)
    show_status
    exit 0
    ;;
  *)
    usage
    exit 1
    ;;
esac

cat <<'EOF'

To let another machine reach an ETC service, open its port, for example:
  sudo ufw allow 8010/tcp    # LinBPQ telnet
Ports: et-api 1981, map tiles 1982, rigctld 4532, Direwolf 8000/8001,
ARDOP 8515, LinBPQ 8010/8012, dump1090 1090, POTACAT ECHOCAT 7300.
EOF

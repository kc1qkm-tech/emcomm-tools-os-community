# Security add-on

Hardens SSH, limits which apps listen on the network, and turns on the
firewall. **strong** is applied once on first boot; run this to change level.

```bash
cd ~/add-ons/security
./etc-harden.sh          # asks for a level
./etc-harden.sh strong   # or: basic, locked-down
./etc-harden.sh status
./etc-harden.sh undo     # back to ETC defaults (SSH off, firewall off)
```

| Level | SSH | Listen on this machine only | Firewall lets in | Also |
|---|---|---|---|---|
| basic | On, rate-limited | rigctld | SSH; et-api, map tiles and POTACAT's ECHOCAT from the local network; Reticulum on the local network | |
| strong (default) | Off | rigctld, et-api, map tiles | Reticulum and POTACAT's ECHOCAT on the local network | |
| locked-down | Off | rigctld, et-api, map tiles | Nothing | Network and printer discovery (avahi, cups-browsed) and GNOME remote desktop off |

All levels: SSH hardened (no root login, 3 tries, no X11 forwarding) and
outgoing traffic allowed. Radio control and modem ports (rigctld, Direwolf,
ARDOP) are never opened. To open a port yourself: `sudo ufw allow <port>/tcp`.

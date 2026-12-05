# EmComm Tools: Additional Apps Guide

This guide covers what this build adds to EmComm Tools: one-click receive
for nets and broadcasts, CommStat, OpenHamClock, POTACAT, FreeDV, QSSTV, a
flamp preset and security that is on by default.

Before you start:

- Set your callsign and grid with `et-user`.
- Connect the radio (CAT and audio over USB). The examples use a Yaesu
  FT-991A, but any radio that ETC supports works.

## One-click receive

Receive a net or broadcast without setting up fldigi, flmsg, flamp, JS8Call
or QSSTV yourself. Pick an entry in the applications menu and leave the
radio on. The app opens with **transmit disabled**, tunes the radio, waits
for the start time and saves what it hears to your Desktop. A notification
tells you the result.

Your normal fldigi, JS8Call and QSSTV settings are not changed.

### Menu entries

| Menu entry | When | What you get |
|---|---|---|
| Receive AmRRON AIB | Mondays, 2000Z on 14.110, then 2015Z on 7.110 | The brief, PGP-checked, in `~/Desktop/AIB/<date>/` |
| Receive GhostNet JS8 | Thursday nights, 0100Z Friday, 7.107 | Messages to @GHOSTNET and @GSTFLASH in `~/Desktop/GhostNet/<date>/` |
| Receive GhostNet RTTY | Thursday nights, 0200Z Friday, 7.077 | The RTTY text in `~/Desktop/GhostNet/<date>/` |
| Receive ISS SSTV | Now, for 2 hours, 145.800 FM | Pictures in `~/Desktop/SSTV/<date>/` |
| Receive SSTV (20 m) | Now, for 1 hour, 14.230 | Pictures in `~/Desktop/SSTV/<date>/` |
| Stop Receiving | Any time | Ends the session early and keeps what arrived |

Start a scheduled entry any time before its window on the same day. It
waits, then listens. If the window is over or it is the wrong day, a
notification says so.

**AIB:** a readable text copy of the brief opens when it arrives. The
notification says whether the signature from AmRRON Actual is good.

**GhostNet:** a message to @GSTFLASH raises an urgent notification.

**ISS SSTV:** the ISS sends pictures only during ARISS events (see
ariss.org) and only while it passes overhead. Check a pass time with ETC's
satellite prediction first.

### More sources from the terminal

```bash
et-net-rx list                          # every source and its schedule
et-net-rx receive w1aw-digital-1800     # start one
et-net-rx stop                          # end early, keep what arrived
```

| Source | When | Frequency |
|---|---|---|
| `w1aw-digital-1800` | Monday to Friday, 6 pm Eastern | 7.095 |
| `w1aw-digital-2100` | Monday to Friday, 9 pm Eastern | 3.5975 |
| `ghostnet-na-eur-js8` | Saturdays 1800Z | 14.107 |
| `ghostnet-na-aus-js8` | Saturdays 1200Z (20 m), 1330Z (80 m) | 14.107, 3.575 |
| `sstv-40m` | Now, for 1 hour | 7.171 |
| `sstv-80m` | Now, for 1 hour | 3.845 |
| `dsstv-20m` | Now, for 1 hour (digital SSTV) | 14.233 |

W1AW sources capture the first digital mode of the day: RTTY on Monday and
Thursday, BPSK31 on Tuesday and Friday, MFSK16 on Wednesday. Times follow
Eastern time, including daylight saving.

### Rebroadcasts and other frequencies

Listen now on another frequency, with a source's settings:

```bash
et-aib listen 7.110 30                      # AIB rebroadcast: MHz, minutes
et-net-rx listen w1aw-digital-1800 14.095 30
```

### Checking and reading a file yourself

```bash
et-aib verify ~/Desktop/AIB/<date>/<file>.k2s   # check the PGP signature
et-aib read ~/Desktop/AIB/<date>/<file>.k2s     # write a plain text copy
```

### Adding your own source

Copy a file from `/opt/emcomm-tools/conf/net-rx.d/` to
`~/.config/emcomm-tools/net-rx.d/`, rename it and edit it. A file there
with the same name as a system source replaces it. It then appears in
`et-net-rx list`.

## CommStat

JS8Call status reports (STATREPs) and situational awareness. Open
**CommStat** from the menu.

- Callsign, grid, a connection to this computer's JS8Call and your JS8Call
  groups are filled in on first start.
- Start JS8Call first, so CommStat can connect to it.
- Starts Off-Grid, without internet features.
- Automatic acknowledgements of STATREPs are off. Turn them on in Settings
  if your net wants them.
- The "Live Better" tab is removed. Updates come with new EmComm Tools
  builds, not from inside the app.

Your database and settings are kept in
`~/.local/share/emcomm-tools/commstat` and survive CommStat updates.

## OpenHamClock

A dashboard with DX spots, space weather, propagation, satellites and an
EmComm view. Open **OpenHamClock** from the menu; it opens in the browser
at `http://localhost:3001`. Callsign and grid are filled in on first start.
It needs internet for live data.

It can be reached from this computer only. To stop it:

```bash
et-openhamclock stop
et-openhamclock status
```

## POTACAT

Parks on the Air and other activation spots with rig control, and ECHOCAT:
use the radio from a phone or tablet on your home network.

Open **POTACAT** from the menu. On first start, usage statistics and the
update check are turned off and ECHOCAT is turned on with a token.

**Using ECHOCAT from a phone or tablet:**

1. Connect the phone to the same network as this computer.
2. Find this computer's address: `hostname -I`
3. Open `https://<address>:7300` on the phone, or pair the ECHOCAT app.
4. Enter the token shown in POTACAT under **Settings > ECHOCAT**, or scan
   the QR code there.

ECHOCAT always needs a token of at least 16 characters; a shorter one is
replaced on the next start. A firewall rule blocks ECHOCAT from outside
your local network.

## FreeDV and QSSTV

**FreeDV** is HF digital voice. **QSSTV** sends and receives slow-scan TV
pictures. Open them from the menu. Other ETC modems are stopped first, so
the audio interface is free.

Set each up once:

| | Rig control | Audio |
|---|---|---|
| FreeDV | Tools > Easy Setup > Hamlib CAT Control, rig `Hamlib NET rigctl`, port `localhost:4532` | The radio's USB audio (`ET_AUDIO`) |
| QSSTV | Options > Configuration > CAT, `Hamlib NET rigctl`, port `localhost:4532`, PTT via CAT | The radio's USB audio (`ET_AUDIO`) |

One-click SSTV receive does not change these settings.

## flamp

flamp no longer stops at an empty Info field on first start; your grid
square is filled in. Change it in flamp's settings if you like.

## Security

Security is on by default. On first boot the **strong** level is applied:

- SSH is off.
- The firewall is on. From other computers, only Reticulum and POTACAT's
  ECHOCAT can connect, and only from your local network.
- Rig control, the ETC API and map tiles listen on this computer only.

Outgoing traffic (internet, Winlink, updates) is not affected.

To check or change the level:

```bash
cd ~/add-ons/security
./etc-harden.sh status
./etc-harden.sh           # choose a level
./etc-harden.sh undo      # back to ETC defaults: SSH off, firewall off
```

| Level | SSH | Others can reach |
|---|---|---|
| basic | On, hardened | SSH, the ETC API, map tiles, ECHOCAT and Reticulum, from the local network |
| strong (default) | Off | Reticulum and ECHOCAT, from the local network |
| locked-down | Off | Nothing; network and printer discovery and remote desktop are also off |

To open a port yourself: `sudo ufw allow <port>/tcp`

## Where things are saved

| What | Where |
|---|---|
| AIB | `~/Desktop/AIB/<date>/` |
| GhostNet | `~/Desktop/GhostNet/<date>/` |
| W1AW | `~/Desktop/W1AW/<date>/` |
| SSTV pictures | `~/Desktop/SSTV/<date>/` |
| Your receive sources | `~/.config/emcomm-tools/net-rx.d/` |
| CommStat data | `~/.local/share/emcomm-tools/commstat` |
| OpenHamClock data | `~/.local/share/emcomm-tools/openhamclock` |

The net schedules are also in `~/Desktop/offline/nets/digi-nets.md`.

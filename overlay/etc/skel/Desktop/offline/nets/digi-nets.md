---
title: "EmComm Tools Community: Inventory of Public Nets"
date: 2026-03-13
updated: 2026-03-16
author: [The Tech Prepper]
categories: [radio]
tags: [amrron, nets]
---

This is an in-progress list of public nets available on HF. All
dates and times are listed in UTC.

The following shorthand is used:

- AIB: AmRRON Intelligence Brief
- GN: GhostNet (S2 Underground)
- P2P: Peer-to-Peer
- WL2K: Winlink

## Weekly 


### Monday

| Day      | UTC  | Net | Frequency | Modulation | Mode  | Details            |
|----------|------|-----|-----------|------------|-------|--------------------|
| Monday   | 2000 | AIB | 14.110    | USB        | flmsg | MFSK-32; 900 on wf | 
| Monday   | 2010 | AIB | 14.110    | USB        | flamp | MFSK-32; 900 on wf |
| Monday   | 2020 | AIB |  7.110    | USB        | flmsg | MFSK-32; 900 on wf | 
| Monday   | 2030 | AIB |  7.110    | USB        | flamp | MFSK-32; 900 on wf |

To receive the AIB without setting up fldigi, flmsg or flamp, open
**Receive AmRRON AIB** from the applications menu on Monday before 2000 UTC
and leave the radio on. Transmit is disabled. The brief is saved to
`~/Desktop/AIB/<date>/` and its PGP signature is checked against the
AmRRON Actual key. For a rebroadcast on another frequency, run
`et-aib listen <MHz> <minutes>`.

### Thursday

| Day      | UTC  | Net | Frequency | Modulation | Mode  | Details            |
|----------|------|-----|-----------|------------|-------|--------------------|
| Thursday | 0100 | GN  |  7.107    | USB        | JS8   |                    | 
| Thursday | 0130 | GN  |  7.107    | USB        | WL2K  | VARA HF P2P        | 
| Thursday | 0200 | GN  |  7.077    | USB        | RTTY  | 45.45 baud         | 

To receive GhostNet without setting up JS8Call or fldigi, open
**Receive GhostNet JS8** (0100Z) or **Receive GhostNet RTTY** (0200Z) from
the applications menu on Thursday evening (North America) and leave the
radio on. Transmit is disabled. JS8 messages to @GHOSTNET and @GSTFLASH and
RTTY text are saved to `~/Desktop/GhostNet/<date>/`. @GSTFLASH traffic
raises an urgent notification. GhostNet's Thursday night times are Friday
in UTC. The Saturday JS8 data bridges are `ghostnet-na-eur-js8` and
`ghostnet-na-aus-js8` (run `et-net-rx receive <source>`).

## Receive-only sources

The menu entries above run `et-net-rx`. To see every source, run
`et-net-rx list`. To add your own, copy a file from
`/opt/emcomm-tools/conf/net-rx.d/` to `~/.config/emcomm-tools/net-rx.d/`
and edit it.

Pictures: **Receive ISS SSTV** (145.800 FM, during ARISS events) and
**Receive SSTV (20 m)** collect SSTV pictures with QSSTV into
`~/Desktop/SSTV/<date>/`. More: `sstv-40m`, `sstv-80m`, `dsstv-20m`
(digital SSTV). QSSTV cannot transmit during these sessions. **Stop
Receiving** ends any session early and keeps what arrived.

W1AW digital bulletins (ARRL, Monday to Friday at 6 and 9 pm Eastern):
`et-net-rx receive w1aw-digital-1800` (7.095 MHz) and `w1aw-digital-2100`
(3.5975 MHz) capture the first mode of the day (Mon/Thu RTTY, Tue/Fri BPSK31,
Wed MFSK16) into `~/Desktop/W1AW/<date>/`. For another band:
`et-net-rx listen w1aw-digital-1800 14.095 30`.

# SIM-01 — Modbus TCP simulator for three field signals

Status: retroactive pitch — awaiting the author's confirmation
Risk: MEDIUM

Written after the fact (2026-12-10) from the decisions taken while
building v1 (commit `7630183`), as the acceptance test of E-W's pitch
EW-METH-03. Each decision is marked with who took it.

## Problem

Developing a dashboard or SCADA client for field instrumentation needs
live signals, but real instruments and PLCs are not at hand on a
development machine. There is also a second goal: this is the first
project built from scratch under E-W, to see where the methodology helps
and where it gets in the way.

## Appetite

One working session.

## Solution

- A **read-only Modbus TCP server** answering functions 03 and 04, with
  the same values for both. *(author: Modbus TCP, three signals)*
- Three registers: 0 = level (m), 1 = temperature (°C), 2 = flow (L/s).
  *(author)*
- Encoding **×100 as a signed 16-bit integer**: `1234` → 12.34.
  *(author)*
- Each signal is a **slow sine wave inside its normal band plus noise**,
  saturating at the instrument range like a real transmitter. *(author:
  realistic variation with noise; bands and periods chosen by the agent)*
- Listens on `127.0.0.1:5020` by default; port 502 needs administrator
  rights. *(agent)*
- A bundled reader, `python3 -m modbus_sim.read`, which is also the
  RUNBOOK's sensor. *(agent)*

## Rabbit holes

- Float32 values: two registers per signal and a word-order agreement
  between devices, a classic source of errors. Avoided by integer
  scaling. *(author)*
- A full Modbus stack (writes, coils, RTU, serial). Not needed to feed a
  dashboard.
- A client that drops the connection mid-poll is normal operation, not a
  fault; it must not print a traceback. (Found by the deslop review.)

## No-gos

- No writes (functions 06, 16): the simulator only reads. *(author:
  read-only)*
- No third-party dependencies, not even pymodbus: Python 3.9+ standard
  library only. *(author)*
- No configuration file: signal settings live in
  `modbus_sim/signals.py`. *(agent)*
- No stored state. *(agent)*
- No fault scenarios (frozen sensor, out of range, signal loss) in v1;
  a possible later bet. *(author)*
- No remote repository: local-only, as a test for E-W. *(author)*

## Bridge to E-W

- **Risk:** MEDIUM. Read-only and local. A client that **writes** to
  field devices would be HIGH or CRITICAL.
- **Done means:** `python3 -m unittest discover -s tests -t .` → OK;
  a manual reading with the bundled reader; `E-SIM-001` (port in use) and
  `E-SIM-004` (server down) observed for real. All met at `7630183`.
- **Conventions this pitch sets:**
  - Patterns and structure: pure logic (signals, protocol) kept apart
    from the network and the clock, so it is testable without sockets;
    one module per responsibility; tests with `unittest`. *(agent)*
  - Naming: English, snake_case; every physical value carries its unit.
    *(agent)*
  - Error handling and fault-code prefix: `E-SIM-NNN`; every operational
    failure is logged with its code and has a row in `RUNBOOK.md`; a
    client disconnect is not a fault. *(author: prefix)*
  - Dependency policy: Python 3.9+ standard library only. *(author)*
  - What we don't do: writes, configuration files, stored state.
    *(author: writes; agent: the rest)*

## Decision

Pending: the author confirms or corrects this pitch. On confirmation, the
conventions above are copied into `AGENTS.md` and `CLAUDE.md`.

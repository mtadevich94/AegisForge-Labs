# SENTRY — Passive Network Sensor

| | |
|---|---|
| **OS** | Ubuntu Server 24.04 LTS |
| **Resources** | 4 GB RAM, 2 vCPU, 25 GB disk |
| **Adapters** | 1: `GielinorNAT` (management); 2: `realm-market`, **Promiscuous Mode: Allow All**, no IP address |
| **Addresses** | Management `10.10.10.61/24`, gateway `10.10.10.1`. The sensor leg has none |
| **Role** | Runs Suricata and Zeek on the Gatehouse DMZ |
| **Built by** | Network Sensor Challenge (Networking) |
| **Accounts** | One admin user with `sudo` chosen at install. See [Lab Account Standard](../04%20Lab%20Account%20Standard.md) |

## Build

Follow **Sentry Setup** in `labs/02 Networking/Network Sensor Challenge/`.

## Ready when

- `ip -br a` shows `10.10.10.61` on `enp0s3` and **no address** on `enp0s8`
- `sudo tcpdump -i enp0s8 -nn -c 5` shows traffic while WEB01 is busy

## Snapshots

`sentry-clean` (after setup), then `<lab>-start`.

## Used by

Network Sensor Challenge.

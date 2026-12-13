# OUTPOST01 — Remote Office Client

| | |
|---|---|
| **OS** | Ubuntu Server 24.04 LTS |
| **Resources** | 1 GB RAM, 1 vCPU, 10 GB disk |
| **Network** | `realm-outpost` |
| **Address** | `10.40.10.10/24`, gateway `10.40.10.1` (FW02) |
| **Role** | The user machine at the remote office |
| **Built by** | VPN Challenge (Networking) |
| **Accounts** | One admin user with `sudo` chosen at install. See [Lab Account Standard](../04%20Lab%20Account%20Standard.md) |

## Build

Follow **Outpost Setup** in `labs/02 Networking/VPN Challenge/`.

## Ready when

- `ping -c1 10.40.10.1` succeeds
- `ping -c1 10.20.20.10` **fails** until the tunnel exists

## Snapshots

`outpost-baseline`.

## Used by

VPN Challenge.

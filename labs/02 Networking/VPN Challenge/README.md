# VPN Challenge — *The Outpost Road*

A distant outpost needs a safe road to the Citadel. In this lab you build that road: an encrypted **site-to-site tunnel** between the Gatehouse and a small remote office, a **remote-access VPN** for one traveller, and firewall rules that decide what may travel along them. You prove the traffic is encrypted by capturing it, then you **break the tunnel on purpose** six ways and fix it.

Part of **Project AegisForge** → **Network Engineer path** → *Phase 1: Secure Network Design & Hardening* → the **Site-to-Site and Remote-Access VPN** project.

> **Requires:** the Gatehouse from [Network Segmentation Labs](../Network%20Segmentation%20Labs/README.md) with FW01, WEB01 and ADM01 running; WATCHTOWER ([card](../../00%20Lab%20Foundations/VM%20Cards/WATCHTOWER.md)); the shared `GielinorNAT` network.
> **Adds:** two VMs, **FW02** (a second OPNsense, the outpost's firewall) and **OUTPOST01** (a small Ubuntu client behind it), and one new internal network, `realm-outpost`.
> **Leaves behind:** FW01 with VPN configuration and rules, FW02, OUTPOST01. Snapshots let you undo everything.
> **Reset:** restore FW01 to the snapshot you take in Step 1 of the setup, and delete or restore FW02 and OUTPOST01.
> **Status:** Beta, **untested**. [What that means](#status-and-reporting-problems).

> **Written for network engineers who know VPN theory but have not built one in OPNsense.** Where a menu name differs between OPNsense releases, the guide says what to search for.

## What you'll learn

1. **Design before you click:** address plan, what must cross the tunnel, what must not.
2. Build a **WireGuard site-to-site tunnel**, read its status, and know what a healthy one looks like.
3. **Prove encryption** with captures taken on both sides of the tunnel.
4. Apply a **default-deny policy inside the tunnel**, so a VPN is a controlled road, not a hole in the wall.
5. Rebuild the same link with **IPsec** and compare the two honestly.
6. Add a **remote-access VPN** for one user and limit what that user can reach.
7. **Troubleshoot**: six injected faults (routing, MTU, rules, keys, subnets, NAT) with a method for finding each.

## The story

The Realm has opened an outpost far from the Citadel. Messengers on the open road are robbed. You are building a sealed road between the two, and a pass for the one trader who travels alone. But a sealed road is still a road: whoever reaches it can walk to the Citadel gates unless you guard the other end.

## The outpost at a glance

| Piece | Network | Address |
|---|---|---|
| **FW01** (Gatehouse, headquarters) | WAN `GielinorNAT` | `10.10.10.5` |
| **FW02** (outpost firewall) | WAN `GielinorNAT` / LAN `realm-outpost` | WAN `10.10.10.70`, LAN `10.40.10.1` |
| **OUTPOST01** (outpost client) | `realm-outpost` | `10.40.10.10` |
| **WATCHTOWER** (the traveller) | `GielinorNAT` | `10.10.10.30` |
| Site-to-site WireGuard tunnel | `10.99.1.0/30` | FW01 `.1`, FW02 `.2` |
| Remote-access WireGuard tunnel | `10.99.2.0/24` | FW01 `.1`, WATCHTOWER `.2` |

```mermaid
flowchart LR
    subgraph HQ["Headquarters (Gatehouse)"]
        WEB["WEB01 10.20.20.10"]
        ADM["ADM01 10.20.30.10"]
        FW1{{"FW01"}}
    end
    subgraph GN["GielinorNAT 10.10.10.0/24 (the open road)"]
        WT["WATCHTOWER 10.10.10.30<br/>traveller"]
    end
    subgraph OP["Outpost 10.40.10.0/24"]
        FW2{{"FW02 10.10.10.70"}}
        OC["OUTPOST01 10.40.10.10"]
    end
    FW1 --- GN
    FW2 --- GN
    FW1 === |"site-to-site tunnel"| FW2
    WT -. "remote-access tunnel" .-> FW1
    FW1 --- WEB
    FW1 --- ADM
    FW2 --- OC
```

## You'll need

| | |
|---|---|
| **Host PC** | 16 GB RAM comfortable. This lab adds about **3 GB** (FW02 2 GB, OUTPOST01 1 GB) to the Gatehouse |
| **New VMs** | FW02 (OPNsense), OUTPOST01 (Ubuntu Server 24.04) |
| **Time** | 6–8 hours, plus about 1 hour of setup |
| **Cost** | Free |

## Files

| File | What it is |
|---|---|
| **01 Outpost Setup.md** | Build FW02 and OUTPOST01, connect them, snapshot |
| **02 Outpost Guide.md** | The lab: eight modules |
| **03 VPN Report Template.md** | The deliverable |
| **04 Outpost Answer Key.md** | Check your work *after* you try |

## Safety — please read

- **Isolated lab VMs only.** Keep every VM on the VirtualBox networks named in the setup. Never bridge any to your home or work network.
- **Keys and pre-shared secrets in this lab are lab-only.** Never reuse a real password as a lab key, and never paste a lab key anywhere public.
- Firewall changes can lock you out of FW01 or FW02. Snapshot before each module; the guide says when.
- A VPN protects traffic **in transit**. It does not make a compromised machine safe. Module 8 asks you to say why.

## Version note

Written against **OPNsense Community Edition 26.x**. WireGuard and IPsec screens change between releases; the guide names the settings and tells you what to search for in the web GUI's search box if a menu has moved.

## Status and reporting problems

**Status: Beta, untested.** This draft has not been run on fresh VMs. Menu paths, field names and expected output may differ. [Lab Status and Reporting Problems](../../00%20Lab%20Foundations/08%20Lab%20Status%20and%20Reporting%20Problems.md) explains what "Tested" will mean.

**Found a problem?** [Open an issue on GitHub](https://github.com/mtadevich94/AegisForge-Labs/issues/new?title=%5BOutpost%20Road%5D%20). Say which module and step, what you expected, what happened, and your VirtualBox and OPNsense versions. **Never post keys, passwords or details of your real network.**

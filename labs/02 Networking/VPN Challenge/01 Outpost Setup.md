# Outpost Setup

About an hour. You build FW02 and OUTPOST01 and check each can reach what it should.

## 1. Snapshot the Gatehouse first

Power off FW01, then take a snapshot named **`pre-outpost`**. Everything in this lab can be undone by restoring it.

## 2. Register the new addresses

Add these rows to the [Address Registry](../../00%20Lab%20Foundations/07%20Address%20Registry.md) (the repo version already has them if you pulled the latest):

| Item | Value |
|---|---|
| `realm-outpost` internal network | `10.40.10.0/24` |
| FW02 | WAN `10.10.10.70` on `GielinorNAT`, LAN `10.40.10.1` |
| OUTPOST01 | `10.40.10.10` |
| VPN tunnels | `10.99.1.0/30` site-to-site, `10.99.2.0/24` remote access |

## 3. Build FW02 (OPNsense)

Follow the same steps as FW01 in the [Segmentation Lab Environment Setup](../Network%20Segmentation%20Labs/02%20Segmentation%20Lab%20Environment%20Setup.md), with these differences:

| Setting | FW02 |
|---|---|
| Name | `FW02` |
| RAM / disk | **2 GB**, 12 GB |
| Adapter 1 | NAT Network `GielinorNAT` (this is **WAN**) |
| Adapter 2 | Internal Network **`realm-outpost`** (this is **LAN**) |
| WAN address | Static `10.10.10.70/24`, gateway `10.10.10.1` |
| LAN address | Static `10.40.10.1/24`. **Turn the DHCP server off** on the LAN (OUTPOST01 uses a static address) |

Only **two** adapters. On the console, assign `em0` as WAN and `em1` as LAN, using the MAC addresses to be sure.

Set a new root password (a lab-only one; see the [Lab Account Standard](../../00%20Lab%20Foundations/04%20Lab%20Account%20Standard.md)).

**Two settings that surprise people.** Both FW01 and FW02 sit on `GielinorNAT`, which is a private address range. OPNsense blocks private addresses on the WAN by default. On **both** firewalls open **Interfaces → [WAN] → Block private networks** and **untick** it, and untick **Block bogon networks**. (If you built the Gatehouse so that WATCHTOWER can reach FW01 from "outside", FW01 is already set this way.) Do this on a lab only; a real WAN keeps both ticked.

## 4. Build OUTPOST01

VirtualBox → New: `OUTPOST01`, Ubuntu Server 24.04, 1 GB RAM, 1 CPU, 10 GB disk, **Skip Unattended Installation**. Network: Adapter 1 = Internal Network **`realm-outpost`**. Install with OpenSSH.

Give it a static address with netplan, `/etc/netplan/50-outpost.yaml`:

```yaml
network:
  version: 2
  ethernets:
    enp0s3:
      dhcp4: false
      addresses: [10.40.10.10/24]
      routes:
        - to: default
          via: 10.40.10.1
      nameservers:
        addresses: [10.40.10.1]
```

```bash
sudo chmod 600 /etc/netplan/50-outpost.yaml && sudo netplan apply
```

Install the test tools (OUTPOST01 reaches the internet through FW02 and the NAT Network):

```bash
sudo apt update && sudo apt install -y curl tcpdump traceroute
```

## 5. Verify, before any VPN exists

| From | Command | Expected |
|---|---|---|
| OUTPOST01 | `ping -c2 10.40.10.1` | Replies (FW02 LAN) |
| OUTPOST01 | `ping -c2 10.10.10.70` | Replies (FW02 WAN) |
| OUTPOST01 | `ping -c2 10.10.10.5` | Replies (FW01 WAN) *only if FW02's LAN rules and FW01's WAN rules allow it; may be blocked, and that is fine* |
| OUTPOST01 | `ping -c2 10.20.20.10` | **No reply.** HQ has no road to it yet |

If the last one answers, something is routing between the sites that should not be. Find out why before continuing.

## 6. Snapshot

Power everything off cleanly and snapshot FW02 and OUTPOST01 as **`outpost-baseline`**. Take a fresh `pre-vpn` snapshot of FW01 as well. Power on FW01 first, then FW02, then the rest.

## Checklist

- [ ] FW01 snapshot `pre-outpost` exists
- [ ] FW02 reachable at `https://10.40.10.1` from OUTPOST01 (use `curl -k`) and its WAN is `10.10.10.70`
- [ ] "Block private networks" and "Block bogon networks" are off on both WANs
- [ ] OUTPOST01 cannot reach `10.20.20.10` yet
- [ ] `outpost-baseline` snapshots exist

# Sentry Setup

About an hour the first time. You will build one VM and verify that it can see the DMZ.

## 1. Create the VM

VirtualBox → **New**: Name `SENTRY`, Ubuntu Server 24.04 ISO, **Skip Unattended Installation**, Type `Linux`, Version `Ubuntu (64-bit)`. Memory **4096 MB**, **2 CPUs**, disk **25 GB**.

Install Ubuntu Server the same way you built WEB01 in the Gatehouse setup (minimal install, OpenSSH server on, no extra snaps).

## 2. Give it two network adapters

Power SENTRY off, then **Settings → Network**:

| Adapter | Attached to | Name | Advanced | Purpose |
|---|---|---|---|---|
| **1** | NAT Network | `GielinorNAT` | Adapter type Intel PRO/1000 MT Desktop | **Management**: updates, SSH. Static address `10.10.10.61`. |
| **2** | Internal Network | `realm-market` | Adapter type Intel PRO/1000 MT Desktop, **Promiscuous Mode: Allow All** | **Sensor leg**: listens on the DMZ. It will have **no IP address**. |

> **Why promiscuous mode?** A normal network card ignores frames addressed to other machines. A sensor must see them all. VirtualBox only lets the VM see other VMs' traffic on an internal network if you choose **Allow All**.

> **Why no IP on the sensor leg?** A device with no address cannot be attacked or talked to on that network. It can still listen. That is the whole idea of a passive sensor.

Boot SENTRY. Check the adapters (names may differ):

```bash
ip -br a
```

`GielinorNAT` has DHCP switched off on purpose, so Adapter 1 (`enp0s3`) needs a **static** address. SENTRY uses **`10.10.10.61`** (registered in the [Address Registry](../../00%20Lab%20Foundations/07%20Address%20Registry.md)). Create `/etc/netplan/50-mgmt.yaml`:

```yaml
network:
  version: 2
  ethernets:
    enp0s3:
      dhcp4: false
      addresses: [10.10.10.61/24]
      routes:
        - to: default
          via: 10.10.10.1
      nameservers:
        addresses: [10.10.10.1, 1.1.1.1]
```

```bash
sudo chmod 600 /etc/netplan/50-mgmt.yaml && sudo netplan apply
ping -c1 10.10.10.1
```

(If you installed Ubuntu with an automatic address, remove any older file in `/etc/netplan/` that also configures `enp0s3`, or the two will fight.)

Adapter 2 (`enp0s8`) should be `UP` or `DOWN` with **no address**. Bring it up without an address:

```bash
sudo ip link set enp0s8 up
```

Make that permanent. Create `/etc/netplan/60-sensor.yaml`:

```yaml
network:
  version: 2
  ethernets:
    enp0s8:
      dhcp4: false
      dhcp6: false
      accept-ra: false
```

```bash
sudo chmod 600 /etc/netplan/60-sensor.yaml
sudo netplan apply
```

## 3. Turn off the card's "helpful" features

Virtual and real network cards merge and split packets in hardware or in the driver. A sensor then sees giant fake packets and wrong checksums. Switch the features off on the sensor leg:

```bash
sudo apt update && sudo apt install -y ethtool
sudo ethtool -K enp0s8 rx off tx off sg off tso off gso off gro off lro off
```

This does not survive a reboot. Make it permanent:

```bash
sudo tee /etc/systemd/system/sensor-nic.service >/dev/null <<'UNIT'
[Unit]
Description=Disable offloads on the sensor interface
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
ExecStart=/usr/sbin/ethtool -K enp0s8 rx off tx off sg off tso off gso off gro off lro off

[Install]
WantedBy=multi-user.target
UNIT
sudo systemctl enable --now sensor-nic.service
```

## 4. Verify SENTRY can see the DMZ

Start the Gatehouse VMs (FW01 first, then WEB01). On **SENTRY**:

```bash
sudo apt install -y tcpdump
sudo tcpdump -i enp0s8 -nn -c 20
```

On **WEB01**, generate traffic: `ping -c 5 10.20.20.1` (the firewall's DMZ address in the Gatehouse; adjust if yours differs). You should see ARP and ICMP between WEB01 and the firewall appear on SENTRY.

**Nothing appears?** Check, in order: (1) Adapter 2 name is exactly `realm-market`, (2) Promiscuous Mode is **Allow All** (change it with the VM powered off), (3) `enp0s8` is up, (4) WEB01 and SENTRY are both on `realm-market`.

## 5. Install Suricata

```bash
sudo apt install -y suricata jq
suricata --build-info | head -3
```

## 6. Install Zeek

Zeek is not in Ubuntu's own repository. The Zeek project publishes packages through the openSUSE build service. **Follow the current instructions at docs.zeek.org (search "Binary Packages") because repository addresses change.** At the time of writing the pattern is:

```bash
echo 'deb http://download.opensuse.org/repositories/security:/zeek/xUbuntu_24.04/ /' | sudo tee /etc/apt/sources.list.d/zeek.list
curl -fsSL https://download.opensuse.org/repositories/security:zeek/xUbuntu_24.04/Release.key | gpg --dearmor | sudo tee /etc/apt/trusted.gpg.d/zeek.gpg >/dev/null
sudo apt update
sudo apt install -y zeek-lts
```

Zeek installs under `/opt/zeek`. Add it to your path for this session:

```bash
export PATH=/opt/zeek/bin:$PATH
zeek --version
```

> **Read before you paste:** the first command trusts a third-party repository. That is normal for Zeek, and a lab VM is the right place to do it. Do not do this on a production server without your own review.

## 7. Snapshot

Power SENTRY off and take a snapshot named **`sentry-clean`**. Modules 2 and 3 configure the tools; Module 6 resets to this point.

## Checklist

- [ ] SENTRY has two adapters, the second on `realm-market` with **Allow All**
- [ ] `enp0s8` has no IP address and offloads are off
- [ ] `tcpdump` on `enp0s8` shows WEB01's traffic
- [ ] `suricata --build-info` and `zeek --version` both work
- [ ] Snapshot `sentry-clean` exists

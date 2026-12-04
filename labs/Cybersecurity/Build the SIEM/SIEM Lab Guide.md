# SIEM Lab Guide

> **Beta, untested.** If a step does not match what you see, note it and report it.

## Module 1: Build SIEM01

### 1.1 Create the VM

| Setting | Value |
|---|---|
| Name | `SIEM01` |
| OS | Ubuntu Server 24.04 LTS (64-bit) |
| RAM / CPU | 8 GB / 4 vCPU |
| Disk | 60 GB |
| Network | NAT Network `GielinorNAT` |

During install, create the user `analyst` (you choose the password) and tick **Install OpenSSH server**. `GielinorNAT` has no DHCP, so set the address manually in the installer:

| Field | Value |
|---|---|
| Subnet | `10.10.10.0/24` |
| Address | `10.10.10.60` |
| Gateway | `10.10.10.1` |
| Name servers | `1.1.1.1` |

### 1.2 Check it

```bash
ip -4 addr show
ping -c 2 10.10.10.1
curl -sI https://packages.wazuh.com | head -n 1
timedatectl
```

`timedatectl` should show the clock as synchronized. Wrong clocks make events impossible to line up.

Update, then shut down and snapshot as `post-install-clean`:

```bash
sudo apt update && sudo apt upgrade -y && sudo apt install -y curl
sudo shutdown now
```

### 1.3 Install Wazuh

This installs the server, indexer and dashboard on one machine, using the [official quickstart](https://documentation.wazuh.com/current/quickstart.html). Check that page for the current version before you run it. This lab was written for **4.14**.

```bash
curl -sO https://packages.wazuh.com/4.14/wazuh-install.sh
less wazuh-install.sh          # read it before you run it
sudo bash ./wazuh-install.sh -a
```

When it finishes it prints the `admin` password. Save it. To see the generated passwords again:

```bash
sudo tar -O -xvf wazuh-install-files.tar wazuh-install-files/wazuh-passwords.txt
```

Stop accidental upgrades, which can leave agents and server mismatched:

```bash
sudo sed -i "s/^deb /#deb /" /etc/apt/sources.list.d/wazuh.list
sudo apt update
```

### 1.4 Open the dashboard

Either browse to `https://10.10.10.60` from WKS01, or forward a port so your own computer can reach it. Run this **on your computer** (on Windows, from `C:\Program Files\Oracle\VirtualBox\`):

```
VBoxManage natnetwork modify --netname GielinorNAT --port-forward-4 "siem-https:tcp:[127.0.0.1]:8443:[10.10.10.60]:443"
```

Then browse to `https://127.0.0.1:8443`. The certificate warning is expected in a lab. Log in as `admin`.

Snapshot SIEM01 as `siem-start`.

## Module 2: Onboard Windows (WKS01)

Snapshot WKS01 as `siem-start` first.

1. In the dashboard, choose **Deploy new agent**. Pick **Windows**, set the server address to `10.10.10.60` and the agent name to `WKS01`.
2. The page builds an install command that matches your server version. Run it on WKS01 in an **elevated** PowerShell (sign in as `labadmin`, see the Lab Account Standard).
3. Start the agent:

```powershell
Start-Service -Name WazuhSvc
Get-Service WazuhSvc
```

4. Wait a minute. The agent should show **Active**.

### 2.1 Add Sysmon

Windows' own logs miss a lot. [Sysmon](https://learn.microsoft.com/en-us/sysinternals/downloads/sysmon) records process starts, network connections and more. Download it from that Microsoft page only, extract it, and in an elevated PowerShell in that folder:

```powershell
.\Sysmon64.exe -accepteula -i
```

Open `C:\Program Files (x86)\ossec-agent\ossec.conf` in an elevated editor. Add this inside `<ossec_config>`:

```xml
<localfile>
  <location>Microsoft-Windows-Sysmon/Operational</location>
  <log_format>eventchannel</log_format>
</localfile>
```

```powershell
Restart-Service -Name WazuhSvc
```

### 2.2 Make known events

In an elevated PowerShell:

```powershell
# A failed logon: type any wrong password when asked
runas /user:.\nosuchuser cmd

# A new local account, then remove it
net user siemtest "Temp-Only-9!" /add
net user siemtest /delete
```

In the dashboard, open **Threat Hunting**, select WKS01, and search for `data.win.system.eventID: 4625` (failed logon) and `data.win.system.eventID: 4720` (account created).

**Question:** which account was named in each event, and who performed the action?

**Optional:** repeat steps 1 to 3 on DC01. What does a domain controller log that a workstation does not?

## Module 3: Onboard Linux (WATCHTOWER)

Snapshot WATCHTOWER as `siem-start`.

1. **Deploy new agent** → Linux, **DEB amd64**, server `10.10.10.60`, name `WATCHTOWER`.
2. Run the generated command on WATCHTOWER, then:

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now wazuh-agent
sudo systemctl status wazuh-agent --no-pager
```

3. Make known events:

```bash
sudo -k
sudo ls /root        # type a wrong password once, then the right one
sudo useradd siemtest
sudo userdel siemtest
```

4. Find them in **Threat Hunting** with WATCHTOWER selected. Note the rule ID, rule level and description for each.

**Question:** which log file or journal did each event come from?

## Module 4: Onboard the firewall (optional)

Needs FW01 from the Gatehouse lab. Boot FW01, SIEM01 and the Gatehouse machine you use to reach the FW01 web UI. FW01 cannot run an agent here, so it sends **syslog**.

### 4.1 Tell Wazuh to listen

On SIEM01:

```bash
sudo cp /var/ossec/etc/ossec.conf /var/ossec/etc/ossec.conf.bak
sudo nano /var/ossec/etc/ossec.conf
```

Add inside `<ossec_config>`:

```xml
<remote>
  <connection>syslog</connection>
  <port>514</port>
  <protocol>udp</protocol>
  <allowed-ips>10.10.10.5</allowed-ips>
  <local_ip>10.10.10.60</local_ip>
</remote>
```

```bash
sudo systemctl restart wazuh-manager
```

This syslog listener belongs to Wazuh 4.x. It was removed in 5.0.

### 4.2 Send from OPNsense

In OPNsense, open **System → Settings → Logging**, go to the **Remote** destinations and add one: transport **UDP**, host `10.10.10.60`, port `514`. Save and apply. Keep any ADM01 destination you already have. Open the web UI the same way you did in the Gatehouse.

### 4.3 Check arrival

```bash
sudo tcpdump -ni any udp port 514 -c 10
```

Packets here prove delivery. Many firewall lines will **not** become alerts, so confirm them in Module 5.

## Module 5: Events, alerts and proof

By default the dashboard shows **alerts**: events that matched a rule. Everything else is dropped from view. That is the most important thing to understand about your SIEM.

### 5.1 Keep every event for a while

On SIEM01, edit `/var/ossec/etc/ossec.conf` and set this inside `<global>`:

```xml
<logall_json>yes</logall_json>
```

```bash
sudo systemctl restart wazuh-manager
```

On WKS01, run `whoami /all`. Then on SIEM01:

```bash
sudo grep -i "whoami" /var/ossec/logs/archives/archives.json | tail -n 3
```

For the firewall:

```bash
sudo grep "filterlog" /var/ossec/logs/archives/archives.json | tail -n 3
```

**Question:** did running `whoami` raise an alert? Should it?

Set `logall_json` back to `no` and restart the manager. Archives grow quickly and can fill the disk. Check with `df -h`.

### 5.2 Fill in the Source Register

For each source, record what you proved and what is missing. Then answer:

1. If an agent stopped reporting tonight, how would you notice?
2. Which machine in your lab has no logging at all?
3. Which single missing source would you add next, and why?

### 5.3 Snapshot

Shut down cleanly and snapshot each VM as `siem-ready`. The next lab starts there.

## Troubleshooting

| Symptom | Check |
|---|---|
| Installer stops on requirements | SIEM01 really has 8 GB and 4 vCPU |
| Dashboard does not load | `sudo systemctl status wazuh-indexer wazuh-manager wazuh-dashboard`; wait a few minutes after boot |
| Agent never turns Active | From the agent, can you reach `10.10.10.60` on TCP 1514 and 1515? Windows: `Test-NetConnection 10.10.10.60 -Port 1514` |
| Manager will not restart | XML typo. Restore `ossec.conf.bak`, or run `sudo journalctl -u wazuh-manager -n 50` |
| No events found | Widen the time range and check clocks on both machines |
| Disk filling | Turn off `logall_json`; run `df -h` |

## Cleanup

Remove the port forward on your computer when you finish with the path:

```
VBoxManage natnetwork modify --netname GielinorNAT --port-forward-4 delete siem-https
```

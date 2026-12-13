# Wireshark Labs — *The Wrkstation Chronicles: Packet Watch*

Learn to read network traffic the way a defender does. Eight story-driven modules take you from "what is a packet?" to writing a full incident report from a capture — using free tools, in a lab you can run on your own laptop.

> **Requires:** *Pcap-only route:* nothing but Wireshark and the `pcap/` folder. *Full lab:* [WKS01](../../00%20Lab%20Foundations/VM%20Cards/WKS01.md) in its minimal state and [WATCHTOWER](../../00%20Lab%20Foundations/VM%20Cards/WATCHTOWER.md) (built in this lab); DC01 is optional. Not sure your computer can run them? See the [Hardware and Resource Guide](../../00%20Lab%20Foundations/01%20Hardware%20and%20Resource%20Guide.md).
> **Leaves behind:** *Pcap-only:* your notes and an incident report. *Full lab:* WATCHTOWER built and snapshotted `watchtower-ready`, WKS01 with Wireshark and `C:\GielinorWatch` snapshotted `packet-watch-ready`, plus your notes and report.
> **Reset:** *Full lab:* restore WATCHTOWER to `watchtower-ready` and WKS01 to `packet-watch-ready`. Pcap-only: nothing to reset.
> **Status:** Beta. [What that means, and how to report a problem](#status-and-reporting-problems).

## What you'll learn

1. Capture live traffic and navigate Wireshark
2. Use display filters; read DNS, ICMP, and ARP
3. Understand TCP handshakes and conversations
4. Spot plaintext credentials and session cookies in HTTP
5. Understand why FTP is unsafe (and how its two connections work)
6. See what TLS hides — and what it still leaks
7. Detect a port scan from raw packets
8. **Capstone:** reconstruct a real-looking intrusion and write the incident report

## Pick your track

| Track | You need | Covers |
|---|---|---|
| **Pcap-only** (no VMs, easiest) | Wireshark on any computer + the `pcap/` folder | **All eight modules.** Skip only the steps marked 🧪 *Full lab only*. Module 1 uses `01-warmup.pcap` instead of your own capture |
| **Full lab** | Two or three VirtualBox VMs: Ubuntu server + Windows 11 (+ optional DC01). See the [Hardware and Resource Guide](../../00%20Lab%20Foundations/01%20Hardware%20and%20Resource%20Guide.md) | Everything, including the 🧪 steps that capture your own traffic |

**On the pcap-only track you don't build anything.** Install Wireshark, download the `pcap/` folder, and open the Lab Guide at **"Choose your route"**. It lists what to skip in each module. The answers are the same on both tracks.

> Prerequisites: basic command-line comfort (see the Phase 1 labs). If you've done the **Windows Labs** you already have most of the VMs.

## Files

| File | What it is |
|---|---|
| **01 Wireshark Lab Environment Setup.md** | Build the VMs, run the setup scripts, verify (start here for the full lab) |
| **02 Wireshark Lab Guide.md** | The lab itself, eight modules. **Start here for the pcap-only track**, at "Choose your route" |
| **03 Wireshark Cheat Sheet.md** | Filters, menu paths, file signatures and OS-fingerprinting tables. Keep it open while you work |
| **04 Wireshark Lab Answer Key.md** | Check your work *after* you've tried. Every answer was verified against the pcaps |
| `setup-watchtower-server.sh` | Ubuntu: installs the intentionally-insecure Watchtower (web portal, FTP, HTTPS) |
| `Setup-WiresharkLab-WKS01.ps1` | Windows 11: installs Wireshark, sets up `C:\GielinorWatch`, tests connectivity |
| `Invoke-GarrisonTraffic.ps1` | Windows 11: generates live traffic for you to capture |
| `pcap/` | Six pre-built capture files used in the modules (the setup script copies them to `C:\GielinorWatch\pcaps\` on WKS01) |
| `Tools/` | Maintainer scripts that regenerate the pcaps |
| `SHA256SUMS` | Checksums so you can verify downloads weren't altered |

## Safety — please read

- The Watchtower is **deliberately insecure** (cleartext logins, weak passwords). Run it **only** inside an isolated VM on a NAT Network. Never bridge it to your real network or expose it to the internet.
- Every script in this lab is short and readable. **Read a script before you run it with `sudo` or as Administrator.** That's good practice everywhere, not just here.
- The pcaps are synthetic (generated with Scapy) and contain only fictional hosts, names, and credentials. The only traffic the lab generates goes between your own VMs.
- Verify downloads: `sha256sum -c SHA256SUMS` (Linux) or `Get-FileHash <file>` (Windows) and compare to the value in `SHA256SUMS`.
- Everything here is for learning on systems you own. Don't point these techniques at networks you don't have written permission to test.

## Time & cost

About 4–6 hours across 8 modules. Free: Wireshark, VirtualBox, Ubuntu Server, and Windows evaluation ISOs.

## Versioning

Current: **v1.0.0**. Scripts and pcaps move together — if you pull updates, re-download both.

## Status and reporting problems

**Status: Beta.** This lab is built and its files have been checked, but it has not yet been run end to end on fresh VMs by someone following only the written guide. Menu names, output and timings may differ from what you see. [Lab Status and Reporting Problems](../../00%20Lab%20Foundations/08%20Lab%20Status%20and%20Reporting%20Problems.md) says what has been checked so far and what "Tested" will mean.

**Found a problem?** [Open an issue on GitHub](https://github.com/mtadevich94/AegisForge-Labs/issues/new?title=%5BPacket%20Watch%5D%20) (a free GitHub account is enough). Say which module or step, what you expected, what happened, and which computer and VirtualBox version you use. Paste a short piece of the error text. **Never post passwords, license keys or details of your real network.**

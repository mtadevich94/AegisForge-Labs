# Network Sensor Challenge — *The Sentry Post*

A firewall tells you what it *blocked*. A sensor tells you what actually *happened*. In this lab you build a passive network sensor, point it at the Gatehouse's DMZ, and learn what a sensor can see, what it cannot, and how to turn its noise into something you would trust at 3 a.m.

Part of **Project AegisForge** → **Network Engineer path** → *Phase 2: Monitoring, Detection & Response* → the **Build a Network Security Monitoring Sensor** project.

> **Requires:** the Gatehouse built from [Network Segmentation Labs](../Network%20Segmentation%20Labs/README.md) with its `00-flat-baseline` snapshots (FW01, WEB01, ADM01 and WKS01 at least; **WATCHTOWER** for Module 5); the shared `GielinorNAT` network.
> **Adds:** one new VM, **SENTRY** (Ubuntu Server 24.04, passive, no IP address on the zone it watches).
> **Leaves behind:** SENTRY running Suricata and Zeek on the `realm-market` zone, with a `sentry-clean` snapshot. The Gatehouse is not modified.
> **Reset:** restore SENTRY to `sentry-clean`. Nothing else needs resetting.
> **Status:** Beta, **untested**. [What that means](#status-and-reporting-problems).

> **Written for network engineers who have read packet captures but never run an IDS.** Every tool is explained the first time it appears.

## What you'll learn

1. **Place a sensor** so it sees the traffic you care about, and prove it with a capture. Then find out what it is *blind* to.
2. Run **Suricata** (signature-based alerts) and **Zeek** (a structured record of every connection, DNS lookup and web request) side by side, and learn why teams run both.
3. Write a **custom detection rule** and prove it fires.
4. Read Zeek's logs from the command line to answer real questions ("who talked to what, for how long, and was it unusual?").
5. **Correlate** one event across both tools.
6. **Tune**: measure the noise, suppress a rule for a reason, and show the before and after.

## The story

The Gatehouse is built, the walls hold, and the logs go to the Citadel. But the walls only record what they decide about. Nobody is watching the Market itself. You are posting a **sentry** at the edge of the Market with one rule: watch everything, touch nothing.

## You'll need

| | Minimum |
|---|---|
| **Host PC** | 16 GB RAM comfortable, 4+ cores, ~30 GB free disk beyond the Gatehouse |
| **New VM** | **SENTRY**: Ubuntu Server 24.04, **4 GB RAM**, 2 CPUs, 25 GB disk |
| **Software** | Suricata and Zeek, free, installed in the setup guide |
| **Time** | 4–6 hours, plus about 1 hour of one-off setup |
| **Cost** | Free |

**Why not Security Onion?** It is excellent, but it wants 12–16 GB of RAM for one VM, which does not fit next to the Gatehouse on a 16 GB laptop. Building SENTRY from the two underlying tools also shows you what the big platforms do for you.

## Files

| File | What it is |
|---|---|
| **01 Sentry Setup.md** | Build SENTRY, attach it to the DMZ, install Suricata and Zeek, verify |
| **02 Sentry Guide.md** | The lab, six modules |
| **03 Sensor Report Template.md** | The deliverable: what you built, saw, tuned and could not see |
| **04 Sentry Answer Key.md** | Check your work *after* you try |

## Safety — please read

- **Isolated lab VMs only.** SENTRY listens on a lab network. Never attach it to your home or work network, and never point these tools at traffic you do not own or have permission to inspect.
- The only "attack" traffic is a labelled test request and one `nmap` scan of **WEB01** from **WATCHTOWER**, both inside your own lab.
- Read every command before pasting it into a root shell.
- Snapshot before you start and before Module 6.

## Version note

Written against **Ubuntu 24.04**, **Suricata 7.0.x** (the version in Ubuntu's own repository) and a current **Zeek LTS** package. Interface names (`enp0s3`, `enp0s8`) and menu names can differ on your machine; the guide shows how to check.

## Status and reporting problems

**Status: Beta, untested.** This draft has not been run end to end on fresh VMs. Package names, repository addresses and file paths may need adjusting; where a step depends on an outside website (Zeek's package repository, Suricata rule sources) the guide says where to find the current instructions. [Lab Status and Reporting Problems](../../00%20Lab%20Foundations/08%20Lab%20Status%20and%20Reporting%20Problems.md) explains what "Tested" will mean.

**Found a problem?** [Open an issue on GitHub](https://github.com/mtadevich94/AegisForge-Labs/issues/new?title=%5BSentry%20Post%5D%20). Say which module and step, what you expected, what happened, and your VirtualBox version. **Never post passwords or details of your real network.**

# Build the SIEM: *The Watchfire*

Every wall, door and keep you have built writes down what happens to it. Right now nobody is reading. In this lab you light one fire that everything reports to: a **SIEM**, built with [Wazuh](https://documentation.wazuh.com/), collecting from the machines you already have.

Part of **Project AegisForge** → **Cybersecurity path** → *Phase 1: Detect* → the **Build the SIEM** project.

> **Requires:** [SIEM01](../../00%20Lab%20Foundations/VM%20Cards/SIEM01.md) (built here); [WKS01](../../00%20Lab%20Foundations/VM%20Cards/WKS01.md); [WATCHTOWER](../../00%20Lab%20Foundations/VM%20Cards/WATCHTOWER.md). Optional: [DC01](../../00%20Lab%20Foundations/VM%20Cards/DC01.md), and [FW01](../../00%20Lab%20Foundations/VM%20Cards/FW01.md) for Module 4. Setup: [Lab Foundations](../../00%20Lab%20Foundations/README.md).
> **Leaves behind:** a SIEM with agents reporting, used by the later Cybersecurity labs.
> **Reset:** restore each VM to `siem-start`.
> **Your computer:** Plan on 24 to 32 GB of RAM in your computer to run everything at once, or 16 GB with SIEM01 and one other VM at a time, and about 140 GB of disk. The table below has the detail. See the [Hardware and Resource Guide](../../00%20Lab%20Foundations/01%20Hardware%20and%20Resource%20Guide.md).
> **Status:** Beta. [What that means, and how to report a problem](#status-and-reporting-problems).

**Time:** 4 to 6 hours (estimate). **Difficulty:** Intermediate.

## Fits on a 32 GB computer

| VM | RAM | Needed |
|---|---|---|
| SIEM01 | 8 GB | Always |
| WKS01 | 4 GB | Module 2 |
| WATCHTOWER | 2 GB | Module 3 |
| DC01 | 4 GB | Optional |
| FW01 | 2 GB | Module 4 (optional) |
| Gatehouse machine you manage FW01 from | up to 4 GB | Module 4 (optional) |
| **Everything at once** | **up to 24 GB** | Leaves at least 8 GB for your computer |

You also need about 60 GB of free disk for SIEM01. On a 16 GB computer, run SIEM01 with one other VM at a time.

## What you will do

1. Build SIEM01 and install Wazuh
2. Onboard Windows
3. Onboard Linux
4. Onboard the firewall (optional)
5. Prove it: alerts, raw events and the Source Register

Start with the **[Lab Guide](01%20SIEM%20Lab%20Guide.md)**. Record your results in the **[Source Register](02%20Source%20Register%20Template.md)**.

## What counts as done

- A Windows host and a Linux host show **Active** in Wazuh
- For each source, you generated a known event and **found it yourself**
- A filled-in Source Register, including what you **cannot** see
- You can explain the difference between an event and an alert

Put your register in your **Public Learning Log** repo. Never include passwords or your real network details.

## Safety

Lab machines only. Keep every VM on `GielinorNAT`, never bridged. Do not point real devices at this SIEM.

## Status and reporting problems

**Status: Beta.** This lab is built and its files have been checked, but it has not yet been run end to end on fresh VMs by someone following only the written guide. Menu names, output and timings may differ from what you see. [Lab Status and Reporting Problems](../../00%20Lab%20Foundations/08%20Lab%20Status%20and%20Reporting%20Problems.md) says what has been checked so far and what "Tested" will mean.

**Found a problem?** [Open an issue on GitHub](https://github.com/mtadevich94/AegisForge-Labs/issues/new?title=%5BBuild%20the%20SIEM%5D%20) (a free GitHub account is enough). Say which module or step, what you expected, what happened, and which computer and VirtualBox version you use. Paste a short piece of the error text. **Never post passwords, license keys or details of your real network.**

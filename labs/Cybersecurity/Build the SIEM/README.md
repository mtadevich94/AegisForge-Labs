# Build the SIEM: *The Watchfire*

Every wall, door and keep you have built writes down what happens to it. Right now nobody is reading. In this lab you light one fire that everything reports to: a **SIEM**, built with [Wazuh](https://documentation.wazuh.com/), collecting from the machines you already have.

Part of **Project AegisForge** → **Cybersecurity path** → *Phase 1: Detect* → the **Build the SIEM** project.

> **Status: Beta, untested.** This lab has not yet been run end to end on real VMs. Menu names and output may differ. Please [report a problem](https://github.com/mtadevich94/AegisForge-Labs/issues).

> **Requires:** [SIEM01](../../Lab%20Foundations/VM%20Cards/SIEM01.md) (built here); [WKS01](../../Lab%20Foundations/VM%20Cards/WKS01.md); [WATCHTOWER](../../Lab%20Foundations/VM%20Cards/WATCHTOWER.md). Optional: [DC01](../../Lab%20Foundations/VM%20Cards/DC01.md), and [FW01](../../Lab%20Foundations/VM%20Cards/FW01.md) for Module 4. Setup: [Lab Foundations](../../Lab%20Foundations/README.md).
> **Leaves behind:** a SIEM with agents reporting, used by the later Cybersecurity labs.
> **Reset:** restore each VM to `siem-start`.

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

Start with the **[Lab Guide](SIEM%20Lab%20Guide.md)**. Record your results in the **[Source Register](Source%20Register%20Template.md)**.

## What counts as done

- A Windows host and a Linux host show **Active** in Wazuh
- For each source, you generated a known event and **found it yourself**
- A filled-in Source Register, including what you **cannot** see
- You can explain the difference between an event and an alert

Put your register in your **Public Learning Log** repo. Never include passwords or your real network details.

## Safety

Lab machines only. Keep every VM on `GielinorNAT`, never bridged. Do not point real devices at this SIEM.

# Alert Triage Shift — *The Night Watch Rounds*

You are the analyst on shift. The SIEM you built is filling with alerts. Some are attacks, some are people making mistakes, and some are approved work that merely *looks* like an attack. Your job is not to stop everything. It is to **decide, with evidence, which is which**, and to write each decision down so the next analyst can act on it.

Part of **Project AegisForge** → **Cybersecurity path** → *Phase 1: Detect* → the **Alert Triage Shift** project.

> **Requires:** the SIEM from [Build the SIEM](../Build%20the%20SIEM/README.md): **SIEM01** running with **WKS01** and **WATCHTOWER** both showing **Active** in Wazuh. Take the `siem-ready` snapshot state as your starting point.
> **Adds:** two small scripts, one for WATCHTOWER and one for WKS01. No new VMs.
> **Leaves behind:** a handful of events in your SIEM, a contractor account on WKS01 and a service account on WATCHTOWER. Cleanup commands remove both.
> **Reset:** restore WKS01 and WATCHTOWER to `siem-ready`.
> **Status:** Beta, **untested**. [What that means](#status-and-reporting-problems).

> **You do not need to know how to attack anything.** The scripts make the events for you. What you practise is the part employers actually pay for: **judgment and clear writing**.

## What you'll learn

1. Run a **repeatable triage method** on every alert, so a busy night does not turn into guessing.
2. Use a **change calendar** to separate approved work from suspicious work.
3. Tell apart three verdicts: **attack**, **expected (authorised)**, and **false alarm / mistake**.
4. **Group related alerts** and notice when two quiet events together tell a loud story.
5. Write a **ticket** another analyst could act on without asking you a single question.

## The story

The Watchfire is lit and the sentries are reporting. It is your first night on the Watch. The captain hands you a **change calendar** (what was approved today) and says: *"If it is not on the calendar, ask why."* You have one shift to work the queue.

## You'll need

| | |
|---|---|
| **VMs running** | SIEM01 (8 GB), WKS01 (4 GB), WATCHTOWER (2 GB). Fits a 32 GB computer. |
| **Time** | 2–3 hours |
| **Cost** | Free |
| **Skills** | You have done Build the SIEM. You know how to open Threat Hunting and filter by agent |

## Files

| File | What it is |
|---|---|
| **01 Triage Method.md** | The checklist to use on every alert (read first) |
| **02 Shift Guide.md** | Run the shift, then work the queue |
| **03 Ticket Template.md** | One ticket per finding |
| **04 Shift Answer Key.md** | The model verdicts. Look *after* you have written your own |
| `shift-linux.sh` | Events on WATCHTOWER |
| `Run-Shift-WKS01.ps1` | Events on WKS01, and writes today's change calendar |
| `SHA256SUMS` | Checksums for the two scripts |

## Safety — please read

- **Lab VMs only.** The scripts refuse to run anywhere except a machine named `WATCHTOWER` or `WKS01`, and the only network address they contact is `10.10.10.30` (WATCHTOWER).
- **Read both scripts first.** They are short and commented. Never run a script you have not read, in a lab or anywhere else.
- The "attacks" are tiny and harmless: a mistyped password, a new account, and twelve failed SSH logins using made-up usernames. No passwords are guessed and nothing is exploited.
- Run `cleanup` when you are done. The new accounts are real accounts on your lab VMs.
- Verify the scripts: `sha256sum -c SHA256SUMS` (Linux) or `Get-FileHash` (Windows).

## Version note

Rule IDs and alert wording differ between Wazuh releases. The answer key describes what each alert *is*, and tells you to record the IDs your own SIEM shows. This lab was written for Wazuh **4.14**.

## Status and reporting problems

**Status: Beta, untested.** The scripts have not been run on fresh VMs, and the Wazuh alerts have not been confirmed against a live SIEM; the answer key describes what to expect and may need adjusting to what you see. [Lab Status and Reporting Problems](../../00%20Lab%20Foundations/08%20Lab%20Status%20and%20Reporting%20Problems.md) explains what "Tested" will mean.

**Found a problem?** [Open an issue on GitHub](https://github.com/mtadevich94/AegisForge-Labs/issues/new?title=%5BTriage%20Shift%5D%20). Say which step, what you expected and what happened. **Never post passwords or details of your real network.**

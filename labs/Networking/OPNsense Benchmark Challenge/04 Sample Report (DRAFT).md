# OPNsense Benchmark Report: SAMPLE

> **DRAFT FOR REVIEW. This is a mock-up with made-up results.** It shows what a finished report looks like, so you can see the level of detail and the *style of reasoning* expected. Your numbers, settings and findings will be different, and they should be: you measure *your* FW01.
>
> Two things to know before you read it:
> - It uses the eight **area names from the [Benchmark Checklist](01%20Benchmark%20Checklist.md)** in place of benchmark control numbers, because the benchmark's text and numbering belong to CIS. In your report, use the real control numbers from the PDF.
> - Setting names are described the way the OPNsense menus describe them, but check them against your own release before copying anything.
>
> Delete this box when you write your own.

**Name:** Sample Student (fictional) &nbsp; **Date:** December 2026 &nbsp; **Benchmark & version:** CIS OPNsense Benchmark, version as shown on the CIS page when read &nbsp; **Profile:** baseline profile (the lab's choice) &nbsp; **OPNsense version:** the release FW01 ran (26.7 family)

---

## 1. Summary (for a non-technical manager)

I assessed the Gatehouse firewall (FW01) against 38 benchmark controls. Before my changes 14 passed and 19 failed, and 5 were not applicable or could not be judged. I fixed 14 of the failures, adapted 2 to suit a single-person lab, and **chose not to apply 3**, with reasons below. All of the Realm's connectivity tests still pass except one that I expected to change. The one decision I need from you: whether FW01 should send its logs to a separate, hardened log server, which the lab cannot provide and a production firewall should have.

## 2. Scope and method

- **Assessed:** FW01 only, against the baseline profile. **Left out:** WEB01, ADM01 and WKS01 (they are hosts, not the firewall) and the Suricata rule tuning from Module 8.
- **Evidence:** I read settings in the web interface, then confirmed each one in the exported `config.xml`, because the file is repeatable and the screenshots are not. For listening services I compared the UI's services page with the output of `sockstat -4 -l` on the FW01 console.
- **Protection:** snapshots `benchmark-start` on all four VMs before touching anything. Changes in five batches, with a configuration backup and a test-matrix run after each batch. The configuration file stayed on my machine. This report contains the **redacted** diff only.

## 3. Before and after

| | Before | After |
|---|---|---|
| Pass | 14 | 31 |
| Fail | 19 | 3 |
| N/A | 3 | 4 |
| Can't tell | 2 | 0 |
| Deviations accepted | – | 3 |

*How the numbers add up:* 14 failures fixed, 2 adapted (counted as pass), 3 deviations accepted (still shown as fail), and of the 2 "can't tell" one turned out to pass and one not to apply. 38 controls in both columns.

## 4. Change table (the centerpiece)

*The sample shows 8 of the 14 applied changes. A real report lists all of them, one row each.*

| Area / control | Before → After | Why: the attack or failure it reduces | Cost | How I verified it | How to undo |
|---|---|---|---|---|---|
| 1 Management access | Administration web interface reachable from the Garrison zone → reachable only from the Citadel (management) zone | A password-guessing or session attack against the firewall's own login page can come from any zone that can reach it. One zone, one path | I now go through ADM01 to manage FW01 | From WKS01 in Garrison the login page times out. From ADM01 it loads | Re-add the Garrison address to the administration listen/allow settings, or restore the configuration backup from batch 1 |
| 1 Management access | No idle timeout on the web session → 15 minutes | A forgotten logged-in browser tab is an open door to the whole firewall | Re-login after a break | Left a session idle past 15 minutes; the next click returned to the login page | Set the idle timeout back to none |
| 2 Accounts | Shared `root` password used for both console and web → unique long passphrase, stored in my password manager, and the web login for `root` no longer used day to day | A single shared, lab-published password means anyone who has ever seen it holds the keys | One more password to keep safe | Logged in with the new one; the old one is rejected | Restore the configuration backup (and note this removes the new password too) |
| 2 Accounts | SSH allowed password logins → key-only | SSH password guessing is constant on any reachable port. Keys cannot be guessed | I must keep my private key safe, and lockout is possible if I lose it | A password login is refused; the key login works from ADM01 | Re-tick password login in the SSH settings from the console |
| 3 Unneeded services | An unused discovery/helper service enabled → disabled | Every running service is something to patch and something to attack | None found in the lab | `sockstat -4 -l` no longer lists the port | Re-enable the service in its settings page |
| 5 Updates | Behind by one minor update → up to date | Known flaws in older releases are what scanners look for first | A reboot and a few minutes of downtime; snapshot first | Firmware page shows no pending update; test matrix still clean | Restore the `benchmark-start` snapshot |
| 6 Network protections | Ping to the firewall's own address allowed from every zone → allowed from the Citadel only | Answering ICMP from every zone helps an intruder map where the firewall is and confirm routing | Garrison users cannot ping the gateway to troubleshoot | Ping from Garrison times out and the block is logged; from the Citadel it answers | Re-add the allow rule for the Garrison interface |
| 7 Policy hygiene | The default-deny rule on one interface did not log → logs | A block nobody can see is a block nobody can investigate | More log volume | Generated a blocked connection and found it in the firewall log and on ADM01 | Untick the log option on that rule |

## 5. Adapted and deviated controls

| Area / control | Adapted or deviated? | What I did instead, or why I left it | Risk accepted | Compensating control |
|---|---|---|---|---|
| 4 Logging and time | **Adapted** | The benchmark wants several reliable time sources. The lab's NAT network has one gateway, so I configured two public time sources through the WAN side and checked the offset | Low: if both are unreachable the clock drifts slowly | Logs from ADM01 carry their own timestamp for cross-checking |
| 6 Network protections (IPv6) | **Adapted** | The Realm is IPv4-only. Rather than reconfigure IPv6, I confirmed it is not enabled on any interface and left a note to re-assess if the lab ever gains IPv6 | Low | No IPv6 address or rule exists anywhere in the policy |
| 6 Network protections (private addresses on WAN) | **Deviated** | The WAN is itself a private network (`GielinorNAT`). Blocking private addresses there would cut off the whole lab. | In production this would be a real gap. In the lab it is required | The WAN rule base is default-deny, and only one published service is allowed in |
| 2 Accounts (central authentication) | **Deviated** | The benchmark prefers accounts managed centrally. The lab has no directory service for the firewall to use | Medium in production, low here (one admin) | Unique local administrator, key-only SSH, and a note to revisit if the lab ever joins a directory |
| 4 Logging (off-box, long retention) | **Deviated** | A production firewall should send logs to a separate, hardened log platform kept for months. ADM01 is a lab host kept for weeks | Medium: an intruder on ADM01 could tamper with logs | Logs are sent as they happen; ADM01 is only reachable from the Citadel; logs are copied weekly to my own machine |

## 6. Proof the Realm still works

- Gatehouse test matrix **before** (batch 0): *pasted here in a real report.*
- Gatehouse test matrix **after** (batch 5): *pasted here in a real report.*
- **Differences, and the reason for each:** one. A Garrison host can no longer ping the firewall's gateway address. That was intended (row 6 of the change table). Every other result matched the "before" run.

## 7. The diff

The redacted diff of `fw01-before.xml` and `fw01-after.xml` is in my Learning Log repo. Before publishing I removed password hashes, API keys and pre-shared keys, replaced them with `[REDACTED]`, and searched the file for the words *password*, *key* and *secret* to be sure.

| Diff region | Worksheet row it belongs to |
|---|---|
| Web interface listen and allow settings | Management access, row 1 |
| Session idle timeout | Management access, row 2 |
| Account list (hash replaced) | Accounts, row 1 |
| SSH settings | Accounts, row 2 |
| Service enable flags | Unneeded services |
| Firewall rule for ICMP to self | Network protections |
| Logging flag on the default-deny rule | Policy hygiene |

**Could not trace:** one changed region, a timestamp inside the configuration that updates every time you save. It is not a setting.

## 8. What the benchmark didn't cover

A perfect score would not have stopped:

- **A permitted flow used by an attacker.** The published service on WEB01 is allowed in on purpose. If WEB01 is compromised, the attacker is *inside the allowed path*.
- **A compromised management host.** If ADM01 is taken over, the attacker holds the key to FW01.
- **A bad rule I wrote.** The benchmark checks the firewall's settings, not whether my rule base says what I meant. That is what the Rule-Base Audit challenge is for.
- **Time.** The benchmark is a snapshot. Next month's update will reset my work to whatever the new release does by default.

## 9. Ongoing work

| What | How often | Owner |
|---|---|---|
| Check for and apply firmware updates, after a snapshot | Monthly | Me |
| Review the firewall log for blocked admin attempts | Weekly | Me |
| Review who has an account and whose SSH keys are installed | Quarterly | Me |
| Test a configuration restore on a snapshot copy | Quarterly | Me |
| Re-run the assessment against the current benchmark version | When the benchmark or OPNsense changes major version | Me |

## 10. Reflection

The control that surprised me most was restricting ping. I had always thought of ICMP as harmless, and I disliked breaking my own troubleshooting habit for it. If a manager insisted I allow it from every zone again, I would push back by asking what the business gains and offering a compromise: allow it from the one zone that has a reason, and log the rest. The control I would defend hardest is key-only SSH. Of everything I changed, it is the cheapest and it removes an entire class of attack.

# Shift Guide

## 0. Before the shift (15 minutes)

1. Boot **SIEM01**, **WKS01** and **WATCHTOWER**. In Wazuh, confirm both agents show **Active**. Snapshot WKS01 and WATCHTOWER as `triage-start` (so you can repeat the shift).
2. Get the lab files onto both machines (see [Getting the Lab Files](../../00%20Lab%20Foundations/03%20Getting%20the%20Lab%20Files.md)). You need `Run-Shift-WKS01.ps1` on **WKS01** and `shift-linux.sh` on **WATCHTOWER**.
3. **Read both scripts.** Then verify them: `sha256sum -c SHA256SUMS` on WATCHTOWER; `Get-FileHash .\Run-Shift-WKS01.ps1` on WKS01 and compare.
4. Read **01 Triage Method.md**.
5. Open a note file and write the time. Your shift starts now.

> **For a better exercise, ask someone else to run Part 1–4 for you** and not tell you what they do. Alone, try not to look at the scripts' contents more than you must; the point is to judge the *alerts*, not to read the answer from the script.

---

## 1. Run the shift (about 20 minutes, with pauses)

Real events do not arrive all at once. Leave a minute or two between each step.

| Step | Where | Command |
|---|---|---|
| 1 | WKS01, elevated PowerShell | `.\Run-Shift-WKS01.ps1 -Part 1` |
| 2 | WATCHTOWER, as `analyst` (no `sudo` in front) | `./shift-linux.sh part1` (type your real password when asked) |
| 3 | *wait two minutes* | |
| 4 | WKS01, elevated PowerShell | `.\Run-Shift-WKS01.ps1 -Part 2` |
| 5 | *wait two minutes* | |
| 6 | WATCHTOWER, as `analyst` | `./shift-linux.sh part2` |
| 7 | *wait two minutes for the alerts to arrive* | |

Step 1 also writes **`Change-Calendar.md`** next to the script on WKS01. That is today's list of approved changes. Open it and keep it beside you.

---

## 2. Work the queue (60–90 minutes)

1. In Wazuh, open **Threat Hunting** (or **Events**). Set the time range to cover your shift.
2. Start with **both agents** (WKS01 and WATCHTOWER). Sort or filter by **rule level**. Level 7 and above first, then lower.
3. **Group** the alerts that belong together (same machine, same user, same few minutes) and treat each group as one case.
4. For **each group**, work the eight questions in **01 Triage Method.md** and open a ticket from **03 Ticket Template.md**.

### Helpful searches (adjust the field names to what your dashboard shows)

| Goal | Search |
|---|---|
| Everything from one machine | `agent.name: WATCHTOWER` |
| Authentication problems | `rule.groups: authentication_failed` |
| New accounts | `rule.description: *user*` and look for "added" or "created" |
| Windows event numbers | `data.win.system.eventID: 4720` (account created), `4625` (failed logon) |
| What else happened near it | Widen the time range by 10 minutes either side and clear the rule filter |

### Questions to answer in each ticket

- **Who or what performed the action?** (Not only who it affected.)
- **Is it on the change calendar?** Same machine, same action, same day.
- **Is it one event or a pattern?** Count them and note the time span.
- **What do the *other* machine's logs say at the same time?**

### Stuck?

- Do two groups look unrelated? Put their timestamps on one timeline. Then look again.
- Every alert looks "bad"? Check the calendar first; some of this was approved.
- Every alert looks "fine"? Reread the rule description and ask who is performing it.

---

## 3. Close the shift

1. **Rank** your tickets: which one would you want a responder to look at first, and why?
2. **Write a handover note** (5 lines maximum): what is open, what is closed, what you recommend next.
3. **Tune:** pick one alert that created noise. Write down whether you would silence it, and the one reason it would still be safe to silence.

## 4. Compare

Open **04 Shift Answer Key.md** only now. Where your verdicts differ, check whether your **evidence** supports yours. A different verdict with strong evidence is a good answer. Agreement with no evidence is not.

## 5. Clean up

| Where | Command |
|---|---|
| WKS01 | `.\Run-Shift-WKS01.ps1 -Cleanup` |
| WATCHTOWER | `./shift-linux.sh cleanup` |

Or restore both VMs to `triage-start`.

---

## What you should be able to say now

- "I do not judge an alert by its name. I judge it by who did it, whether it was approved, and what happened around it."
- "Two quiet alerts on different machines can be one loud incident."
- "My ticket gives the next person the evidence and the next step, so they do not have to ask me."

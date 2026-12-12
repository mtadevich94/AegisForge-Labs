# Shift Answer Key

Look **after** you have written your own tickets. Rule IDs and wording differ between Wazuh versions: the descriptions below say what each alert *is*; compare with what your dashboard shows, and note the real IDs in your tickets. This key has not yet been checked against a live SIEM.

## Summary

Five groups of alerts. **Two are mistakes, one is approved work, and two are suspicious and connected.** The most dangerous one looks the quietest.

| # | Group | Where | Verdict | Severity |
|---|---|---|---|---|
| 1 | One failed Windows logon, user `labadmim` | WKS01 | **False alarm / mistake** | Low |
| 2 | New local account `ivy.contractor` | WKS01 | **Expected (authorised)**, CHG-1042 | Low |
| 3 | One failed `sudo` attempt, then success | WATCHTOWER | **False alarm / mistake** | Low |
| 4 | About twelve SSH logins for non-existent users, from WKS01's address, in about ten seconds | WATCHTOWER | **Attack / suspicious: escalate** | Medium–High |
| 5 | New account `svc-backup2` added to the `sudo` group, by `analyst` | WATCHTOWER | **Attack / suspicious: escalate** | High |

Groups 4 and 5 belong in **one incident**.

## Group by group

### 1. Failed logon `labadmim` (WKS01): mistake
- Typically a Windows "logon failure: unknown user or bad password" alert (event 4625, level about 5).
- **One** event. The name differs from the real `labadmin` by a single letter, so it is a typo, not a guess from a list.
- Nothing repeats, and no later success or lockout follows.
- Action: close. Optional tuning note: single failed logons are noisy; a count-over-time rule is better.

### 2. New account `ivy.contractor` (WKS01): expected
- Typically a "user account created" alert (event 4720, level about 8).
- **Change calendar CHG-1042** lists exactly this: that account name, on WKS01, today. The account's description even carries the change number.
- Check *who performed it*: your lab administrator account, which is who the calendar allows.
- Action: close, link CHG-1042.

### 3. Failed `sudo`, then success (WATCHTOWER): mistake
- Typically a "failed attempt to run sudo" or PAM authentication-failure alert at a low level, plus a successful sudo.
- One failure by `analyst`, followed within seconds by a successful sudo by the same user. That is somebody mistyping a password and trying again.
- `analyst` is the machine's administrator, and CHG-1043 lets `analyst` do maintenance today.
- Action: close.

### 4. SSH logins for non-existent users (WATCHTOWER): suspicious
- Typically alerts for "attempt to login using a non-existent user" (several of them), and then a **brute-force** rule (frequency based, higher level) as the count passes the threshold.
- About twelve attempts in about ten seconds, **each with a different made-up username** (`admin`, `oracle`, `postgres`, `jenkins` ...). People do not mistype that way; this is a **username list**.
- **Source address is WKS01**, an *internal* workstation. Traffic from inside is more worrying than the same traffic from the internet, because it may mean WKS01 is under someone else's control. It could also be an authorised tester, but **nothing on the calendar** says so.
- No successful login follows (check the auth log), so the guesses failed. That lowers the damage so far; it does not make it harmless.
- Action: escalate; recommend that someone look at WKS01 (running processes, who is logged in).

### 5. New account `svc-backup2` in the sudo group (WATCHTOWER): suspicious, High
- Typically a "new user added" alert (account created) and a "user added to group" alert (the `sudo` group), plus the `sudo` log line showing **who asked for it**: `analyst`.
- **Not on the change calendar.** CHG-1043 covers *operating-system updates* only. Compare with group 2: the same kind of event (a new account), the opposite verdict, **because the calendar decides**.
- Red flags: a name chosen to look like a service account; **administrator rights**; no password set (it cannot be used yet, but it can be given one later, which is how an attacker keeps a way back in).
- **Timing:** minutes after group 4. Password guessing followed by a new privileged account is a classic order of events.
- What the evidence **does not** prove: that the guesses worked. The `analyst` account performed the change, so either `analyst` did it knowingly, someone is using `analyst`'s session, or `analyst`'s password was obtained another way. Write that down honestly.
- Action: **escalate, link to ticket 4, High.** Next steps for a responder: ask `analyst` whether they made it; review the auth log for any successful SSH from WKS01; disable the new account; review `analyst`'s recent commands.

## Model ranking

5 and 4 (as one incident), then 2, 3 and 1 in any order. Everything above those two is closed in a line each.

## Model handover note

> *"Two benign (typo logons on WKS01 and WATCHTOWER). One approved (CHG-1042 contractor account). One INCIDENT open, High: a burst of SSH logins for non-existent users from WKS01 to WATCHTOWER at about HH:MM, followed by an unapproved account `svc-backup2` with sudo rights, created by `analyst` at about HH:MM. Next: confirm with `analyst`, check WATCHTOWER's auth log for successful logins from WKS01, inspect WKS01."*

## Tuning thoughts (one reasonable answer)

- Single failed logons and single failed `sudo` attempts: **do not silence them**, but they should not page anyone; raise the threshold to a count within a time window.
- Never silence "new account" or "added to admin group" alerts. They are rare and important. Instead, make it quick to compare them with the change calendar.

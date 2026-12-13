# Source Register: SAMPLE

> **DRAFT FOR REVIEW. This is a mock-up with made-up results.** It shows what a finished Source Register looks like and the *kind of honesty* it expects, especially in the last two columns. Your results will differ, and they should.
>
> Rule IDs and levels depend on your Wazuh version, so this sample shows **where to write them** rather than guessing numbers. Windows Event IDs are real and stable. Delete this box when you write your own.

A source you have not proven is arriving is a source you do not have.

| Source | Method (agent / syslog) | What I did to test it | Event ID or rule ID found | Alert or raw event only? | What this source cannot tell me |
|---|---|---|---|---|---|
| **WKS01 Windows logs** | Wazuh agent, reading the Windows event logs | Typed a wrong password at a `runas` prompt (failed logon). Created the local account `siemtest`, then deleted it | **4625** (failed logon) naming `nosuchuser`, with WKS01 as the source. **4720** (account created) naming `siemtest`, performed by my admin account | **Alert** for both: each matched a built-in rule (I wrote the rule IDs and levels from my dashboard: ______ ) | It shows *that* an account was created and *who* did it. It cannot tell me **why**, or whether the person at the keyboard was really the account owner. It does not see anything that is not written to the Windows logs (for example, most of what a process does after it starts) |
| **WKS01 Sysmon** | Wazuh agent, reading the Sysmon event channel (added in `ossec.conf`) | Ran `whoami /all` and a few ordinary commands | **Sysmon event 1** (process created), showing the command line and the parent process | **Raw event only** (found in the archives after I turned on full logging). It did not raise an alert | It records that a process started and with what arguments. It cannot tell me whether running `whoami` was **normal for that user or the first step of an intrusion**. That judgment needs a rule, a baseline or a person |
| **WATCHTOWER** | Wazuh agent (DEB), reading the Linux authentication log and journal | Used `sudo` with a wrong password once and then the right one. Added and removed the user `siemtest` | A failed-sudo authentication event, a successful-sudo event, and "new user" and "user deleted" events. Rule IDs and levels: ______ | **Alert** for the failed sudo and the new user. The successful sudo was **low level** and easy to miss | It reads the files on **this** machine. It can't see what happened inside the Flask app or the FTP service unless those write to a log the agent is told to read (I haven't configured that) |
| **DC01** *(optional)* | Wazuh agent | Repeated the failed logon and the account creation on the domain controller | **4625** and **4720** again, plus domain-controller-only events such as **4768** (a Kerberos ticket was requested) | **Alert** for the logon failure. Kerberos events were **raw only** | I can see authentication *requests*. I cannot see anything that happens on a machine with no agent |
| **FW01** *(optional)* | **Syslog** from OPNsense to SIEM01 (no agent possible on the firewall) | Browsed from WKS01 to a blocked destination, then looked for the packet | A `filterlog` line in the archives: source, destination, port, and **block** | **Raw event only.** The default rules did not treat a single block as an alert | It shows each firewall decision, but it **cannot tell me what the traffic was** (the payload), only the addresses and ports, and a **stopped** syslog sender looks the same as a **quiet** firewall |

## Event or alert? (my own words)

An **event** is any single thing a machine writes down: a logon, a process starting, a firewall block. An **alert** is an event that matched a rule someone wrote saying "this is worth a person's attention". The dashboard shows alerts by default, which means everything that did **not** match a rule is invisible until I go looking in the archives. When I ran `whoami`, the SIEM *received* it, and no alert fired. So "my SIEM didn't alert" does not mean "nothing happened". It can also mean "nobody wrote a rule for this", and the second is the dangerous one.

**Did `whoami` deserve an alert?** On its own, no: administrators run it all day, and an alert on every run would train everyone to ignore alerts. It *would* deserve attention if it ran from a web server's process, or at 3 a.m., or right after a failed-logon burst. That is the difference between a **rule** and **context**.

## Gaps

1. **How would I notice a silent agent?** Today I would not. The dashboard shows an agent as *Disconnected* only if I look. A real SIEM needs an alert for "this source has stopped sending" and a regular check that each source in this table has produced *something* in the last hour.
2. **Which machines have no logging?** WEB01 and ADM01 from the Gatehouse (never onboarded), and any lab VM I did not put an agent on. Anything running on them is invisible to this SIEM.
3. **What would I add next, and why?** I would onboard the **web server** (WEB01), because it is the machine the outside world can reach, so it is the most likely to be attacked first, and right now I would learn about a compromise there only by accident.

## Notes to myself

- I turned `logall_json` back to `no` after the test, and checked free disk space with `df -h`, because the archives grow fast.
- Nothing here contains a real password, license key or address from my own network.

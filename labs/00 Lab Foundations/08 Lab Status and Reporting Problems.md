# Lab Status and Reporting Problems

Every AegisForge lab carries a **Status** line near the top of its README. This page says what the two statuses mean, what has been checked so far in each lab, and how to tell us when something is wrong.

## What the statuses mean

| Status | Meaning |
|---|---|
| **Tested** | The maintainer has run **every module** on fresh VMs, from snapshots, following **only the written guide**, and fixed what broke. The guide, scripts and answer key agree with what actually happens. |
| **Beta** | The lab is built and its files have been checked (see below), but it has **not** yet had that full run. It is usable, and you should expect rough edges: a menu name that moved, a command that needs `sudo`, a number that differs from the key. |

**All labs are currently Beta.** That is the honest state, and it is why your reports matter. A lab moves to Tested after a clean end-to-end run, and its README status line changes with it.

## What has been checked so far

| Lab | Status | Checked so far |
|---|---|---|
| Linux Administration | Beta | Guide, setup script and answer key were audited for consistency in October 2026. Not re-run end to end since those fixes. |
| Windows Administration | Beta | Same audit as Linux. The setup script has not been re-run end to end since the fixes. |
| Packet Watch (Wireshark) | Beta | The six captures and the Answer Key were checked with tshark against the files as shipped, and the WATCHTOWER script passes shellcheck. The two WKS01 PowerShell scripts have not yet been run on a fresh Windows VM. |
| Hardening Challenge | Beta | Checklist written and cross-checked. Its commands (firewalld, sshd, SMB and others) have not all been run. |
| Tiered Admin | Beta | Guide, scripts and key written together. The PowerShell scripts have not yet been run on a real domain. |
| Fortifying AD | Beta | Written from Microsoft documentation. GPO paths, setting names and event IDs have not been verified on real VMs. |
| Vulnerability Management | Beta | Written from general knowledge of Nessus. Install steps and scan prerequisites have not been checked against Tenable's current documentation, and the lab has not been run. |
| The Gatehouse (Network Segmentation) | Beta | Guide and scripts written and cross-checked. Not yet run on real VMs. The PowerShell test script is untested. |
| Firewall Rule-Base Audit | Beta | Both rulesets pass the `nft -c` syntax check, and the Auditor's Key was built from the files. No learner has worked through it yet. |
| Detection and Beaconing | Beta | The reference rules load in Suricata 7.0.3 and fire on the shipped captures. The Zeek commands in the setup guide are untested. |
| OPNsense Benchmark | Beta | Written against OPNsense documentation and the CIS benchmark's structure. Not yet run against a real FW01. Check the benchmark version before you start. |
| Build the SIEM | Beta | Not yet run end to end. Menu names and output may differ. |

The [Getting the Lab Files](03%20Getting%20the%20Lab%20Files.md) guide has not been run on a real VM either.

## How to report a problem

1. **Check the lab's Stuck? and Troubleshooting sections first.** Many rough edges have a known fix.
2. **Search the existing issues** at [github.com/mtadevich94/AegisForge-Labs/issues](https://github.com/mtadevich94/AegisForge-Labs/issues). Someone may have reported it, and you can add what you saw.
3. **Open a new issue.** Use the link at the bottom of the lab's README (it fills in the lab's name in the title), or click **New issue** on the issues page. A free GitHub account is enough.
4. **Tell us**, in this order:
   - the lab, and the module or step number;
   - what you expected, and what happened;
   - your computer (Windows, macOS or Linux), your VirtualBox version, and which VM;
   - a short piece of the error text or output, pasted as text.
5. **Redact first.** Never post passwords, license keys (for example your Nessus activation code), or details of your real home or work network. The lab passwords are published, so those are fine.

Typos and unclear sentences count as problems too. A lab that confused you will confuse the next person.

If you find a security problem in a third-party product while doing a lab, report it to that product's maker, not here.

## For the maintainer: promoting a lab to Tested

1. Restore fresh VMs from their start snapshots.
2. Work through every module using only the written guide and the setup guide.
3. Fix every mismatch in the guide, scripts or key, and re-run the part that broke.
4. Change the lab README's Status line to **Tested**, and its row in this page, and note the date and the OPNsense, Windows or Nessus version used.

### Optional: add an issue form

GitHub can pre-fill the issue body for people. To turn that on, create a file named `.github/ISSUE_TEMPLATE/lab-problem.md` in the repository (an editing tool on the maintainer's computer may not be allowed to write inside `.github`, so do this in VS Code or on github.com) with this content:

```markdown
---
name: Lab problem
about: Something in a lab is wrong, unclear or broken
title: "[Lab name] "
labels: []
---

**Which lab, and which module or step?**

**What did you expect to happen?**

**What happened instead?**
(Paste a short piece of the error text or output. Redact passwords, license keys and any details of your real network.)

**Your setup**
- Computer (Windows / macOS / Linux):
- VirtualBox version:
- Which VM(s):

**Anything else?**
```

After it is pushed, issues opened from the lab READMEs can use it by adding `template=lab-problem.md&` to the link's query string.

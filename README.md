# AegisForge Labs

Hands-on labs that pair with the [Project AegisForge](https://projectaegisforge.com) roadmaps. Each lab gives you instructions and, usually, a script that sets up a VM, so you practice a skill instead of just reading about it.

All labs share **one virtual environment**: the same VMs on the same virtual networks. You can start on any roadmap, and what you build carries forward into the next lab and, later, the Cybersecurity phase.

## Start here

**New to the labs, or jumping in on a later roadmap?** Open [Lab Foundations](labs/00%20Lab%20Foundations/README.md). It tells you which VMs a lab needs, how to build the ones you're missing, and how to check each one is ready.

## How to use these labs

1. Clone this repo (or download the folder for the lab you want).
2. Open the lab's own `README.md`. Its **Requires** block lists the VMs it needs and their state.
3. Build any missing VMs from the [VM cards](labs/00%20Lab%20Foundations/VM%20Cards/) and snapshot before you begin.
4. **Read every script before you run it.** Each one is plain text in this repo. Know what it will do before you execute it.
5. When you finish, follow the lab's cleanup steps.

## Lab index

| Roadmap | Lab | Topic | Difficulty | Est. time |
|---|---|---|---|---|
| Foundations | [Lab Foundations](labs/00%20Lab%20Foundations/README.md) | Shared VMs, networks, addresses, build cards | Start here | 1–2 hours |
| Systems Administration | [Linux Labs](labs/01%20Systems%20Administration/Linux%20Labs) | Navigating and searching the Linux filesystem | Beginner | 30–45 min |
| Systems Administration | [Windows Labs](labs/01%20Systems%20Administration/Windows%20Labs) | Navigating and searching Windows; building the domain | Beginner | 30–45 min |
| Systems Administration | [Wireshark Labs (Packet Watch)](labs/01%20Systems%20Administration/Wireshark%20Labs) | Investigating network traffic with Wireshark | Beginner | 4–6 hours |
| Systems Administration | [Vulnerability Management Challenge](labs/01%20Systems%20Administration/Vulnerability%20Management%20Challenge) | Open-ended: scan your lab with Nessus Essentials, prioritize, fix, rescan and report | Intermediate | 6–10 hours |
| Systems Administration | [Hardening Challenge](labs/01%20Systems%20Administration/Hardening%20Challenge) | Open-ended: harden your lab VMs with a checklist, then your home network | Beginner–Intermediate | 4–8 hours |
| Systems Administration | [Tiered Admin Labs](labs/01%20Systems%20Administration/Tiered%20Admin%20Labs) | Tiering an Active Directory domain | Intermediate | 6–8 hours |
| Systems Administration | [Fortifying AD Labs](labs/01%20Systems%20Administration/Fortifying%20AD%20Labs) | Guided: remove NTLM, SMB and LDAP legacy risk without breaking a mixed domain | Intermediate | 8–12 hours |
| Networking | [Network Segmentation Labs (The Gatehouse)](labs/02%20Networking/Network%20Segmentation%20Labs) | Four-zone OPNsense firewall design, testing and monitoring | Intermediate | 8–12 hours |
| Networking | [Firewall Rule-Base Audit Challenge](labs/02%20Networking/Firewall%20Rule-Base%20Audit%20Challenge) | Open-ended: audit a 54-rule firewall ruleset against a written policy, find the drift, clean it up | Intermediate | 3–5 hours |
| Networking | [OPNsense Benchmark Challenge](labs/02%20Networking/OPNsense%20Benchmark%20Challenge) | Open-ended: measure the Gatehouse firewall against the CIS OPNsense Benchmark and write a hardened config, with a reason for every change | Intermediate | 4–6 hours |
| Networking | [Detection & Beaconing Challenge](labs/02%20Networking/Detection%20and%20Beaconing%20Challenge) | Open-ended: write Suricata rules, then hunt a hidden beacon through a night of normal traffic | Intermediate–Advanced | 4–8 hours |
| Networking | [Network Sensor Challenge (The Sentry Post)](labs/02%20Networking/Network%20Sensor%20Challenge) (Beta, untested) | Build a passive Suricata and Zeek sensor on the DMZ, write a rule, correlate alerts with logs, tune the noise | Intermediate | 4–6 hours |
| Networking | [VPN Challenge (The Outpost Road)](labs/02%20Networking/VPN%20Challenge) (Beta, untested) | Build a WireGuard and IPsec site-to-site tunnel and a remote-access VPN on OPNsense, prove encryption, then troubleshoot six faults | Intermediate | 6–8 hours |
| Cybersecurity | [Build the SIEM](labs/03%20Cybersecurity/Build%20the%20SIEM) (Beta, untested) | Wazuh SIEM collecting from Windows, Linux and the firewall | Intermediate | 4–6 hours |
| Cybersecurity | [Alert Triage Shift (The Night Watch Rounds)](labs/03%20Cybersecurity/Alert%20Triage%20Shift) (Beta, untested) | Work a SIEM alert queue: mistakes, approved changes and a real incident. Verdicts, evidence and tickets | Intermediate | 2–3 hours |
| Cybersecurity | [Phishing Investigation Challenge (The Mail Room)](labs/03%20Cybersecurity/Phishing%20Investigation%20Challenge) (Beta) | Eight made-up emails: read headers, judge authentication, decode a QR code, give each a defensible verdict. No VMs | Beginner–Intermediate | 3–4 hours |

## Safety notice

These labs run inside disposable VMs, not on a machine you care about.

- Review each script yourself before running it.
- Keep lab VMs on VirtualBox NAT Networks and Internal Networks. **Never bridge them to your real network.**
- Lab VMs are deliberately weak. Don't reuse real passwords or expose them to the internet.
- They are for learning, not for production, and shouldn't be pointed at anything sensitive.

## Contributing

Found a bug, or want to suggest a lab? Open an issue using the templates in `.github/`. Pull requests are welcome; see the PR template.

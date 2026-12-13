# Sentry Answer Key

Try first. These are model answers; your numbers will differ.

## Module 1

| Conversation | Crosses `realm-market`? | Seen by SENTRY? |
|---|---|---|
| WEB01 ↔ firewall | Yes | Yes |
| WKS01 ↔ WEB01 | Yes (it passes through the firewall's DMZ leg) | Yes |
| ADM01 ↔ firewall (Citadel side) | No | No |
| WKS01 ↔ ADM01 | No | No |

Model coverage statement: *"SENTRY sees everything entering or leaving the DMZ, including every client that reaches WEB01. It is blind to traffic that stays inside Garrison or Citadel, to anything on the WAN side, and to the contents of encrypted sessions (it sees who talked to whom, how much and for how long). Covering Citadel would need a second sensor leg on `realm-citadel`."*

## Module 2

- `fast.log` is one line per alert for humans. `eve.json` is full structured detail (addresses, ports, protocol fields, flow id) for programs and SIEMs.
- Your `LAB test request seen` alert (sid 9000001) should appear once per marked request.

## Module 3

Expect the answers to vary. A good answer states the command used, for example:

```bash
jq -r '."id.resp_p"' conn.log | sort | uniq -c | sort -rn | head -1
```

## Module 4

The `uid` field is Zeek's connection ID. It ties `conn.log`, `http.log`, `dns.log` and the rest together. A good runbook: *alert → note time and the two addresses and port → find that connection in `conn.log` → take its `uid` → search every other log for that `uid`.*

## Module 5

Typical result: a plain SYN scan produces a burst of alerts from the scan-detection rules and few others. Reasonable candidates to suppress in a lab: informational policy rules about protocols you intentionally run. Unreasonable: any rule about scans, exploits or malware you cannot explain. The report must give the rule's `sid`, why it does not matter here, and the before and after counts.

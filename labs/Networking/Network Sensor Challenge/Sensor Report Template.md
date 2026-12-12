# Sensor Report

**Name / date:**

## 1. Placement
Diagram (hand-drawn is fine): where SENTRY sits, which adapter listens, what it connects to.

## 2. Coverage statement
"This sensor sees…  It is blind to…  To close the gap I would…"

## 3. Evidence it works
- The Suricata alert you triggered (paste one `fast.log` line).
- One Zeek `conn.log` entry for the same event.

## 4. Runbook
"Given a Suricata alert, I find the whole conversation by…" (numbered steps)

## 5. Tuning
| | Count |
|---|---|
| Alerts before the change | |
| Alerts after the change | |

Rule suppressed (sid and name):
Why it does not matter in this environment:

## 6. What I would do next
(One or two sentences: a second sensor, a SIEM, more rules.)

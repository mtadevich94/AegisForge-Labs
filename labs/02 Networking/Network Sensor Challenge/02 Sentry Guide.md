# Sentry Guide

Six modules. Take a VirtualBox snapshot of SENTRY before Module 2 and before Module 6. Keep a notes file: the report template at the end asks for what you found.

Throughout, `<WEB01-IP>` is WEB01's address (run `ip -br a` on WEB01; in the Gatehouse it is in `10.20.20.0/24`).

---

## Module 1 — Place the sentry

**Goal:** know exactly what your sensor can and cannot see.

A sensor only sees traffic that passes the wire it listens on. Placement is the most important decision you make, and the one most often gotten wrong.

1. On SENTRY run `sudo tcpdump -i enp0s8 -nn` and leave it running.
2. On WEB01 browse to itself and to the firewall: `curl -s http://10.20.20.1 -o /dev/null` (or any address on the firewall).
3. From WKS01 (in `realm-garrison`) open WEB01's web page, if the Gatehouse policy allows it.
4. From ADM01 (in `realm-citadel`) ping the firewall's Citadel address.

For each of the three, did SENTRY see it? Fill in this table in your notes:

| Conversation | Crosses `realm-market`? | Seen by SENTRY? |
|---|---|---|
| WEB01 ↔ firewall | | |
| WKS01 ↔ WEB01 | | |
| ADM01 ↔ firewall (Citadel side) | | |
| WKS01 ↔ ADM01 | | |

**Think about it:** which conversations does a sensor on `realm-market` miss entirely? Where would you need a second sensor to cover them? Write a one-paragraph *coverage statement* ("this sensor sees X and is blind to Y"). It goes in your report.

---

## Module 2 — Suricata: signature alerts

**Goal:** run an IDS on the live DMZ and make it alert on something you chose.

1. Tell Suricata which interface to watch. Edit `/etc/suricata/suricata.yaml`. Under `af-packet:`, set:

   ```yaml
   af-packet:
     - interface: enp0s8
   ```

   Also set `checksum-checks: no` (find the `stream:` section for `checksum-validation: no`, or the global `checksum-checks`; the file's comments explain). Virtual NICs often produce checksums the IDS would otherwise distrust.

2. Fetch the free Emerging Threats Open ruleset:

   ```bash
   sudo suricata-update
   ```

3. Add your own rule. Create `/var/lib/suricata/rules/lab.rules` and add:

   ```
   alert http any any -> any any (msg:"LAB test request seen"; http.user_agent; content:"AegisForge-Lab"; sid:9000001; rev:1;)
   ```

   Then tell Suricata to load it: in `suricata.yaml`, under `rule-files:`, add `- lab.rules`.

4. Test the configuration, then start Suricata:

   ```bash
   sudo suricata -T -c /etc/suricata/suricata.yaml
   sudo systemctl restart suricata
   sudo systemctl status suricata --no-pager
   ```

5. From **WEB01**, send a request that carries the marker:

   ```bash
   curl -A "AegisForge-Lab" http://<WEB01-IP>/
   ```

   (A request to WEB01 from WEB01 may never touch the wire. If SENTRY does not see it, run the `curl` from **WKS01** or **WATCHTOWER** against WEB01 instead.)

6. On SENTRY, look for the alert:

   ```bash
   sudo tail -n 5 /var/log/suricata/fast.log
   sudo jq 'select(.event_type=="alert")' /var/log/suricata/eve.json | tail -n 40
   ```

**Questions:** What do `fast.log` and `eve.json` each give you? Which would a person read, and which would a program read?

**No alert?** Check, in order: Suricata is running; your rule parses (`sudo suricata -T`); the request really crossed `realm-market` (Module 1); `/var/log/suricata/suricata.log` for errors.

---

## Module 3 — Zeek: a record of everything

**Goal:** get a structured log of every conversation, and ask it questions.

Suricata answers "did something match a rule?" Zeek answers "what happened?", which is the question you ask *after* an alert, and the only tool you have for things no rule anticipated.

1. Tell Zeek which interface to watch. Edit `/opt/zeek/etc/node.cfg` and set `interface=enp0s8` under `[zeek]`.
2. Turn on JSON logs (easier to process). Add to `/opt/zeek/share/zeek/site/local.zeek`:

   ```
   @load policy/tuning/json-logs
   ```

3. Deploy:

   ```bash
   sudo /opt/zeek/bin/zeekctl deploy
   sudo /opt/zeek/bin/zeekctl status
   ```

4. Generate some normal traffic: browse WEB01 from WKS01, run a few `nslookup` commands, `curl` a couple of sites from WEB01 (if the Gatehouse egress rules allow it).

5. Look at the logs:

   ```bash
   cd /opt/zeek/logs/current
   ls
   jq -c '{src:."id.orig_h", dst:."id.resp_h", port:."id.resp_p", svc:.service, dur:.duration}' conn.log | head
   jq -r '.query' dns.log | sort | uniq -c | sort -rn | head
   ```

**Answer these from the logs, not from memory:**

1. How many connections did WEB01 make in the last 10 minutes, and to how many different destinations?
2. Which destination port received the most connections?
3. What was the longest-lasting connection?
4. Which DNS names did WEB01 ask for?

---

## Module 4 — Correlate: one event, two tools

**Goal:** follow a single event from the alert to the full story.

1. Send the marked request again from a *different* machine (WKS01 or WATCHTOWER): `curl -A "AegisForge-Lab" http://<WEB01-IP>/`.
2. In Suricata's `eve.json`, find the alert and note the **timestamp, source address, destination address and destination port**.
3. In Zeek's `conn.log` find the matching connection (same two addresses and port, within a second of the alert). Note its `uid`.
4. In Zeek's `http.log` find the request with the same `uid`. What *else* did that client ask for?

Write your steps down as a mini-runbook: *"Given a Suricata alert, here is how I find the whole conversation."* That is analyst work, and the runbook goes in your report.

---

## Module 5 — Tune: the quiet-by-design sensor

**Goal:** see real noise, reduce it for a reason, and prove the result.

1. Count today's alerts by rule so far:

   ```bash
   sudo jq -r 'select(.event_type=="alert") | .alert.signature' /var/log/suricata/eve.json | sort | uniq -c | sort -rn
   ```

2. From **WATCHTOWER** (the "outside world"), scan WEB01 once. **Lab addresses only.**

   ```bash
   nmap -sS -p 1-1000 <WEB01-IP>
   ```

3. Count again. What new rules fired? How many alerts did a single scan produce?
4. Pick **one** rule that fires but you decide is not worth an analyst's attention in *this* environment (for example, a policy rule about a harmless protocol). Write down *why*. Then suppress it:

   ```bash
   echo "2210054" | sudo tee -a /etc/suricata/disable.conf   # replace with YOUR rule's sid
   sudo suricata-update
   sudo systemctl restart suricata
   ```

5. Repeat the scan and count again. Record **before and after**.

> **The rule of tuning:** you may silence a rule only if you can say *why it does not matter here*. "It was loud" is not a reason. Never silence a rule you do not understand.

---

## Module 6 — Report and reset

1. Fill in **03 Sensor Report Template.md**: placement diagram, coverage statement, the Module 4 runbook, and the Module 5 before and after.
2. Optional: ship `eve.json` to a SIEM. If you have built the [SIEM lab](../../03%20Cybersecurity/Build%20the%20SIEM/README.md), a Wazuh agent on SENTRY can read `/var/log/suricata/eve.json`.
3. Restore SENTRY to `sentry-clean` when you are done, or keep it running as your DMZ sensor.
4. Publish your report (with anything lab-specific removed) as a write-up. That is a portfolio piece, and the one this route's final camp asks for.

---

## What you should be able to say now

- "My sensor sees *this* and is blind to *that*, and here is the diagram."
- "Suricata tells me a rule matched. Zeek tells me everything else that conversation did."
- "I tuned out one rule because…, and alert volume went from N to M."

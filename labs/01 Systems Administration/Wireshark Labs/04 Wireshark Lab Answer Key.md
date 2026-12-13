# Packet Watch: Answer Key

**Open this after you have tried the module.** Finding the answer is the skill; reading it here teaches you what the answer was, not how to find it. If you are stuck, use the hints in the Lab Guide first.

## How to use this key

- Answers are for the **six pcaps in `pcap/`**, exactly as shipped (check them against `SHA256SUMS`). Frame numbers, timings and counts below come from those files.
- **Live captures differ.** If you captured your own traffic in the full lab, your frame numbers, ports, timings and addresses will not match. The *reasoning* in each answer still applies.
- Every answer was checked against the pcaps with `tshark` 4.2. Wireshark menus and field names move around a little between versions. If a filter field is not found, search the field name in the filter bar's autocomplete.
- Each module shows a **filter or menu path** next to the answer so you can see how to get there. The *Rule of the Watch* applies: point at evidence.

---

## Module 1: The Wire Is Talking

**Pcap-only route:** use `01-warmup.pcap`. **Full-lab route:** your own capture. Your numbers will differ, so these are the answers for the pcap.

1. **Three panes.** *Packet List* (top: one line per packet), *Packet Details* (middle: the selected packet's protocol layers, expandable), *Packet Bytes* (bottom: the raw bytes in hex and ASCII).
2. **Packets.** 32 packets in total; 30 of them match `ip.addr == 10.10.10.20`. The other two are the ARP exchange (WKS01 asking for the gateway's hardware address). ARP has no IP header, so an `ip.addr` filter doesn't match it.
3. **Protocols** (`Statistics → Protocol Hierarchy`): Ethernet, ARP (2 frames), IPv4, UDP/DNS (12), ICMP (8), TCP (10, of which 2 are HTTP). **DNS has the most packets** (12).
4. **Expected vs surprising.** The script's name lookups, pings and a web request explain DNS, ICMP, TCP and HTTP. ARP often surprises people: it happens first, before any IP traffic, so the host can learn the gateway's hardware address.

## Module 2: Ask the Directory

**Pcap:** `01-warmup.pcap`

1. **`dns` matches 12 packets** (six query and response pairs). The DNS server is **`10.10.10.10`** (DC01).
2. **`watchtower.gielinor.local` → `10.10.10.30`.**
3. **`wizard-tower-backup.gielinor.local` failed.** The response's *Flags → Reply code* is **3 (No such name, NXDOMAIN)** and it contains no answer records.
4. **The reverse lookup (PTR)** asked for `30.10.10.10.in-addr.arpa`, which is the address `10.10.10.30` written backwards. The answer was `watchtower.gielinor.local`.
5. **Slowest and fastest** (`dns.time`): fastest is `tryhackme.com` (A) at about **6.8 ms**; slowest is `www.professormesser.com` (A) at about **29.8 ms**. Your values will differ a little if you read them to more decimals.
6. **An AAAA record holds an IPv6 address** (128 bits), the IPv6 equivalent of an A record. The reply was a **normal "no error" response with zero answers**: the name exists, but it has no IPv6 address. That is different from NXDOMAIN (Q3), where the name doesn't exist at all.
7. **Request TTL is 128, reply TTL is 64.** Windows starts the counter at 128 and Linux at 64. The difference is a clue to what operating system sent each packet. (Both numbers are the *starting* value, because the hosts are one hop apart.)
8. **Filters:**
   - Only WKS01 and the DNS server: `ip.addr == 10.10.10.20 && ip.addr == 10.10.10.10`
   - Everything except DNS and ARP: `!(dns || arp)`

## Module 3: Handshakes and Conversations

**Pcap:** `02-http-login.pcap`

1. **First SYN:** frame **3**, source port **56642**.
2. **Three-way handshake:** frame 3 `SYN` → frame 4 `SYN, ACK` → frame 5 `ACK`.
3. **Options in the SYN:** **MSS 1460** means the largest chunk of data (not counting headers) the sender will accept in one segment. 1460 is the usual figure for Ethernet, which carries 1,500 bytes, minus 40 for the IP and TCP headers. **Window scale 8** means the advertised window is multiplied by 2⁸ = 256, so a connection can have far more data in flight than the old 65,535-byte limit allows.
4. **Two TCP conversations** (`Statistics → Conversations → TCP`). The first (port 56642) carried the most: about 2,071 bytes, against about 1,813 for the second.
5. **Follow → TCP Stream.** By default Wireshark colours the **client's** data red and the **server's** data blue. The first connection used **14 packets** from SYN to final ACK.
6. **It ends with FINs.** The client (`10.10.10.20`) sends `FIN, ACK` first (frame 14), the server answers `FIN, ACK` (frame 15), and the client sends the last `ACK` (frame 16). Nobody sent a RST, so it was a clean close.
7. **The biggest gap is about 6.5 seconds** (between frame 9 at 0.243 s and frame 10 at 6.746 s). A person was **typing the username and password** into the login form.

## Module 4: The Postcard

**Pcap:** `02-http-login.pcap`

1. **Requests** (`http.request`): `GET /login`, `POST /login`, `GET /dashboard`, `GET /favicon.ico`.
2. **Username `Navi`, password `Hey-Listen!2026`.** Two ways: *Follow → HTTP Stream* on the POST shows the body `username=Navi&password=Hey-Listen%212026`; or in *Packet Details*, expand *HTML Form URL Encoded*, where the fields are already decoded. (`%21` is `!`.)
3. **Status `302 Found`**, redirecting the browser to **`/dashboard`**. A 302 after a POST is how most sites say "login worked, now go here".
4. **`Set-Cookie: session=eyJ1c2VyIjoiTmF2aSJ9...; HttpOnly; Path=/`**. It is a **session token**: the server's way of remembering you are logged in. Whoever presents it is treated as `Navi`, with no password needed (session hijacking). The first part is Base64 and decodes to `{"user":"Navi"}`. `HttpOnly` stops page scripts reading the cookie, but it does nothing against someone watching the network. There is no `Secure` flag either, which would have kept it off plain HTTP.
5. **An HTML comment:** `<!-- TODO: remove legacy HTTP login before the Vaultkeeper finds out -->`. It shows the developers *know* the plaintext login is a problem and hid it from the person responsible. The response headers also announce the server software (`Werkzeug/3.0.4 Python/3.12.3`), which helps an attacker pick exploits.
6. **`Mozilla/5.0 (Windows NT 10.0; Win64; x64) Firefox/131.0`.** A person on a 64-bit Windows 10 or 11 machine using Firefox. Compare it with the `python-requests` agent you will meet in Module 8.
7. **Four objects** in `File → Export Objects → HTTP`: the login page, the login redirect, `/dashboard`, and `/favicon.ico` (a 404 page). The exact names Wireshark shows vary a little between versions.
8. **Model answer for a manager:** *"Our intranet login sends the username and password across the network as plain text. Anyone who can see the network traffic, such as someone on the same Wi-Fi or an infected machine, can read them and the login cookie, and then sign in as that person. The single change that stops this is to serve the site over HTTPS (encrypted) and turn the plain-HTTP login off."*

## Module 5: The Vaultkeeper's Ledger

**Pcap:** `03-ftp-session.pcap`

1. **Commands in order:** `USER`, `PASS`, `SYST`, `PWD`, `PASV`, `LIST`, `TYPE I`, `PASV`, `RETR vault-notes.txt`, `QUIT`.
2. **Username `vaultkeeper`, password `Ph0enix-Ash#42`**, in frames 6 (`USER`) and 10 (`PASS`). The server answers `230 Login successful`.
3. **Connections:** the **control channel is port 21**. The two **data channels are ports 40066 and 40133** (the server's side). Sort the Conversations window by start time and you will see them open and close during the transfers.
4. **`227 Entering Passive Mode (10,10,10,30,156,130)`** → 156 × 256 + 130 = **40066**, which matches the first data connection (the directory listing). The second `PASV` ends `156,197` → 156 × 256 + 197 = **40133**, the file download.
5. **Files:** `vault-notes.txt` (156 bytes) and `payroll-vault.csv` (203 bytes).
6. **The downloaded file** is `vault-notes.txt`. It reads: *"Vaultkeeper's notes -- DO NOT SHARE / The portal admin account reuses the FTP password. / Backup rotation: Fridays at 02:00. / `FORGE{plaintext_is_a_postcard}`"*. The flag is **`FORGE{plaintext_is_a_postcard}`**.
7. **`220 (vsFTPd 3.0.5)`** in the greeting banner, sent to anyone who connects.
8. **In common:** both send **usernames and passwords in readable text**, and both send **the data itself unencrypted**, so anyone on the path can read it. (Also acceptable: neither proves the server's identity, and both announce software versions to anyone who connects.)

## Module 6: The Sealed Letter

**Pcap:** `04-tls-contrast.pcap`

1. **`tls.handshake.type == 1` gives two Client Hellos:** one to `watchtower.gielinor.local` (`10.10.10.30`) and one to `www.professormesser.com` (`104.21.34.88`).
2. **The SNI** is `watchtower.gielinor.local` (and `www.professormesser.com` in the second). It is sent in clear because the server has to know **which site** you want before it can choose the right certificate, and that happens **before** any encryption keys exist. One address can host many sites. (Newer designs such as Encrypted Client Hello aim to hide it.)
3. **TLS 1.3.** The Server Hello's `supported_versions` extension shows `0x0304`. The record-layer version still says 1.2 (`0x0303`) for compatibility with older equipment, which is why you must check the extension. The cipher suite is `TLS_AES_128_GCM_SHA256`.
4. **The search finds nothing.** The password is **not present in the bytes** of the capture, which proves the login was encrypted. The hostname `watchtower`, by contrast, *does* appear in clear (in the DNS lookup and the SNI).
5. **You cannot read the method or URL.** An eavesdropper still learns: **who** (both IP addresses), **which site** (the SNI and the DNS lookup), **when** (timestamps), **how much** (bytes in each direction), **how long and how often** (connection timing), and the **TLS version and cipher**. That the client visited two sites one after the other is also visible.
6. **The browser warns because the certificate isn't trusted.** The lab's Watchtower uses a **self-signed certificate**, not one issued by a certificate authority the browser already trusts. To trust a certificate a browser needs: a chain leading to a trusted authority, a name that matches the site, and a date that hasn't expired. **Encryption still happens**. The warning is about *identity* ("I can't prove this is who it claims to be"), not about whether the traffic is encrypted. Clicking through means you accept an unverified identity.
7. **"HTTPS protected the password but not the *metadata*."** The content was hidden, but who talked to whom, when, how much, and which site were all still visible. For a defender that metadata is often enough to see a pattern. (See the Detection & Beaconing Challenge.)

## Module 7: Footsteps at the Gate

**Pcap:** `05-scan.pcap`

1. **The other host is `10.10.10.66`**, with about 2,052 packets against Watchtower's 2,062. It is the "stranger": it appears nowhere in the earlier captures, and no one has any reason to send a server thousands of packets in seconds.
2. **1,024 SYN packets** to **1,024 different ports** (every port from 1 to 1024, once each).
3. **Randomised, not sequential.** The first probes go to 496, 430, 422, 428, 206, 695... Add `tcp.dstport` as a column to see the order.
4. **Source port 54321 for every probe, TCP window 1024.** A real browser picks a new source port for each connection and normally advertises a larger window and extra TCP options. The probes carry only an MSS option, while the lab's legitimate SYNs also include window scaling and SACK. A single fixed source port and a tiny window point to a **scanning tool**.
5. **Open ports** (`tcp.flags.syn == 1 && tcp.flags.ack == 1 && ip.src == 10.10.10.30 && ip.dst == 10.10.10.66`): **21** (FTP), **22** (SSH), **80** (HTTP), **443** (HTTPS). Without the `ip.dst` part you also see one `SYN, ACK` to `10.10.10.20`. That is WKS01's earlier ordinary web request, not the scan.
6. **The scanner sent a `RST`** (frame 395, for port 22). It never completes the handshake with an ACK. It learned the port was open from the `SYN, ACK`, then dropped the connection. The connection is only **half-open**, which is quick and often escapes application logs.
7. **About 0.9 seconds.** The scan runs from about 2.729 s to 3.651 s.
8. **At 2.43 s the scanner sent `Who has 10.10.10.30? Tell 10.10.10.66`** and Watchtower replied with its hardware address. ARP is **not routed**, so the scanner is on the **same local network** as Watchtower. This is not an attack from the internet. It is a machine inside.
9. **A single sharp spike:** more than a thousand SYNs in under a second against a near-silent background. No human using a browser produces that.
10. **Any three** of: many SYNs from one source to many different ports in a short time; a very high ratio of SYNs to completed connections; many RSTs coming back from the target; a fixed source port or unusual window or options; one source touching sequential or randomised ports across the range; connections that are opened and dropped without any data.

## Module 8: The Night of the Stranger

**Pcap:** `06-incident.pcap`. All times are seconds from the start of the capture.

### Part A

1. **The attacker is `10.10.10.66`.** In `Statistics → Conversations → IPv4`, it is the odd host: a conversation with Watchtower of 358 packets that starts at about 40.5 s, after a quiet start. It also ran the scanner, the brute-force tool and the FTP theft.
2. **Recon:** 14 ports, **21, 22, 23, 25, 53, 80, 110, 135, 139, 443, 445, 3306, 3389, 8080**, from about **40.53 s to 40.54 s**, a few hundredths of a second.
3. **Brute force:** the username is **`Zelda_Warden`**. There were **20 login attempts** to `POST /login`: **19 failed and 1 succeeded**. A failure is **`401 Unauthorized`**. The success is **`302 Found`** (a redirect to `/dashboard`) with a `Set-Cookie` header.
4. **The password is `Triforce#2026`**, accepted at about **77.4 s**. The guessing started at about 65.6 s, so about 12 seconds in total, roughly one try every 0.6 seconds.
5. **`User-Agent: python-requests/2.31.0`**: a Python script, not a browser. The steady rhythm of one request every 0.6 s confirms it.
6. **`/dashboard` and `/files`.** The dashboard shows `Welcome back, Zelda_Warden` and a link to *Shared files (FTP)*. The files page reveals **the FTP host (`watchtower.gielinor.local`), the account name (`vaultkeeper`)**, and says the password is in `vault-notes.txt`. The portal gave the attacker a map to the next target.
7. **FTP:** three login attempts. `vaultkeeper` / `vaultkeeper` **failed** (530). `vaultkeeper` / `Ph0enix-Ash#41` **failed**. `vaultkeeper` / `Ph0enix-Ash#42` **worked**. The first is a classic "username as password" guess. The last two differ by one, which suggests a **predictable counter-style password**: an attacker who knows or guesses one value tries its neighbours. (The capture doesn't say where `#41` came from.)
8. **`payroll-vault.csv`** (203 bytes, downloaded in the clear). Its contents are seven rows of `id, adventurer, rank, stipend`: Navi (4200), Zelda_Warden (9100), General_Graardor (8800), Princess_Irulan (12000), Bandit (3100), Kerbe (3700), DAME (10400). It is a serious problem because it is **employee pay data, taken in plain text**, and now the attacker holds working FTP and portal credentials too.
9. **The phone-home:** domain **`forge-updates.example`** (queries to `NN.<hex>.cdn-sync.forge-updates.example`), record type **TXT**, **every 30 seconds**, **10 queries** between about 122.3 s and 392.5 s. Every response was **NXDOMAIN**: the attacker's server only needs to *receive* the question.
10. **Decoded in order:** `464f5247457b62656163` = `FORGE{beac`; `6f6e5f65766572795f33` = `on_every_3`; `305f7365636f6e64737d` = `0_seconds}`. Together: **`FORGE{beacon_every_30_seconds}`**. The remaining seven queries carry only `00` (padding or keep-alive).
11. **Watchtower sent them** (`10.10.10.30`, asking DC01 at `10.10.10.10`). The attacker's machine did not. That means **the server itself is compromised**: the attacker left something running on it that talks outward on a timer. That is the signature of a **beacon** (see *What Is a Beacon?* in the Detection & Beaconing Challenge).

### Part B: a model incident report

```markdown
# Incident Report: Watchtower Intrusion
**Analyst:** (you)        **Capture:** 06-incident.pcap        **Date analysed:** (date)

## Summary
An unknown machine on the local network (10.10.10.66) scanned the Wizard Tower
intranet server, guessed the Warden's portal password, then guessed the FTP
account's password and downloaded the payroll file. About 30 seconds later the
server began sending a coded message out through DNS every 30 seconds, which
means attacker software is probably still running on it. Pay data for seven
people was exposed.

## Timeline (seconds from capture start)
| Time | Event | Evidence |
|---|---|---|
| 0.3 | Normal browsing from WKS01 (baseline) | `ip.addr == 10.10.10.20` |
| 40.53 | Port scan of 14 ports from 10.10.10.66 | `tcp.flags.syn == 1 && tcp.flags.ack == 0 && ip.src == 10.10.10.66` |
| 65.6 | Password guessing starts on the portal (user Zelda_Warden) | `http.request.method == "POST"` |
| 77.4 | 20th attempt succeeds (302 + Set-Cookie); attacker views /dashboard and /files | `http.response.code == 302` |
| 92.0 | FTP: 2 failed logins, then success as vaultkeeper | `ftp.response.code == 530 \|\| ftp.response.code == 230` |
| 92.3 | payroll-vault.csv downloaded in clear text | `ftp.request.command == "RETR"` |
| 122.3 | Watchtower begins a DNS TXT beacon every 30 s (10 queries to 392.5 s) | `dns.qry.type == 16` |

## Indicators of Compromise (IOCs)
- Attacker IP: 10.10.10.66
- Tool user-agent: python-requests/2.31.0
- Compromised accounts: portal user Zelda_Warden; FTP user vaultkeeper
- Suspicious domain: forge-updates.example (queries to *.cdn-sync.forge-updates.example, type TXT, every 30 s)

## Impact
Payroll data for seven staff exposed. Both account passwords must be treated as
known to the attacker, and the Watchtower server can no longer be trusted
because something on it is contacting an outside domain.

## Recommendations (in priority order)
1. Isolate the Watchtower server and investigate it (find and remove the beacon source).
2. Reset the Zelda_Warden and vaultkeeper passwords; stop reusing passwords between systems.
3. Turn off plain HTTP and FTP; use HTTPS and SFTP so credentials and files are encrypted.
4. Add login rate-limiting and lockout on the portal, and alert on scans and repeated failed logins.
5. Block or monitor the suspicious domain at the DNS server, and alert on repeated TXT queries.
```

### Part C: stretch goals

- **Stolen file:** *Follow → TCP Stream* on the second FTP data connection (the one to port 40196), save as CSV, open in a spreadsheet.
- **Colouring rules:** `http.response.code == 401` in red, `http.response.code == 302` in green.
- **tshark one-liner:** your command prints ten lines, each a time (122.3 s, 152.3 s, 182.3 s... every 30 s) and the query name. Decoding the hex in the first three labels gives the flag.

---

## Where to go next

The beacon at the end of Module 8 is where **detection** begins. The **[Detection & Beaconing Challenge](../../02%20Networking/Detection%20and%20Beaconing%20Challenge/README.md)** (Network Engineer path) reuses `05-scan.pcap` and `06-incident.pcap`, asks you to write rules that catch what you just found by hand, and gives you a quiet night of traffic to hunt for a hidden beacon.

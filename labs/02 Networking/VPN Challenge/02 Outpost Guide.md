# Outpost Guide

Eight modules. **Snapshot FW01 and FW02 before each module** (name them `NN-before-<thing>`), because a wrong firewall rule can lock you out.

Menu names below are for OPNsense 26.x. If one has moved, use the **search box at the top of the web GUI**; it finds almost any setting by name.

Web GUI addresses: FW01 `https://10.20.30.1` (from ADM01, as in the Gatehouse), FW02 `https://10.40.10.1` (from OUTPOST01; use `curl -k`, or a browser on a machine that can reach it; if you have no desktop, set up an SSH tunnel: `ssh -L 8443:10.40.10.1:443 user@10.40.10.10` and browse to `https://127.0.0.1:8443`).

---

## Module 1 — Plan before you click

**Goal:** write the design down, so you know what "working" means.

Copy the table into your notes and fill it in.

| Question | Your answer |
|---|---|
| Which subnets must be able to talk across the site-to-site tunnel? | |
| Which traffic should the tunnel carry? Which must it never carry? | |
| What can an outpost user reach at HQ? (Suggested policy: WEB01 on ports 80 and 443 only. **Nothing in CITADEL.**) | |
| What may HQ reach at the outpost? (Suggested: ping and SSH from ADM01 to OUTPOST01 only.) | |
| What may the remote traveller reach? (Suggested: SSH to ADM01 only.) | |
| Where does the encryption start and end? | |

Draw the picture: two sites, a road between, each firewall's inside and outside address, and the tunnel addresses. **If you cannot draw it, you cannot debug it.**

Then answer: **why a /30 for the tunnel between the two firewalls, and why do its addresses not belong to either site's LAN?**

---

## Module 2 — WireGuard site-to-site

**Goal:** a working encrypted tunnel between FW01 and FW02.

WireGuard is a small, modern VPN. Each side has a **key pair**: a private key it keeps and a public key it gives to the other side. A peer is trusted only if you list its public key.

### On FW02

1. **VPN → WireGuard → Instances → Add.**
   - Name `to-hq`, **Listen port** `51820`, **Tunnel address** `10.99.1.2/30`.
   - Click the gear icon beside the keys to **generate a key pair**. Copy the **public key** into your notes (never the private one).
   - Leave **Disable routes** unticked.
2. **Peers → Add.**
   - Name `hq`, **Public key** = FW01's public key (you will have it in a moment; come back), **Allowed IPs** = `10.99.1.1/32, 10.20.20.10/32, 10.20.30.10/32` (the tunnel peer, WEB01, and ADM01, the only HQ hosts that may send to or be reached from the outpost; add `10.20.10.0/24` only if you decide WKS01 may use the tunnel in Module 4), **Endpoint address** `10.10.10.5`, **port** `51820`, **Keepalive** `25`. Link the peer to the `to-hq` instance.

   > **Allowed IPs is both a firewall and a routing table.** It means "I will accept packets from this peer only if their source is in this list, and I send packets to this list through this peer." Listing only what is needed is the first layer of your policy.

### On FW01

3. **VPN → WireGuard → Instances → Add:** name `to-outpost`, port `51820`, tunnel address `10.99.1.1/30`, generate a key pair.
4. **Peers → Add:** name `outpost`, **Public key** = FW02's, **Allowed IPs** = `10.99.1.2/32, 10.40.10.0/24`, no endpoint needed (FW02 dials in; to make both sides initiate, add endpoint `10.10.10.70:51820`), keepalive `25`. Link it to `to-outpost`.
5. Go back to FW02 and paste in FW01's public key.

### Enable both sides

6. **VPN → WireGuard → Settings → tick Enable WireGuard** on both firewalls, and **Apply**.
7. **Open the door on the WAN.** On FW01: **Firewall → Rules → WAN → Add**: Action *Pass*, Protocol *UDP*, **Source** `10.10.10.70`, **Destination** *WAN address*, port `51820`. Do the same on FW02 for source `10.10.10.5`. (Restricting the *source* means only your peer can even talk to the VPN port.)
8. **Assign the tunnel as an interface** so you can write rules on it. On both: **Interfaces → Assignments**, add the `wg` device (`to-outpost` / `to-hq`), save, then edit it: tick **Enable**, name it `OUTPOSTVPN` (FW01) or `HQVPN` (FW02), leave IPv4 as *None*. Apply.

### Check it

- **VPN → WireGuard → Diagnostics** (or the **Status** tab): the peer should show a **latest handshake** within the last two minutes and bytes sent and received.
- From **FW02's** shell (console menu option 8) or **Interfaces → Diagnostics → Ping**: `ping 10.99.1.1`. You should get replies.

**No handshake?** In order: both instances enabled and Apply clicked; each side holds the *other's* public key (not its own); the endpoint address and port are right; the WAN rule from Step 7 exists on the *receiving* side; "Block private networks" is off on both WANs. A one-sided keepalive also helps the first packet get through.

---

## Module 3 — Prove it is encrypted

**Goal:** see the difference between what the tunnel carries and what the road sees.

1. On FW01 open **Interfaces → Diagnostics → Packet Capture**. Capture on the **WAN** interface, host `10.10.10.70`, count `100`. Click **Start**.
2. On OUTPOST01, once routing works (it will after Module 4), run `ping -c 10 10.20.20.10`. For now, ping the tunnel address: `ping -c 10 10.99.1.1` from FW02's shell.
3. **Stop** the capture and **download** it. Open it in Wireshark (see the [Packet Watch lab](../../01%20Systems%20Administration/Wireshark%20Labs/README.md) if Wireshark is new).

On the WAN you should see **UDP packets on port 51820** and no ICMP. You cannot read the ping. Note the packet sizes. (In WireGuard a handshake request is 148 bytes, the reply 92 bytes, and an empty keepalive 32 bytes. Everything else is encrypted data.)

4. Now capture on the **tunnel interface** (`OUTPOSTVPN`) instead and repeat the ping. You see **plain ICMP**.

**Questions:** Why can you read the ping on one interface and not the other? Who can see the *outer* packet, and what can they learn from it even though it is encrypted? (Hint: addresses, timing, sizes.)

---

## Module 4 — Rules inside the tunnel

**Goal:** make the road a guarded road.

A tunnel is a new door into your network. Without rules, the outpost can walk to the Citadel.

Start with **default deny**. On FW01, **Firewall → Rules → OUTPOSTVPN** has no rules, which means nothing is allowed in from the tunnel. Now **add only what your Module 1 table says**:

| FW01 rule on `OUTPOSTVPN` | Action | Source | Destination | Port |
|---|---|---|---|---|
| Outpost users to the web tier | Pass | `10.40.10.0/24` | `10.20.20.10` | `80, 443` |
| (everything else) | implicit block | | | |

And in the other direction, on FW02's `HQVPN`: allow `10.20.30.10` (ADM01) to `10.40.10.10`, ping and SSH only.

You may also need to allow the traffic on the **destination zone's side**: for example FW01's MARKET interface rules must allow replies and the Gatehouse's own egress rules must not drop it. Use **Firewall → Log Files → Live View** on both firewalls while you test.

### Test matrix

| From | To | Expected |
|---|---|---|
| OUTPOST01 | `curl -s http://10.20.20.10` | Works |
| OUTPOST01 | `ping 10.20.30.10` (ADM01) | **Blocked** |
| OUTPOST01 | `ssh 10.20.30.10` | **Blocked** |
| ADM01 | `ping 10.40.10.10` | Works |
| ADM01 | `ssh <user>@10.40.10.10` | Works |
| WKS01 | `ping 10.40.10.10` | Decide: is this in your policy? Document it |

For every **blocked** row, find the matching line in the firewall's live log. Then answer: **which firewall made the decision, and on which interface?**

---

## Module 5 — IPsec: the same road, the other way

**Goal:** build the equivalent IPsec tunnel and compare it honestly with WireGuard.

1. **Turn off** the WireGuard instances on both sides (untick *Enabled*) and Apply. Confirm OUTPOST01 can no longer reach WEB01.
2. On **FW01**: **VPN → IPsec → Connections → Add**:
   - Version **IKEv2**, **Remote addresses** `10.10.10.70`, **Local addresses** `10.10.10.5`.
   - **Proposals**: pick a modern set (AES-256-GCM or AES-256, SHA-256 or better, DH group 14 or higher, or ECP). Both sides must match.
   - **Local authentication**: *Pre-shared key*, local ID `10.10.10.5`. **Remote authentication**: *Pre-shared key*, remote ID `10.10.10.70`.
   - **Pre-Shared Keys** tab: add a long random key (at least 20 characters, lab-only). The same on both sides, with the IDs reversed on FW02.
   - **Children** (Phase 2): **Local traffic selector** `10.20.20.10/32` (or your HQ subnets), **Remote traffic selector** `10.40.10.0/24`, ESP, same strong proposal.
3. Mirror it on **FW02** (local and remote swapped).
4. **WAN rules** on both: allow **UDP 500 and 4500** from the peer, and the **ESP** protocol. Then **Firewall → Rules → IPsec** for rules that police what comes *out of* the tunnel (same logic as Module 4).
5. **VPN → IPsec → Status Overview**: look for **ESTABLISHED** and an installed SA. Generate traffic and confirm it passes.
6. Capture on the WAN as in Module 3. What protocols do you see this time?

### Fill in the comparison

| | WireGuard | IPsec |
|---|---|---|
| Keys / authentication | | |
| Ports and protocols on the WAN | | |
| How traffic is selected for the tunnel | | |
| Rule of thumb for setup complexity | | |
| What happens when a peer's address changes | | |
| Which would you choose for this link, and why? | | |

---

## Module 6 — Remote access for one user

**Goal:** give one traveller access to one thing.

WATCHTOWER plays the traveller. You will use WireGuard (simplest for a single user).

1. On **FW01**, add a second WireGuard instance `remote`: port `51821`, tunnel address `10.99.2.1/24`, generate keys. Add a peer `traveller` with **Allowed IPs** `10.99.2.2/32`.
2. On **WATCHTOWER**: `sudo apt install -y wireguard`, then `wg genkey | tee private.key | wg pubkey > public.key`. Put WATCHTOWER's **public** key into the `traveller` peer on FW01.
3. On WATCHTOWER create `/etc/wireguard/lab.conf` (mode 600):

   ```
   [Interface]
   PrivateKey = <contents of private.key>
   Address = 10.99.2.2/32

   [Peer]
   PublicKey = <FW01 'remote' public key>
   Endpoint = 10.10.10.5:51821
   AllowedIPs = 10.20.30.10/32, 10.99.2.1/32
   PersistentKeepalive = 25
   ```

   `AllowedIPs` here is a **split tunnel**: only those addresses go through the VPN; everything else uses the normal route.
4. On FW01: WAN rule *Pass UDP from 10.10.10.30 to WAN address port 51821*; assign the new `wg` device as an interface `REMOTE`; and on `REMOTE` allow **only** `10.99.2.2` to `10.20.30.10` port `22`.
5. On WATCHTOWER: `sudo wg-quick up lab`, then `sudo wg show` and `ssh <user>@10.20.30.10`.

Test that the traveller **cannot** reach WEB01 or ping ADM01. **Question:** what is the difference between a split tunnel and a full tunnel, and which is safer for the company? For the traveller?

---

## Module 7 — Break it on purpose

**Goal:** learn the failure shapes, so you can find them fast.

Work with a partner if you can: one person injects a fault from the table while the other has their eyes shut, then the second person diagnoses. Alone, inject one fault, wait ten minutes, and diagnose it from your notes. Restore the snapshot between faults.

Use the **WireGuard** site-to-site tunnel (re-enable it, and disable IPsec).

| # | Fault to inject | What you will see | How to find it |
|---|---|---|---|
| 1 | On FW02, delete `10.20.20.10/32` from the peer's **Allowed IPs** | Handshake is fine, ping to WEB01 fails | `wg show`: peer is up. Check the route table (**System → Routes → Status**) for the missing route |
| 2 | Change one character of FW01's public key on FW02 | **No handshake at all** | Compare keys. Counter shows 0 bytes received |
| 3 | Set the **WAN** rule's source to the wrong address | No handshake, and the **firewall log shows the blocked UDP 51820** | Live log on the receiving firewall |
| 4 | Set the tunnel **MTU** to `1200` on one side | Small pings work; **large transfers hang** | `ping -M do -s 1392 10.99.1.1` works at the normal MTU and fails when it is too small. A web page that starts and never finishes is the classic sign |
| 5 | Put a **Block rule above** your Pass rule on `OUTPOSTVPN` | The tunnel is up but traffic is dropped | Live log shows the block and which rule number; check rule order |
| 6 | Give FW02's LAN a subnet that overlaps HQ (e.g. change it to `10.20.20.0/24`) | Traffic goes to the wrong place or nowhere | `ip route get 10.20.20.10`, then redesign: **overlapping subnets are the #1 real-world VPN headache** |

For each fault, write the three lines in your report: **symptom, how I found it, the fix.**

---

## Module 8 — Report and reflect

1. Fill in **03 VPN Report Template.md**.
2. Answer in your own words: **what does a VPN not protect against?** (Think: a compromised client, a stolen key, the endpoints themselves, traffic metadata, availability.)
3. Answer: **how would you rotate a key with no downtime?** Write the steps in order.
4. Clean up: restore FW01 to `pre-outpost` or keep the VPN. Either way, keep the report. It is a portfolio piece.

---

## What you should be able to say now

- "A VPN is an encrypted road. Whether it is a safe road depends on the rules at both ends."
- "I proved the traffic is encrypted by capturing outside and inside the tunnel."
- "WireGuard is simpler. IPsec is more widely supported. I chose X for this link because…"
- "When a tunnel is up but nothing works, I check routes, then rules, then MTU, in that order."

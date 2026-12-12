# Outpost Answer Key

Try first. Your values will differ; check your reasoning.

## Module 1
- **/30:** a point-to-point link needs only two addresses. Using addresses from neither site's LAN keeps the tunnel from overlapping any real network and makes routing unambiguous.
- Model policy: tunnel carries outpost to WEB01 on 80 and 443, and ADM01 to OUTPOST01 on ping and SSH. **Nothing** from the outpost into CITADEL. Traveller: SSH to ADM01 only. Encryption runs from FW01 to FW02 (and traveller to FW01); inside each LAN the traffic is plain.

## Module 2
- A healthy WireGuard peer shows a **latest handshake** under about two minutes old, with non-zero bytes in both directions. A peer that has never handshaken shows no handshake line.

## Module 3
- WAN capture: UDP 51820, payload unreadable. Sizes: handshake initiation **148 bytes**, response **92 bytes**, keepalive **32 bytes** of UDP payload; ordinary data packets are larger and vary.
- Tunnel-interface capture shows plain ICMP because the capture sits **before encryption** (outbound) or **after decryption** (inbound).
- A watcher on the road learns: the two firewall addresses, the port, packet sizes and timing, and when traffic bursts. Not the contents.

## Module 4
Expected: curl to WEB01 works; ping and SSH to ADM01 from OUTPOST01 are **blocked**, and the block shows in FW01's live log on the `OUTPOSTVPN` interface as the default-deny rule. The decision is made by **FW01**, on **the tunnel interface**, because that is where the packet arrives.

## Module 5 comparison (model answer)
| | WireGuard | IPsec |
|---|---|---|
| Keys / auth | Static public/private key pair per peer | Pre-shared key or certificates |
| WAN | One UDP port | UDP 500 (IKE), UDP 4500 if NAT is detected, and ESP (protocol 50) |
| Traffic selection | **Allowed IPs** (routing) | **Traffic selectors** (policy), or routed mode |
| Setup | Fewer settings | More settings, more options |
| Peer address changes | Roaming is built in | Reconnects; ID matching matters |
| Choice | Either is defensible; say why (interoperability, auditability, simplicity) | |

WAN capture for IPsec shows **IKE on UDP 500** and **ESP packets** (or UDP 4500 if NAT traversal is in use). Reading the contents is impossible.

## Module 6
Split tunnel: only listed destinations use the VPN. Full tunnel: **all** the traveller's traffic goes through HQ. Full tunnel gives the company visibility and control of the traveller's traffic and protects them on hostile Wi-Fi, but costs bandwidth, adds latency and sends private browsing through the company. Split tunnel is lighter but leaves the laptop exposed on the other path while it also holds a route into the network.

## Module 7 (model diagnoses)
1. Missing Allowed IPs entry → **no route** to that host through the peer; fix the list.
2. Wrong public key → no handshake; bytes received stay 0.
3. Wrong WAN rule source → the firewall log shows the blocked UDP packet; fix the source.
4. MTU too low → large packets are dropped or fragmented; the path-MTU test with the don't-fragment flag shows the limit. The WireGuard default is **1420**, so the largest ICMP payload that fits is **1392** (1420 minus 28 bytes of IP and ICMP headers).
5. Rule order → rules are matched top to bottom, first match wins.
6. Overlapping subnets → the route table prefers the local, more specific network; renumber one site. Real fix: pick non-overlapping ranges before you build.

## Module 8
- **A VPN does not protect against:** a compromised client or server at either end, a stolen or leaked key, malware already inside, a weak password on a service you exposed through it, traffic analysis (metadata), or denial of service.
- **Key rotation without downtime (WireGuard):** generate a new key pair on one side; add the new public key as a **second** peer on the other side with the same Allowed IPs; switch the first side to the new private key; confirm a handshake; remove the old peer entry. Repeat for the other side.

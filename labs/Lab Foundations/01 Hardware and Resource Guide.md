# Hardware and Resource Guide

Before you build anything, find out what your computer can run. This page tells you what each lab needs, what to buy or borrow if you're short, and which labs need **no virtual machines at all**.

**The short version:** 16 GB of RAM, an SSD and a recent 4-core processor run almost every lab, one lab's VMs at a time. With less than that, start with the labs that need no VMs, or run one small VM at a time.

---

## 1. Can my computer do this?

| Part | Minimum (one small lab) | Recommended (most labs, one at a time) | Comfortable (several VMs, the SIEM, no juggling) |
|---|---|---|---|
| **Processor** | 64-bit x86 (Intel or AMD) with virtualization, 4 cores | 6–8 cores | 8+ cores |
| **RAM** | 8 GB | **16 GB** | 32 GB |
| **Disk** | 100 GB free, any drive | **150–250 GB free, on an SSD** | 500 GB SSD |
| **Network** | Any broadband (ISO downloads are large) | Same | Same |

Notes on each part:

- **Virtualization must be on.** It is called Intel VT-x or AMD-V in your firmware settings (BIOS/UEFI). If VirtualBox says "VT-x is disabled", turn it on there.
- **RAM is the limit most people hit.** Each running VM holds its memory, and you need about **4 GB left for your own computer**. The table in section 3 tells you what each lab adds up to.
- **Use an SSD if you can.** Windows VMs on a spinning hard drive feel painfully slow, and the installs take far longer. A fast external SSD works.
- **Disk sizes.** The VM disks add up to about **330 GB if you provision every VM at its full size**. VirtualBox uses *dynamic* disks, which only take what the VM has actually written, and *linked clones* share a parent disk, so the real cost is far lower: plan on about **150 GB free**, or about 200 GB if you build the whole fleet.
- **Downloads.** The Windows 11 and Windows Server evaluation ISOs are several gigabytes each. Download them on a good connection.
- **Hyper-V, WSL2 and "Memory integrity" on Windows.** VirtualBox still works alongside them but runs slower. If you can, turn them off while you use the labs.

## 2. Which computers will not work

| Computer | Why | What to do instead |
|---|---|---|
| **Apple Silicon Macs** (M1 and later) and **Windows on ARM** laptops | VirtualBox on ARM runs **ARM guests only**, and the lab images (Windows 11, Windows Server, Ubuntu Server, OPNsense) are **x86-64**. The fleet as written will not run. Check the current VirtualBox release notes in case this has changed | Use the **no-VM labs** in section 4, borrow or buy an x86 PC, or use a cloud-hosted machine |
| **Chromebooks and tablets** | They can't run VirtualBox | Same as above |
| **Computers with less than 8 GB RAM** | One Windows VM alone needs 4 GB, and your computer needs the rest | The no-VM labs, or one 2 GB Linux VM at a time |
| **A work or school computer** | You often can't turn on virtualization or install VirtualBox, and the lab VMs are deliberately weak | Don't. Use a personal computer |

## 3. What each lab needs

RAM is for the VMs **running at the same time**. Add 4 GB for your own computer to get the host you need.

| Lab | VMs running | VM RAM | Host RAM needed | Disk used (approx.) |
|---|---|---|---|---|
| **Packet Watch, pcap-only route** | None | none | any computer that runs Wireshark | under 1 GB |
| **Firewall Rule-Base Audit** | None | none | any computer | under 1 GB |
| **Linux Administration** | Linux lab VM | 2 GB | 8 GB | 20 GB |
| **Hardening Challenge** | One or two of: Linux lab VM, WATCHTOWER, WKS01 | 2 to 4 GB each | 8 to 12 GB | reuse the VMs you have |
| **Windows Administration** | DC01 + WKS01 | 6–8 GB | 12 GB | 120 GB |
| **Packet Watch, full lab** | WKS01 + WATCHTOWER (+ DC01) | 6–8 GB | 12 GB | 80–140 GB |
| **Detection & Beaconing Challenge** | One Ubuntu machine (WATCHTOWER) | 2 GB | 8 GB | 20 GB |
| **Tiered Admin** | DC01 + SRV01 + WKS01 | about 8 GB | 12–16 GB | about 170 GB |
| **Fortifying AD** | DC01 + SRV01 + WKS01 + WATCHTOWER | about 10 GB | 16 GB | about 190 GB (reuses Tiered Admin's VMs, plus WATCHTOWER) |
| **The Gatehouse** | FW01 + WEB01 + ADM01 + WKS01 + WATCHTOWER | about 10 GB | 16 GB | about 110 GB |
| **OPNsense Benchmark Challenge** | The Gatehouse's five VMs | about 10 GB | 16 GB | about 110 GB (reuse the Gatehouse) |
| **Vulnerability Management** | VULN01 + two or three targets | 8–10 GB | 16 GB (scan in rounds) | 100+ GB |
| **Build the SIEM** | SIEM01 + WKS01 + WATCHTOWER (+ others) | 14–24 GB | 24–32 GB | 140+ GB |

The VM sizes behind these figures are in the **[Lab Fleet Catalog](06%20Lab%20Fleet%20Catalog.md)**. The RAM table in **[VirtualBox and GielinorNAT](02%20VirtualBox%20and%20GielinorNAT.md)** is the authority for what to run together.

## 4. Labs that need no VMs

If your computer is old, or you just want to start, these labs work with only a text editor and Wireshark:

- **Packet Watch, pcap-only route.** All eight modules, using pre-built capture files. See the Lab Guide's **"Choose your route"**.
- **Firewall Rule-Base Audit Challenge.** A text editor and the files in the folder. Optionally check your clean-up with `nft -c` on any Linux machine.

And one small VM is enough for:

- **Detection & Beaconing Challenge.** One Ubuntu machine (a 2 GB VM, a spare PC or a cloud server) with Suricata and tshark installed.

## 5. Making a smaller computer cope

- **Run one lab's VMs at a time.** Use snapshots to switch (see the Lab Foundations README).
- **Use linked clones** for a second copy of a VM, such as WKS01 for the Gatehouse. They share the parent's disk.
- **Lower what a VM gets.** DC01 runs at **2 GB**; Windows 11 needs about **4 GB** and is the practical floor.
- **Start only the VMs the lab needs** (the lab's **Requires** block says which). Shut down the rest.
- **Close your browser's heavy tabs** while the VMs run. Browsers use more RAM than you'd expect.
- **Scan in rounds** in the Vulnerability Management challenge: two or three targets at a time, not the whole fleet.
- **Put the VM folder on your fastest drive.** VirtualBox → *File → Preferences → General → Default Machine Folder*.

## 6. If you are buying or borrowing a machine

A used business desktop or laptop with an Intel Core i5/i7 or AMD Ryzen 5/7 from the last several years, **16 GB RAM (upgradeable to 32 GB)** and an **SSD** is the sweet spot. Avoid anything with soldered, non-upgradable 8 GB. A mini PC or a spare desktop works well as a dedicated lab host: you can leave it on, and your everyday computer stays free.

## 7. Check yourself

Before you start a lab, ask:

1. Does my computer have **virtualization on**, and is it **x86-64**?
2. Add up the VM RAM for this lab, plus 4 GB. Do I have that?
3. Do I have the free disk space, and is it on an **SSD**?
4. Is there a **no-VM version** of this lab I could start with instead?

If you answer "no" to the first three, start with the labs in section 4. You lose nothing: the skills are the same.

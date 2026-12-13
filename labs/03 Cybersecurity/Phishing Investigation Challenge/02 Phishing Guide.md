# Phishing Guide

## Setup (10 minutes)

1. Get the lab files onto your computer (see [Getting the Lab Files](../../00%20Lab%20Foundations/03%20Getting%20the%20Lab%20Files.md)). Work inside this folder.
2. Confirm the samples are unaltered.
   - Linux or Mac: `sha256sum -c SHA256SUMS`
   - Windows PowerShell: `Get-FileHash samples\01-account-suspension.eml` and compare with the matching line in `SHA256SUMS`.
3. Make a copy of **03 Phishing Report Template.md** and call it `my-report.md`. You will fill it in as you go.
4. Read **01 Phishing Primer.md** if you have not.

**Handling rule for the whole lab:** open every `.eml` in a **text editor**, not in an email program.

---

## The method: seven questions, in order

Use the same steps on every message. A fixed method keeps you honest and fast.

| # | Question | Where to look |
|---|---|---|
| 1 | **Who claims to have sent it, and is that consistent?** | `From`, `Return-Path`, `Reply-To`. Do the domains match? Is the display name trying to impress? |
| 2 | **What did the authentication checks say?** | `Authentication-Results`: SPF, DKIM, DMARC. Is the domain the one you expect? |
| 3 | **How did it travel?** | `Received` lines, bottom to top. Anything odd? |
| 4 | **What does it want from me, and how does it pressure me?** | The body. Urgency, authority, fear, secrecy, unusual channel |
| 5 | **Where do the links really go?** | The `href`, not the visible text. Read each domain right to left |
| 6 | **What is attached or embedded?** | Name, type, size, hash. Decode any QR code |
| 7 | **Verdict** | `Phish`, `Legitimate`, or `Suspicious (need more information)`. Add confidence (low, medium, high) and the evidence |

For each message also record **indicators** (defanged): domains, IP addresses, URLs, file hashes, phone numbers. In a real team these go into a blocklist or a search.

---

## Part A — Investigate the eight samples

Work through `01` to `08` in order. For each, fill in one section of your report: the seven answers, the indicators and the verdict. Keep notes short; evidence beats prose.

### Handling attachments and QR codes safely

- **Attachments** (sample 02, 05): do not double-click them. Save them without opening, and take the hash:

  ```bash
  python3 Tools/extract_attachments.py samples/02-overdue-invoice.eml
  ```

  It saves the files to `./attachments/` and prints name, size and SHA-256. (No Python? The raw base64 sits in the `.eml`; the Answer Key lists the hashes so you can check yours.)
- **QR codes** (sample 05): extract the image the same way, then decode it on a lab machine instead of scanning it with your phone. Options: install `zbar-tools` and run `zbarimg attachments/scan-me.png`, or use an offline QR decoder. The decoded address goes in your report, **defanged**.

### Hints, if you get stuck (read one at a time)

- Look closely at the domains in `From`. Read letters, not words.
- Not every authentication "pass" is good news.
- Ask "would I have expected this message from this sender, today?"
- Two of the eight are real mail. Do not assume everything is an attack.

---

## Part B — Compare

When you finish all eight, answer in your report:

1. Which messages **failed authentication** but were still phishing? Which **passed** and were still phishing? What does that tell you about relying on SPF, DKIM and DMARC alone?
2. Which messages had **no link and no attachment**? How did they still try to cause harm?
3. Which messages were **legitimate but looked noisy or alarming**? What made you decide they were fine?
4. Rank the eight from **most to least dangerous to a typical employee**, with one line of reasoning.

## Part C — Tell the people

Pick **one** phishing sample and write a **short message (under 100 words)** to the employees who received it. It must say what it is, what *not* to do, and what to do instead (for example, report it to the helpdesk). Plain words, no jargon. A warning nobody understands protects nobody.

## Part D — Stretch (optional)

For sample 01 and sample 04, write one idea for a **mail-filter rule** that would have caught it, and one reason the rule might **wrongly block good mail**. Every filter trades missed attacks against false alarms.

---

## What you should be able to say now

- "I read the headers before the body, because the body is what the attacker designed."
- "A pass proves the sender owns the domain, not that the sender is honest."
- "I can tell a loud newsletter from a lure, and I say how confident I am."
- "Here are my indicators, defanged, ready to hand to a blocklist."

When you finish, compare your report with the **04 Phishing Answer Key.md**. Differences are not automatically mistakes; check whether your evidence supports your verdict.

# Phishing Answer Key

Try first. Your wording will differ; what matters is that your **verdict is supported by evidence**. A maintainer script (`Tools/check_samples.py`) confirms every fact below against the sample files.

## Summary

Six phishing messages (01 to 06), two legitimate (07 and 08). Most dangerous to a typical employee: **04** (clean authentication, a believable thread, and a request that costs real money) and **03** (authority plus secrecy).

## Per-message

### 01 — account suspension: **Phish** (high confidence)
- `From` domain `gielinorbank-secure.example` is not the bank's `gielinorbank.example`. `Reply-To` goes to a third domain, `securemail-help.example`.
- SPF **fail**, DKIM **none**, DMARC **fail**. First hop is a bulk host (`mailer77.cheap-host.example`, `203.0.113.45`) that has nothing to do with the bank.
- The visible link text says `login.gielinorbank.example`, but the `href` goes to `gielinorbank-verify.example`. Urgency (24 hours) and fear (suspension).
- IOCs: `gielinorbank-secure[.]example`, `gielinorbank-verify[.]example`, `securemail-help[.]example`, `203[.]0[.]113[.]45`.

### 02 — overdue invoice: **Phish** (medium-high)
- Authentication **passes** (SPF, DKIM, DMARC), so the sender owns `brightleaf-logistics.example`, but you have no relationship with it ("never contacted you before").
- Unexpected invoice with a **macro-enabled** attachment `Invoice_2291.docm` and an instruction to "Enable Content" (the standard macro-malware trigger).
- SHA-256: `719ce5486c89a4272da2588d3b3a4e9ece284dda715e57851b05bff8248420da`. (In this lab the file is plain text and inert.)
- Lesson: a pass proves the domain, not the intent.

### 03 — "CEO" favor: **Phish** (high) — business email compromise
- Display name "Marcus Vale (CEO)" on a **free-mail address** (`freemail-mail.example`). A real executive writes from the company domain.
- Authentication passes, but only for the free-mail domain, which proves nothing about who Marcus is.
- Gift cards, "can't take calls", "keep this between us", "reply as soon as you see this": authority, urgency, secrecy and an unusual payment method. No link and no attachment.
- Action: do not reply. Confirm by phoning the executive on a known number. Report.

### 04 — vendor bank change: **Phish** (high) — the dangerous one
- Sender domain **`rea1m-supplies.example`** (digit one) versus the genuine **`realm-supplies.example`** quoted in the thread below.
- SPF, DKIM and DMARC **all pass** — for the attacker's own look-alike domain. Everything "looks clean".
- The request, new bank details for future payments, is the oldest invoice-fraud pattern. The quoted "reply" is invented to look like an ongoing conversation.
- Action: verify by calling the vendor on a number you already have, never one from the email. Report.

### 05 — MFA QR code: **Phish** (high)
- SPF **softfail**, DKIM **none**, DMARC **fail** for `wrkstation-it.example`, a domain the company does not use for mail.
- The attachment `scan-me.png` is a QR code that decodes to `hxxps://mfa-reenroll-wrkstation[.]example/qr?u=alex.rivers&t=91ac`. A QR code hides the link from filters and from you ("quishing"), and moves you to your phone, outside the company's protections.
- SHA-256 of the image: `315aa35f1645627f284acc8a3ccc7946395402414936dad6704e598fb99fe364`.
- Deadline and lockout threat.

### 06 — surprise charge: **Phish** (medium-high) — callback phishing
- No link and no attachment, and authentication **passes**, so most filters let it through.
- The hook is a large charge ($499) you did not make, and a phone number (`1-555-0142`) to call. The call is where they ask for card details or persuade you to install "remote support" software.
- Nothing in the message proves it is a scam by itself; the pattern is the clue (a purchase you do not remember, and a number only in the body).
- Action: never call numbers in unsolicited email. Check your own account directly.

### 07 — new sign-in alert: **Legitimate** (high)
- Authentication all **pass**, with domain alignment: `accounts.wrkstation.example` in From and Return-Path, and a DKIM signature from the parent domain `wrkstation.example`.
- The only link is to the same organisation's domain, `accounts.wrkstation.example`. It asks for nothing urgent and no secrets ("if this was you, no action").
- Still good practice: go to the site by typing the address yourself instead of clicking.

### 08 — winter sale: **Legitimate** (high) — loud, not dangerous
- Subject line shouts, but SPF, DKIM and DMARC **pass**. The Return-Path belongs to a mailing service (`mailservice-esp.example`), yet DKIM is signed by the company's own `news.gielinorgear.example`, so DMARC aligns.
- Has a `List-Unsubscribe` header and a plain link to the company's own domain.
- Marketing is annoying; it is not an attack. Mark it as spam if unwanted.

## Part B model answers

1. **Failed authentication and still phishing:** 01 and 05. **Passed and still phishing:** 02, 03, 04 and 06. Authentication tells you the sender owns the domain; it says nothing about honesty. Use it as one clue.
2. **No link and no attachment:** 03 and 06. They attack with words alone: money by gift card, or a phone call that steals card details.
3. **Legitimate but alarming:** 07 and 08. Evidence: aligned authentication, links only to the sender's own domain, nothing demanded urgently, a normal unsubscribe.
4. **Ranking (one reasonable answer):** 04, 03, 06, 05, 01, 02, 08, 07. Reasoning varies; check that it rests on likely loss and how convincing the message is.

## Part C: a good employee message

> *"A message pretending to be from our CEO asked staff to buy gift cards. It is a scam. Do not reply or buy anything. If you replied, tell the helpdesk right away. Our real executives never ask for gift cards by email. To report a suspicious message, forward it to security@wrkstation.example."*

It names the scam, says what not to do, and says what to do. About 55 words.

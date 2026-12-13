# Phishing Primer

Twenty minutes. Everything you need to read the headers in the samples.

## 1. Two senders, not one

Every email has two "from" addresses, like a letter with a name on the letterhead and a different return address on the envelope.

| Header | Meaning | Who sees it | Easy to fake? |
|---|---|---|---|
| **From:** | The name and address shown in your inbox | You | Yes. It is just text |
| **Return-Path:** (also called envelope sender or MailFrom) | Where bounce messages go. The sending server states it during delivery | Mail servers | Less so; it is what SPF checks |
| **Reply-To:** | Where your reply goes if you click Reply | You, when you reply | Yes. A mismatch with From is a classic warning sign |

A **display name** ("Marcus Vale (CEO)") is also just text. Attackers put a trusted name there and a throwaway address after it.

## 2. The trip an email takes: `Received:` headers

Every mail server that handles a message adds a `Received:` line **at the top**. So you read them **from the bottom up**: the lowest line is the first server that touched it, the top line is your own server.

```
Received: from mailer77.cheap-host.example (... [203.0.113.45]) by mx.wrkstation.example ...   <- your server, last
Received: from unknown (HELO localhost) (10.9.8.7) by mailer77.cheap-host.example ...         <- first hop
```

Things to look for: a first hop from a place that makes no sense for the claimed sender; `unknown` or `localhost` identities; big time gaps. Remember an attacker controls the lines **below** your own server's, so only the top line (added by *your* server) is fully trustworthy.

## 3. SPF, DKIM, DMARC

These three checks answer "was this message really sent by the domain it claims?" Your own mail server runs them and records the result in an **`Authentication-Results:`** header.

| Check | What it asks | Looks at |
|---|---|---|
| **SPF** | Was the sending server's IP address on the domain's list of allowed senders? | The **Return-Path** domain |
| **DKIM** | Does the message carry a valid digital signature from that domain, proving it was not altered? | The signing domain (`d=`) |
| **DMARC** | Do SPF *or* DKIM pass **and match the From domain** (this matching is called *alignment*)? And what should be done if not? | The **From** domain |

Results you will see: `pass`, `fail`, `softfail` (probably not allowed, but not strict), `none` (nothing to check), `neutral`.

### The two lessons that matter most

1. **A "pass" does not mean "safe".** It means the message really came from *that domain*. Attackers register their own domains and set up SPF and DKIM perfectly. Sample 04 passes everything and is still fraud.
2. **A "fail" is a strong clue, not a verdict.** Misconfigured legitimate senders fail too. Treat it as evidence to weigh with everything else.

Also: sometimes a legitimate message has a Return-Path from a *different* domain, because a marketing service sends it on the company's behalf. That is fine **if DKIM is signed by the company's own domain**, so DMARC still passes. Look at alignment, not just the word "pass".

> **In this lab** the `Authentication-Results` line is part of each sample file. In real life only trust the one added by **your own** mail server. An attacker can write a fake one into the message.

## 4. Look-alike domains

Attackers register domains that resemble a real one:

| Trick | Example |
|---|---|
| Character swap | `rea1m-supplies.example` for `realm-supplies.example` (digit 1 for letter l) |
| Added word | `gielinorbank-secure.example` for `gielinorbank.example` |
| Different ending | `gielinorbank.example` vs `gielinorbank.example.verify-now.example` (the real domain is the part **before the last two labels**) |
| Subdomain trick | `login.gielinorbank.example.attacker.example` |

Read a domain **right to left** to find who actually owns it: `login . gielinorbank . example` → owned by whoever owns `gielinorbank.example`.

## 5. Links

The words you see and the address behind them can differ. In HTML mail, `<a href="REAL">TEXT</a>`: the **href** is where you go. In a text editor you can read it directly.

**Defang** every indicator you write down so nobody clicks it by accident:

| Real | Defanged |
|---|---|
| `https://evil.example/login` | `hxxps://evil[.]example/login` |
| `203.0.113.45` | `203[.]0[.]113[.]45` |
| `user@evil.example` | `user[@]evil[.]example` |

## 6. Attachments

Note the **name**, **size**, **type**, and the **SHA-256 hash** (a fingerprint). Analysts share hashes instead of files. Red flags: a macro-enabled Office file (`.docm`, `.xlsm`) sent unexpectedly, a document that tells you to "Enable Content", double extensions (`invoice.pdf.exe`), archives you did not ask for.

## 7. Pressure tactics

Phishing works by getting you to act before you think. Common levers: **urgency** ("24 hours"), **authority** ("the CEO"), **fear** ("account suspended"), **greed** ("refund", "prize"), **secrecy** ("keep this between us"), and **unusual channels** ("don't call, just reply").

## 8. Keep in mind

- Absence of a trick is not proof of safety. Some phishing has no links or attachments at all (sample 06).
- Presence of a scary word is not proof of phishing. Newsletters shout.
- A good verdict states **what you concluded, how confident you are, and the evidence**.

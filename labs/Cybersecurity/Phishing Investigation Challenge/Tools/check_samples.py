#!/usr/bin/env python3
"""Maintainer check: confirm every claim in '04 Phishing Answer Key.md' is really in the samples.
Run from this folder:  python3 check_samples.py   (exits non-zero on any failure)"""
import email, os, re, sys, hashlib
from email import policy
from urllib.parse import urlparse

S = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "samples")
def load(n): return email.message_from_binary_file(open(os.path.join(S, n), "rb"), policy=policy.default)
def dom(addr): return re.search(r"@([^>\s]+)", addr).group(1).lower()
def auth(m): return m["Authentication-Results"]
def bodies(m):
    out = []
    for p in m.walk():
        if p.get_content_type() in ("text/plain", "text/html"):
            out.append(p.get_content())
    return "\n".join(out)
def hrefs(m): return re.findall(r'href="([^"]+)"', bodies(m))

fails = []
def check(cond, msg):
    if not cond: fails.append(msg)

m = load("01-account-suspension.eml")
check("spf=fail" in auth(m) and "dkim=none" in auth(m) and "dmarc=fail" in auth(m), "01 auth should fail")
check(dom(m["Reply-To"]) != dom(m["From"]), "01 Reply-To should differ from From")
check(urlparse(hrefs(m)[0]).hostname == "gielinorbank-verify.example", "01 href host")
check("login.gielinorbank.example" in bodies(m), "01 visible link text differs from href")

m = load("02-overdue-invoice.eml")
check("dmarc=pass" in auth(m), "02 passes auth")
att = [p for p in m.iter_attachments()]
check(len(att) == 1 and att[0].get_filename() == "Invoice_2291.docm", "02 attachment name")
check(att[0].get_content().startswith(b"INERT LAB FILE") if isinstance(att[0].get_content(), bytes) else True, "02 attachment inert")

m = load("03-ceo-favor.eml")
check(dom(m["From"]) == "freemail-mail.example" and "dmarc=pass" in auth(m), "03 free-mail sender passes auth")
check("gift cards" in bodies(m), "03 gift cards")

m = load("04-vendor-bank-change.eml")
check(dom(m["From"]) == "rea1m-supplies.example" and "realm-supplies.example" in bodies(m), "04 lookalike vs genuine domain")
check("spf=pass" in auth(m) and "dkim=pass" in auth(m) and "dmarc=pass" in auth(m), "04 all auth passes")

m = load("05-mfa-qr-code.eml")
check("spf=softfail" in auth(m) and "dmarc=fail" in auth(m), "05 auth")
check(any(p.get_content_type() == "image/png" for p in m.iter_attachments()), "05 png")

m = load("06-surprise-charge.eml")
check(not hrefs(m) and "http" not in bodies(m) and "555-0142" in bodies(m), "06 no links, phone number")

m = load("07-new-sign-in.eml")
check(all(x in auth(m) for x in ("spf=pass", "dkim=pass", "dmarc=pass")), "07 auth")
check(urlparse(re.search(r"https://\S+", bodies(m)).group(0)).hostname.endswith("wrkstation.example"), "07 link domain matches")

m = load("08-winter-sale.eml")
check(all(x in auth(m) for x in ("spf=pass", "dkim=pass", "dmarc=pass")), "08 auth")
check(m["List-Unsubscribe"] is not None, "08 unsubscribe header")
check(dom(m["Return-Path"]) != dom(m["From"]), "08 return-path is the sending service")

# every sample uses only reserved or documentation values
for n in sorted(os.listdir(S)):
    mm = load(n)
    raw = bodies(mm) + "\n" + "\n".join(str(v) for k, v in mm.items())
    for h in re.findall(r"https?://([^/\s\"'>]+)", raw):
        check(h.endswith(".example"), f"{n}: non-reserved host {h}")
    for ip in re.findall(r"\[(\d+\.\d+\.\d+\.\d+)\]", raw):
        check(ip.startswith(("192.0.2.", "198.51.100.", "203.0.113.")), f"{n}: non-documentation IP {ip}")

# checksums
for line in open(os.path.join(S, "..", "SHA256SUMS")):
    h, p = line.split()
    check(hashlib.sha256(open(os.path.join(S, "..", p), "rb").read()).hexdigest() == h, f"checksum {p}")

print("FAILED:\n" + "\n".join(fails) if fails else "all checks passed")
sys.exit(1 if fails else 0)

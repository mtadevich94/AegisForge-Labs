#!/usr/bin/env python3
"""Generate the eight lab emails into ../samples/ and write SHA256SUMS.

Everything here is fictional. Domains end in .example (reserved, never resolves),
IP addresses come from the documentation ranges (192.0.2.0/24, 198.51.100.0/24,
203.0.113.0/24), phone numbers use the reserved 555-01xx block, and the one
"attachment" is plain text. Output is deterministic: running this twice gives
byte-identical files, so SHA256SUMS stays valid.

Learners do not need to run this; the finished .eml files are in ../samples/.
Maintainers: `pip install qrcode pillow`, then `python3 make_samples.py`.
"""
import base64, hashlib, io, os
from email.message import EmailMessage
from email import policy

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "samples")
os.makedirs(OUT, exist_ok=True)


def base(msg, *, frm, to, subject, date, mid, received, auth, reply_to=None, return_path=None, extra=None):
    msg["Return-Path"] = f"<{return_path}>" if return_path else None
    for r in received:
        msg["Received"] = r
    msg["Authentication-Results"] = auth
    msg["From"] = frm
    msg["To"] = to
    if reply_to:
        msg["Reply-To"] = reply_to
    msg["Subject"] = subject
    msg["Date"] = date
    msg["Message-ID"] = mid
    msg["MIME-Version"] = "1.0"
    for k, v in (extra or {}).items():
        msg[k] = v


def save(name, msg):
    if msg.is_multipart():
        parts = [msg] + [p for p in msg.walk() if p is not msg and p.is_multipart()]
        for i, p in enumerate(parts):
            p.set_boundary(f"lab-boundary-{name[:2]}-{i}")
    data = msg.as_bytes(policy=policy.SMTP)
    with open(os.path.join(OUT, name), "wb") as f:
        f.write(data)


def new():
    m = EmailMessage()
    return m


TO = "alex.rivers@wrkstation.example"

# 01 Credential harvest -------------------------------------------------------
m = new()
base(m,
     frm='"Gielinor Bank Security" <alerts@gielinorbank-secure.example>',
     to=TO, subject="URGENT: Your account will be suspended in 24 hours",
     date="Mon, 02 Mar 2026 08:14:09 +0000", mid="<8f21c3a0.01@gielinorbank-secure.example>",
     return_path="bounce@mailer77.cheap-host.example",
     reply_to="support-desk@securemail-help.example",
     received=[
         "from mailer77.cheap-host.example (mailer77.cheap-host.example [203.0.113.45]) by mx.wrkstation.example with ESMTP; Mon, 02 Mar 2026 08:14:11 +0000",
         "from unknown (HELO localhost) (10.9.8.7) by mailer77.cheap-host.example; Mon, 02 Mar 2026 08:14:08 +0000",
     ],
     auth="mx.wrkstation.example; spf=fail smtp.mailfrom=mailer77.cheap-host.example; dkim=none; dmarc=fail header.from=gielinorbank-secure.example")
m.set_content(
    "Dear Customer,\n\nWe detected unusual activity on your Gielinor Bank account. "
    "To avoid suspension you must verify your identity within 24 hours.\n\n"
    "Verify now: https://login.gielinorbank.example/verify\n\n"
    "Failure to act will result in permanent loss of access.\n\nGielinor Bank Security Team\n")
m.add_alternative(
    '<p>Dear Customer,</p><p>We detected unusual activity on your Gielinor Bank account. '
    'To avoid suspension you must verify your identity within <b>24 hours</b>.</p>'
    '<p><a href="https://gielinorbank-verify.example/login?session=a8f3">https://login.gielinorbank.example/verify</a></p>'
    '<p>Failure to act will result in permanent loss of access.</p><p>Gielinor Bank Security Team</p>',
    subtype="html")
save("01-account-suspension.eml", m)

# 02 Fake invoice with a macro-enabled "attachment" ---------------------------
m = new()
base(m,
     frm='"Accounts Receivable" <billing@brightleaf-logistics.example>',
     to=TO, subject="Invoice 2291 overdue - see attached",
     date="Tue, 03 Mar 2026 13:40:55 +0000", mid="<c7d90e11.02@brightleaf-logistics.example>",
     return_path="billing@brightleaf-logistics.example",
     received=[
         "from smtp.brightleaf-logistics.example (smtp.brightleaf-logistics.example [198.51.100.23]) by mx.wrkstation.example with ESMTP; Tue, 03 Mar 2026 13:40:57 +0000",
     ],
     auth="mx.wrkstation.example; spf=pass smtp.mailfrom=brightleaf-logistics.example; dkim=pass header.d=brightleaf-logistics.example; dmarc=pass header.from=brightleaf-logistics.example")
m.set_content(
    "Hello,\n\nYour invoice 2291 is now 30 days overdue. Please open the attached document and "
    "click 'Enable Content' to view the payment details.\n\nThanks,\nAccounts Receivable\n"
    "(This company has never contacted you before.)\n")
m.add_attachment(
    b"INERT LAB FILE. This is plain text, not a Word document. Nothing here can run.\n",
    maintype="application", subtype="vnd.ms-word.document.macroEnabled.12", filename="Invoice_2291.docm")
save("02-overdue-invoice.eml", m)

# 03 Business email compromise (gift cards) -----------------------------------
m = new()
base(m,
     frm='"Marcus Vale (CEO)" <marcus.vale.ceo@freemail-mail.example>',
     to=TO, subject="Quick favor, are you at your desk?",
     date="Wed, 04 Mar 2026 15:02:31 +0000", mid="<5b3a77f2.03@freemail-mail.example>",
     return_path="marcus.vale.ceo@freemail-mail.example",
     received=[
         "from mail-out.freemail-mail.example (mail-out.freemail-mail.example [192.0.2.88]) by mx.wrkstation.example with ESMTP; Wed, 04 Mar 2026 15:02:33 +0000",
     ],
     auth="mx.wrkstation.example; spf=pass smtp.mailfrom=freemail-mail.example; dkim=pass header.d=freemail-mail.example; dmarc=pass header.from=freemail-mail.example")
m.set_content(
    "Alex,\n\nI'm in a meeting and can't take calls. I need you to buy 5 gift cards, $200 each, "
    "for a client gift. Scratch off the backs and send me the codes by reply. I'll reimburse you today.\n\n"
    "Keep this between us for now. Reply as soon as you see this.\n\nMarcus\nSent from my phone\n")
save("03-ceo-favor.eml", m)

# 04 Look-alike vendor domain, bank details changed (everything authenticates) -
m = new()
base(m,
     frm='"Dana Whitlock" <dana.whitlock@rea1m-supplies.example>',
     to=TO, subject="RE: PO 5530 - updated remittance details",
     date="Thu, 05 Mar 2026 09:21:44 +0000", mid="<e41d0a96.04@rea1m-supplies.example>",
     return_path="dana.whitlock@rea1m-supplies.example",
     received=[
         "from mail.rea1m-supplies.example (mail.rea1m-supplies.example [198.51.100.77]) by mx.wrkstation.example with ESMTP; Thu, 05 Mar 2026 09:21:46 +0000",
     ],
     auth="mx.wrkstation.example; spf=pass smtp.mailfrom=rea1m-supplies.example; dkim=pass header.d=rea1m-supplies.example; dmarc=pass header.from=rea1m-supplies.example")
m.set_content(
    "Hi Alex,\n\nFollowing up on PO 5530. Our bank has changed, so please use the new account for this "
    "and all future payments. New details are below. Please confirm once the transfer is scheduled.\n\n"
    "  Bank: Example Savings Bank\n  Account: 00-000-0000 (fictional)\n\nThanks,\nDana Whitlock\nRealm Supplies\n\n"
    "On Mon, 02 Mar 2026, Alex Rivers wrote:\n> Please send the invoice for PO 5530 to ap@realm-supplies.example\n")
save("04-vendor-bank-change.eml", m)

# 05 QR-code lure -------------------------------------------------------------
import qrcode
qr = qrcode.make("https://mfa-reenroll-wrkstation.example/qr?u=alex.rivers&t=91ac")
buf = io.BytesIO(); qr.save(buf, format="PNG")
m = new()
base(m,
     frm='"IT Helpdesk" <helpdesk@wrkstation-it.example>',
     to=TO, subject="Action required: re-enroll your MFA device",
     date="Fri, 06 Mar 2026 07:55:02 +0000", mid="<7ac28b50.05@wrkstation-it.example>",
     return_path="helpdesk@wrkstation-it.example",
     received=[
         "from relay.wrkstation-it.example (relay.wrkstation-it.example [203.0.113.130]) by mx.wrkstation.example with ESMTP; Fri, 06 Mar 2026 07:55:04 +0000",
     ],
     auth="mx.wrkstation.example; spf=softfail smtp.mailfrom=wrkstation-it.example; dkim=none; dmarc=fail header.from=wrkstation-it.example")
m.set_content(
    "Hello,\n\nWe are upgrading our sign-in system. Scan the QR code below with your phone to re-enroll your "
    "MFA device before Friday 5 p.m., or your account will be locked.\n\nIT Helpdesk\n")
m.add_attachment(buf.getvalue(), maintype="image", subtype="png", filename="scan-me.png")
save("05-mfa-qr-code.eml", m)

# 06 Callback phishing --------------------------------------------------------
m = new()
base(m,
     frm='"Subscription Services" <receipts@renewal-notice-center.example>',
     to=TO, subject="Your annual plan has renewed: $499.00 charged",
     date="Sat, 07 Mar 2026 11:11:11 +0000", mid="<30fe9d4c.06@renewal-notice-center.example>",
     return_path="receipts@renewal-notice-center.example",
     received=[
         "from out.renewal-notice-center.example (out.renewal-notice-center.example [192.0.2.201]) by mx.wrkstation.example with ESMTP; Sat, 07 Mar 2026 11:11:13 +0000",
     ],
     auth="mx.wrkstation.example; spf=pass smtp.mailfrom=renewal-notice-center.example; dkim=pass header.d=renewal-notice-center.example; dmarc=pass header.from=renewal-notice-center.example")
m.set_content(
    "Thank you for your purchase.\n\nOrder #A-77412\nItem: Premium Protection Plan (1 year)\nCharged: $499.00 to your card on file\n\n"
    "If you did not authorize this charge, call our billing team immediately at 1-555-0142 to cancel and "
    "receive a full refund. Have your account and bank details ready.\n")
save("06-surprise-charge.eml", m)

# 07 LEGITIMATE: automated sign-in alert --------------------------------------
m = new()
base(m,
     frm='"Wrkstation Sign-in" <no-reply@accounts.wrkstation.example>',
     to=TO, subject="New sign-in to your Wrkstation account",
     date="Sun, 08 Mar 2026 06:30:00 +0000", mid="<1a2b3c4d.07@accounts.wrkstation.example>",
     return_path="bounces@accounts.wrkstation.example",
     received=[
         "from smtp.accounts.wrkstation.example (smtp.accounts.wrkstation.example [198.51.100.9]) by mx.wrkstation.example with ESMTP; Sun, 08 Mar 2026 06:30:02 +0000",
     ],
     auth="mx.wrkstation.example; spf=pass smtp.mailfrom=accounts.wrkstation.example; dkim=pass header.d=wrkstation.example; dmarc=pass header.from=accounts.wrkstation.example")
m.set_content(
    "Hi Alex,\n\nWe noticed a new sign-in to your account.\n\n  Device: Windows laptop\n  Time: 8 Mar 2026, 06:29 UTC\n\n"
    "If this was you, no action is needed. If it was not, review your recent activity at "
    "https://accounts.wrkstation.example/security and change your password.\n\nThe Wrkstation Accounts Team\n")
save("07-new-sign-in.eml", m)

# 08 LEGITIMATE but loud: marketing newsletter --------------------------------
m = new()
base(m,
     frm='"Gielinor Gear Co." <deals@news.gielinorgear.example>',
     to=TO, subject="!!! LAST CHANCE: 48 HOURS ONLY - 60% OFF EVERYTHING !!!",
     date="Mon, 09 Mar 2026 10:00:00 +0000", mid="<9e8d7c6b.08@news.gielinorgear.example>",
     return_path="bounce-7731@em.mailservice-esp.example",
     received=[
         "from out3.mailservice-esp.example (out3.mailservice-esp.example [192.0.2.60]) by mx.wrkstation.example with ESMTP; Mon, 09 Mar 2026 10:00:03 +0000",
     ],
     auth="mx.wrkstation.example; spf=pass smtp.mailfrom=em.mailservice-esp.example; dkim=pass header.d=news.gielinorgear.example; dmarc=pass header.from=news.gielinorgear.example",
     extra={"List-Unsubscribe": "<https://news.gielinorgear.example/unsubscribe?id=7731>"})
m.set_content(
    "WINTER SALE ENDS SOON!\n\nSave 60% on boots, packs and tents. Shop now: https://news.gielinorgear.example/sale\n\n"
    "You are receiving this because you subscribed at gielinorgear.example. "
    "Unsubscribe: https://news.gielinorgear.example/unsubscribe?id=7731\n")
save("08-winter-sale.eml", m)

# checksums
sums = []
for n in sorted(os.listdir(OUT)):
    if n.endswith(".eml"):
        sums.append(f"{hashlib.sha256(open(os.path.join(OUT, n), 'rb').read()).hexdigest()}  samples/{n}")
open(os.path.join(OUT, "..", "SHA256SUMS"), "w").write("\n".join(sums) + "\n")
print("wrote", len(sums), "samples")

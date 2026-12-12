#!/usr/bin/env python3
"""Save the attachments of an .eml file into ./attachments/ WITHOUT opening them,
and print each file's name, size and SHA-256. Usage: python3 extract_attachments.py ../samples/02-overdue-invoice.eml"""
import email, hashlib, os, sys
from email import policy

if len(sys.argv) != 2:
    sys.exit("usage: extract_attachments.py file.eml")
msg = email.message_from_binary_file(open(sys.argv[1], "rb"), policy=policy.default)
os.makedirs("attachments", exist_ok=True)
found = 0
for part in msg.iter_attachments():
    name = os.path.basename(part.get_filename() or "unnamed")
    data = part.get_payload(decode=True)
    with open(os.path.join("attachments", name), "wb") as f:
        f.write(data)
    print(f"{name}  {len(data)} bytes  sha256={hashlib.sha256(data).hexdigest()}  type={part.get_content_type()}")
    found += 1
print("no attachments" if not found else f"saved {found} file(s) to ./attachments/ (do not open them)")

#!/usr/bin/env bash
# Alert Triage Shift: events for WATCHTOWER. Lab VM only.
#   ./shift-linux.sh part1     a mistyped sudo password
#   ./shift-linux.sh part2     creates a new account with sudo rights
#   ./shift-linux.sh cleanup   removes what part2 created
# Run as the normal 'analyst' user (NOT with sudo in front); the script calls sudo itself,
# so the log shows who asked for each change. Read it first; it is short.
set -u
NEWUSER="svc-backup2"

if [ "$(hostname)" != "WATCHTOWER" ]; then
  echo "This script only runs on the lab VM named WATCHTOWER (this one is '$(hostname)'). Stopping." >&2
  exit 1
fi
if [ "$(id -u)" -eq 0 ]; then
  echo "Run this as your normal user, without sudo in front. Stopping." >&2
  exit 1
fi

case "${1:-}" in
  part1)
    echo "Part 1: one mistyped sudo password, then a correct one."
    sudo -k
    echo "not-the-password" | sudo -S -v 2>/dev/null || true     # the typo
    echo "Now type your real password once to finish:"
    sudo -v                                                      # the correct one
    sudo ls /root >/dev/null
    echo "Part 1 done. Wait a minute, then continue with the shift guide."
    ;;
  part2)
    echo "Part 2: creating the account '$NEWUSER' with sudo rights."
    sudo -v
    sudo useradd -m -s /bin/bash -G sudo "$NEWUSER"
    echo "Part 2 done. The account has no password, so nobody can log in as it."
    ;;
  cleanup)
    sudo -v
    sudo userdel -r "$NEWUSER" 2>/dev/null && echo "Removed $NEWUSER." || echo "$NEWUSER was not there."
    ;;
  *)
    echo "Usage: ./shift-linux.sh part1 | part2 | cleanup" >&2
    exit 2
    ;;
esac

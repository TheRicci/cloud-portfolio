#!/usr/bin/env bash
# Opens a TCP connection to 1.1.1.1:443, so no DNS is involved. Prints open, timeout or refused.
timeout 4 bash -c '</dev/tcp/1.1.1.1/443' >/dev/null 2>&1
case $? in
  0) echo open ;;
  124) echo timeout ;;
  *) echo refused ;;
esac

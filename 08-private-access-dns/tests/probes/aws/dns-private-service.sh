#!/usr/bin/env bash
# Prints private, public or nodns: where the name of the service that has an interface endpoint (STS) points.
name="sts.${REGION:?}.amazonaws.com"
py=python3
"$py" -c 'import sys' >/dev/null 2>&1 || py=python
addr="$("$py" -c 'import socket,sys; print(socket.getaddrinfo(sys.argv[1], None, socket.AF_INET)[0][4][0])' "$name" 2>/dev/null)"
case "$addr" in
  "") echo nodns ;;
  10.* | 192.168.* | 172.1[6-9].* | 172.2[0-9].* | 172.3[01].*) echo private ;;
  *) echo public ;;
esac

#!/usr/bin/env bash
# Calls a service with no private path (the Azure management endpoint). Prints timeout when the network blocks it.
curl -s -o /dev/null --max-time 6 https://management.azure.com/
rc=$?
if (( rc == 28 )); then
  echo timeout
elif (( rc == 6 )); then
  echo nodns
elif (( rc == 0 )); then
  echo ok
else
  echo other
fi

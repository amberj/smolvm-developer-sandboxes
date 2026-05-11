#!/bin/bash

set -euo pipefail

machines=$(smolvm machine ls --json | jq -r '.[].name')

for machine in $machines; do
  echo ""
  #echo ">>> Deleting: $machine"
  smolvm machine delete "$machine" < /dev/tty
done

echo ""
echo "All machines processed."
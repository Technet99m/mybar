#!/usr/bin/env bash
# mybar moved to https://github.com/Technet99m/rice. This runs the bootstrap script there,
# so the old address keeps working.
set -euo pipefail
script=$(curl -fsSL https://raw.githubusercontent.com/Technet99m/rice/main/bootstrap.sh)
exec bash <(printf "%s\n" "$script")

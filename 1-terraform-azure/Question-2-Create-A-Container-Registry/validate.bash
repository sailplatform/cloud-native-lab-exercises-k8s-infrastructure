#!/usr/bin/env bash
# ============================================================================
#  validate.bash — Terraform Q2: Create a Container Registry
# ============================================================================
#  Prints PASS or FAIL for each requirement in problem.md. The exit code is the
#  number of failed checks (0 = all passed).
#
#  This script only READS: Azure (az ... show), your Terraform state
#  (terraform state list, terraform output) and, in Q5, your cluster
#  (kubectl get). It never changes anything.
# ============================================================================
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Find lab-config.sh in this folder or a parent folder, and load it.
find_config() {
  local dir="$SCRIPT_DIR"
  while [[ "$dir" != "/" ]]; do
    if [[ -f "$dir/lab-config.sh" ]]; then echo "$dir/lab-config.sh"; return 0; fi
    dir="$(dirname "$dir")"
  done
  return 1
}
CONFIG="$(find_config)" || { echo "ERROR: could not find lab-config.sh" >&2; exit 1; }
# shellcheck source=/dev/null
source "$CONFIG"

RG="$(lab_rg tf02)"
WORK="$(lab_workdir tf02)"

# in_state <address>: the Terraform state in your work folder lists this resource.
in_state() { terraform -chdir="$WORK" state list 2>/dev/null | grep -qx "$1"; }

ACR="$(lab_acr_name tf02)"

echo "======================================================"
echo " Checking Terraform Q2: Create a Container Registry"
echo "   Work folder: $WORK   Registry: $ACR"
echo "======================================================"

declares_acr_name() { grep -Eqs '^[[:space:]]*variable[[:space:]]+"acr_name"' "$WORK"/*.tf; }

# 1. A variable for the name
check "Your configuration declares the variable acr_name" \
  declares_acr_name

# 2. Terraform created the registry
check "Terraform's state lists azurerm_container_registry.acr" \
  in_state azurerm_container_registry.acr

# 3. The registry in Azure
check "Registry $ACR exists in $RG" \
  az acr show --name "$ACR" --resource-group "$RG"

# 4. The cheapest tier
check_eq "Registry SKU is Basic" "Basic" \
  az acr show --name "$ACR" --query sku.name -o tsv

# 5. No shared admin password
check_eq "The admin user is disabled" "false" \
  az acr show --name "$ACR" --query adminUserEnabled -o tsv

# 6. The output
check_eq "terraform output acr_login_server prints $ACR.azurecr.io" "$ACR.azurecr.io" \
  terraform -chdir="$WORK" output -raw acr_login_server

lab_summary

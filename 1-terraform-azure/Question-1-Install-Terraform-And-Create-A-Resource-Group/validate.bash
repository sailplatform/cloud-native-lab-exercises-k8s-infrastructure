#!/usr/bin/env bash
# ============================================================================
#  validate.bash — Terraform Q1: Install Terraform and Create a Resource Group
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

RG="$(lab_rg tf01)"
WORK="$(lab_workdir tf01)"

# in_state <address>: the Terraform state in your work folder lists this resource.
in_state() { terraform -chdir="$WORK" state list 2>/dev/null | grep -qx "$1"; }

echo "======================================================"
echo " Checking Terraform Q1: Install Terraform and Create a Resource Group"
echo "   Work folder: $WORK   Resource group: $RG"
echo "======================================================"

# terraform_117: Terraform is installed and its version is 1.17 or newer.
terraform_117() {
  terraform version -json 2>/dev/null | "${LAB_PYTHON:-python3}" -c '
import json, sys
major, minor = (int(x) for x in json.load(sys.stdin)["terraform_version"].split(".")[:2])
sys.exit(0 if (major, minor) >= (1, 17) else 1)'
}

# azurerm_5: the lock file pins version 5.x of the azurerm provider.
azurerm_5() {
  grep -A2 'registry.terraform.io/hashicorp/azurerm' "$WORK/.terraform.lock.hcl" 2>/dev/null \
    | grep -Eq 'version[[:space:]]*=[[:space:]]*"5\.'
}

# 1. Terraform is installed
check "Terraform 1.17 or newer is installed" \
  terraform_117

# 2. The configuration file
check "main.tf exists in the work folder" \
  test -f "$WORK/main.tf"

# 3. The provider
check "terraform init installed the azurerm provider, version 5.x (.terraform.lock.hcl)" \
  azurerm_5

# 4. Terraform created it
check "Terraform's state lists an azurerm_resource_group (you ran terraform apply)" \
  bash -c "terraform -chdir='$WORK' state list 2>/dev/null | grep -q '^azurerm_resource_group\.'"

# 5. The resource group in Azure
check "Resource group $RG exists in Azure" \
  az group show --name "$RG"

# 6. Its region
check_eq "Resource group is in $LAB_LOCATION" "$LAB_LOCATION" \
  az group show --name "$RG" --query location -o tsv

# 7. Its tag
check_eq "Resource group has the tag course = cloud-native" "cloud-native" \
  az group show --name "$RG" --query tags.course -o tsv

lab_summary

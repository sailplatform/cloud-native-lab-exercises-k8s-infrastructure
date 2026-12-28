#!/usr/bin/env bash
# ============================================================================
#  validate.bash — Terraform Q4: Let the Cluster Pull from the Registry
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

RG="$(lab_rg tf04)"
WORK="$(lab_workdir tf04)"

# in_state <address>: the Terraform state in your work folder lists this resource.
in_state() { terraform -chdir="$WORK" state list 2>/dev/null | grep -qx "$1"; }

ACR="$(lab_acr_name tf04)"
AKS="aks-tf04"

echo "======================================================"
echo " Checking Terraform Q4: Let the Cluster Pull from the Registry"
echo "   Work folder: $WORK   Registry: $ACR   Cluster: $AKS"
echo "======================================================"

kubelet_id() {
  az aks show -g "$RG" -n "$AKS" --query identityProfile.kubeletidentity.objectId -o tsv 2>/dev/null
}
acr_id() { az acr show -n "$ACR" --query id -o tsv 2>/dev/null; }

# acr_pull_count: how many AcrPull role assignments the kubelet identity has on the registry.
acr_pull_count() {
  local principal scope
  principal="$(kubelet_id)"; scope="$(acr_id)"
  [[ -n "$principal" && -n "$scope" ]] || { echo 0; return; }
  az role assignment list --scope "$scope" --assignee "$principal" --role AcrPull --query "length(@)" -o tsv
}
has_acr_pull() { [[ "$(acr_pull_count)" -ge 1 ]]; }

# 1. The registry
check "Registry $ACR exists" \
  az acr show --name "$ACR" --resource-group "$RG"

# 2. The cluster
check_eq "Cluster $AKS exists and finished creating" "Succeeded" \
  az aks show -g "$RG" -n "$AKS" --query provisioningState -o tsv

# 3. Terraform manages the permission
check "Terraform's state lists an azurerm_role_assignment" \
  bash -c "terraform -chdir='$WORK' state list 2>/dev/null | grep -q '^azurerm_role_assignment\.'"

# 4. The permission in Azure
check "The cluster's kubelet identity has the AcrPull role on $ACR" \
  has_acr_pull

# 5. Only the right to pull
check_eq "The kubelet identity has no other role on the registry" "0" \
  bash -c "az role assignment list --scope \"\$(az acr show -n '$ACR' --query id -o tsv)\" --assignee \"\$(az aks show -g '$RG' -n '$AKS' --query identityProfile.kubeletidentity.objectId -o tsv)\" --query \"length([?roleDefinitionName!='AcrPull'])\" -o tsv"

lab_summary

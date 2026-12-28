#!/usr/bin/env bash
# ============================================================================
#  validate.bash — Terraform Q3: Create a Two-Node AKS Cluster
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

RG="$(lab_rg tf03)"
WORK="$(lab_workdir tf03)"

# in_state <address>: the Terraform state in your work folder lists this resource.
in_state() { terraform -chdir="$WORK" state list 2>/dev/null | grep -qx "$1"; }

AKS="aks-tf03"

echo "======================================================"
echo " Checking Terraform Q3: Create a Two-Node AKS Cluster"
echo "   Work folder: $WORK   Cluster: $AKS"
echo "======================================================"

aks() { az aks show --resource-group "$RG" --name "$AKS" "$@"; }

# 1. Terraform created the cluster
check "Terraform's state lists azurerm_kubernetes_cluster.aks" \
  in_state azurerm_kubernetes_cluster.aks

# 2. The cluster in Azure
check_eq "Cluster $AKS exists and finished creating" "Succeeded" \
  aks --query provisioningState -o tsv

# 3. The node pool
check_eq "The node pool is called system" "system" \
  aks --query "agentPoolProfiles[0].name" -o tsv

# 4. Two nodes
check_eq "The node pool has 2 nodes" "2" \
  aks --query "agentPoolProfiles[0].count" -o tsv

# 5. Small, cheap nodes
check_eq "Each node is a $LAB_AKS_VM_SIZE VM" "$LAB_AKS_VM_SIZE" \
  aks --query "agentPoolProfiles[0].vmSize" -o tsv

# 6. A managed identity
check_eq "The cluster uses a system-assigned managed identity" "SystemAssigned" \
  aks --query identity.type -o tsv

# 7. Running
check_eq "The cluster is running" "Running" \
  aks --query powerState.code -o tsv

lab_summary

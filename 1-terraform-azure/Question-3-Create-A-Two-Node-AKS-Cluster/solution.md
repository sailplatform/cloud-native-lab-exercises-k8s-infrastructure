# Solution — Question 3: Create a Two-Node AKS Cluster

Read this only after you tried the task yourself. The code at the end matters least. What
matters is the thinking before it. When you finish reading, close this file and solve the
task again on your own.

---

## Step 1 — Turn the problem into a checklist

| Words in the problem | What it means for you |
|----------------------|-----------------------|
| a managed Kubernetes cluster | an `azurerm_kubernetes_cluster` resource named `aks-tf03` |
| you only choose the nodes | a `default_node_pool` block |
| two small, cheap nodes | `node_count = 2`, `vm_size = "Standard_B2s_v2"` |
| node pool name `system` | `name = "system"` inside the pool |
| managed identity | an `identity` block with `type = "SystemAssigned"` |

A **managed identity** is an Azure account for the cluster itself. Azure creates and rotates
its credentials, so nobody handles a password.

---

## Step 2 — Decide what must happen first

1. Copy the example from the docs.
2. Change it to match the checklist.
3. Run `terraform validate`. It finds missing parts **before** you wait 5 minutes for Azure.
4. `plan`, then `apply`.

---

## Step 3 — Find the right page in the docs

> <https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/kubernetes_cluster>

The **Example Usage** block has almost everything you need. But read the **Arguments
Reference** too: it lists which blocks are **(Required)**. In azurerm 5, the
`node_provisioning_profile` block is required, and the example on the page doesn't show it.
This happens in real docs. `terraform validate` tells you, and the Arguments Reference shows
the fix.

---

## Step 4 — Use `--help` to pick only what you need

```bash
terraform validate -help
az aks show --help
```

| My need | Command |
|---------|---------|
| check the files before you apply | `terraform validate` |
| check the cluster in Azure | `az aks show -g lab-k8sinfra-tf03-rg -n aks-tf03` |

---

## Step 5 — Build it step by step

Replace the `# TODO` line in `main.tf`:

```hcl
resource "azurerm_kubernetes_cluster" "aks" {
  name                = "aks-tf03"
  resource_group_name = azurerm_resource_group.lab.name
  location            = azurerm_resource_group.lab.location
  dns_prefix          = "aks-tf03"

  default_node_pool {
    name       = "system"
    node_count = 2
    vm_size    = "Standard_B2s_v2"
  }

  # Required since azurerm 5.0. "Manual" means: use the node pool above.
  node_provisioning_profile {
    mode = "Manual"
  }

  identity {
    type = "SystemAssigned"
  }
}
```

- `dns_prefix` starts the address of the cluster's API server.
- `default_node_pool` is the group of VMs that runs your containers.

Then:

```bash
cd ~/lab-work/k8s-infra-tf03
terraform init
terraform validate
terraform plan
terraform apply
```

While you wait, look in the Azure Portal. Azure creates a second resource group, called
`MC_lab-k8sinfra-tf03-rg_aks-tf03_centralus`, for the node VMs and the network. AKS
manages that group for you. Don't change it by hand.

---

## Step 6 — Check the result yourself

```bash
az aks show -g lab-k8sinfra-tf03-rg -n aks-tf03 \
  --query "{state:provisioningState, power:powerState.code, nodes:agentPoolProfiles[0].count, size:agentPoolProfiles[0].vmSize}"
```

Then run the validator from the question folder:

```bash
./validate.bash
```

---

## Step 7 — When something goes wrong

| What you see | What it means | What to do |
|--------------|---------------|------------|
| `Insufficient node_provisioning_profile blocks` | azurerm 5 needs this block | Add `node_provisioning_profile { mode = "Manual" }` |
| `The VM size of Standard_B2s_v2 is not allowed in your subscription in location` | No capacity in this region | Change `LAB_LOCATION` in `lab-config.sh`, run `./cleanup.bash` and `./setup.bash` |
| `quota` in the error | Your subscription can't have more vCPUs | Delete clusters from other questions with their `cleanup.bash` |
| `apply` waits for a long time | AKS takes about 5 minutes | Wait. Don't press `Ctrl + C` |

---

## Cheat sheet

| Goal | Command |
|------|---------|
| Check files before you apply | `terraform validate` |
| Show a cluster | `az aks show -g <rg> -n <name>` |
| List the node pools | `az aks nodepool list -g <rg> --cluster-name <name> -o table` |

**What to remember:** read the **(Required)** labels in the Arguments Reference, and run
`terraform validate` before every slow `apply`.

---

**Now close this file.** Run `./cleanup.bash` and `./setup.bash`, then solve the task again
on your own until `./validate.bash` passes.

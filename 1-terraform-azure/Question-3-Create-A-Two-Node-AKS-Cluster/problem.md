# Question 3 — Create a Two-Node AKS Cluster

## Scenario

The team needs a Kubernetes cluster to run its apps. In Azure, a managed Kubernetes cluster
is called **AKS** (Azure Kubernetes Service). Azure runs the control plane for you. You only
choose the **nodes**: the VMs that run your containers. For a test environment, the team
wants two small, cheap nodes. As the developer, **add a two-node AKS cluster to the Terraform
configuration**.

`setup.bash` copies a starting configuration into your work folder. It already creates the
resource group.

## Requirements

You are done when all of these are true:

| # | Requirement | Value |
|---|-------------|-------|
| 1 | **Terraform** created the cluster | `azurerm_kubernetes_cluster.aks` is in the state |
| 2 | The **cluster** exists and finished creating | `aks-tf03` in `lab-k8sinfra-tf03-rg` |
| 3 | The node pool has this **name** | `system` |
| 4 | The node pool has **2 nodes** | |
| 5 | Each node is this **VM size** | `Standard_B2s_v2` |
| 6 | The cluster uses a **managed identity** | `SystemAssigned` |
| 7 | The cluster is **running** | |

Creating the cluster takes about 5 minutes.

> **Work folder:** `~/lab-work/k8s-infra-tf03`. `setup.bash` prints it.

## How to work on this question

1. Go into this folder and prepare the question:

   ```bash
   ./setup.bash
   ```

2. **Try to solve it yourself.** Start from the example in the azurerm docs.
3. Check your work:

   ```bash
   ./validate.bash
   ```

4. **Stuck?** Read [`solution.md`](solution.md). It shows how an expert thinks through
   this task.
5. **Then do it on your own.** Close the solution, start again from a clean state, and
   solve the task without help until `./validate.bash` passes:

   ```bash
   ./cleanup.bash
   ./setup.bash
   ```

## Clean up

A running cluster costs money. When you finish, delete this question's resource group and
work folder:

```bash
./cleanup.bash
```

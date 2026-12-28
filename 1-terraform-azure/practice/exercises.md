# Practice Exercises — Provisioning Kubernetes Infrastructure with Terraform

These are practice problems: **questions only**. There is no `setup.bash`, no
`validate.bash` and no `solution.md`. The worked questions taught you the skills. These
exercises help you practice until the steps feel natural.

Work on each one like an engineer works on a ticket:

1. **Turn the scenario into a checklist** of exact requirements.
2. **Find the resource** in the azurerm docs, and read its **(Required)** arguments.
3. **Run `terraform validate` and `terraform plan`** before every `apply`.
4. **Check the result yourself** with `az … show`.

## How to check your own work

You are the validator now. These commands show the truth:

```bash
terraform state list
terraform output
az group show --name <rg>
az acr show --name <registry>
az aks show --resource-group <rg> --name <cluster>
az role assignment list --scope <id> -o table
```

## Rules

- Work in `~/lab-work/practice/`, with a new folder for each exercise.
- Every resource group name starts with `lab-k8sinfra-practice-`.
- **A cluster costs money.** Run `terraform destroy` as soon as you finish an exercise with a
  cluster.

---

## Exercise 1 — Variables for everything that changes

Take your configuration from Question 4. Today the cluster name, the node count and the VM
size are typed into `main.tf`.

**Requirements**

- Variables `cluster_name`, `node_count` (a number, default `2`) and `node_vm_size` (default
  `Standard_B2s_v2`)
- `terraform plan` with `-var node_count=1` shows a 1-node cluster

---

## Exercise 2 — Outputs a teammate needs

**Requirements**

- Outputs for the resource group name, the cluster name and the registry address
- One more output that prints the exact `az aks get-credentials` command for this cluster

---

## Exercise 3 — Read a plan before you apply it

Apply a configuration with one resource group. Then change only its tag, and run
`terraform plan`.

**Requirements**

- Write one sentence that says whether Terraform will **update** or **replace** the group,
  and how the plan shows it (`~` or `-/+`)
- Do the same after you change the group's **name**. What is different, and why does it
  matter for a group that holds a cluster?

---

## Exercise 4 — Destroy safely

**Requirements**

- Create a resource group and a registry with Terraform
- Remove the registry with `terraform destroy -target`, then check with `az acr list` that
  only the registry is gone
- Destroy the rest, and check that `terraform state list` prints nothing

---

## Exercise 5 — A second node pool

The team wants to run AI workloads on separate nodes.

**Requirements**

- An `azurerm_kubernetes_cluster_node_pool` named `ai`, with 1 node of size
  `Standard_B2s_v2`, on a cluster from your configuration
- `kubectl get nodes` shows 3 nodes, and the new node's name contains `ai`
- Destroy everything when you finish

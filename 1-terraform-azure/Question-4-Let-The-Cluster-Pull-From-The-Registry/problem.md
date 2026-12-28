# Question 4 — Let the Cluster Pull from the Registry

## Scenario

The team now has a registry and a cluster, but they don't trust each other yet. When
Kubernetes tries to download an image from the private registry, Azure says
**unauthorized**. The cluster needs **permission to pull images**, and nothing more: it
must not be able to push or delete them. As the developer, **give the cluster's nodes the
right to pull from the registry, with Terraform**.

`setup.bash` copies a starting configuration into your work folder. It creates the resource
group, the registry and the cluster, but no permission. `setup.bash` also writes
`terraform.tfvars` with your registry's name.

## Requirements

You are done when all of these are true:

| # | Requirement | Value |
|---|-------------|-------|
| 1 | The **registry** exists | the name in `terraform.tfvars`, in `lab-k8sinfra-tf04-rg` |
| 2 | The **cluster** exists and finished creating | `aks-tf04` |
| 3 | **Terraform** manages the permission | an `azurerm_role_assignment` is in the state |
| 4 | The cluster's **kubelet identity** has this **role** on the registry | `AcrPull` |
| 5 | The kubelet identity has **no other role** on the registry | only `AcrPull` |

Creating the cluster takes about 5 minutes.

> **Work folder:** `~/lab-work/k8s-infra-tf04`. `setup.bash` prints it.

## How to work on this question

1. Go into this folder and prepare the question:

   ```bash
   ./setup.bash
   ```

2. **Try to solve it yourself.** Use the azurerm docs.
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

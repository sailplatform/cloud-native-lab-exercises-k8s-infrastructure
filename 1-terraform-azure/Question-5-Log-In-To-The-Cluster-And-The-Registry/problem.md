# Question 5 — Log In to the Cluster and the Registry

## Scenario

The infrastructure is ready: a registry, a cluster, and permission for the cluster to pull.
Now a developer must **use** it. They need two logins: one to talk to the cluster with
`kubectl`, and one to push images to the registry with `docker`. As a test, the team wants
a small sample web app copied into the registry and run on the cluster. As the developer,
**log in to both, push the sample image, and run it**.

`setup.bash` creates everything with Terraform for you: the resource group, the registry, the
cluster and the permission. This takes about 5–10 minutes.

## Requirements

You are done when all of these are true:

| # | Requirement | Value |
|---|-------------|-------|
| 1 | **kubectl** is installed | |
| 2 | Your **kubeconfig** has the cluster's context | `aks-tf05` |
| 3 | `kubectl` sees the cluster's **nodes** | 2 `Ready` nodes |
| 4 | Your **registry** has the sample image | `aks-helloworld:v1` |
| 5 | A **deployment** runs the image from your registry | `hello`, in the namespace `default` |
| 6 | The cluster **pulled** the image | `hello` has 1 ready replica |

The sample image is `mcr.microsoft.com/azuredocs/aks-helloworld:v1`, from Microsoft's public
registry.

> **Work folder:** `~/lab-work/k8s-infra-tf05`. `setup.bash` prints it, and your registry's
> name.

## How to work on this question

1. Go into this folder and prepare the question:

   ```bash
   ./setup.bash
   ```

2. **Try to solve it yourself.** Use the Azure CLI docs and `--help`.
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

A running cluster costs money. When you finish, delete this question's resource group, its
kubeconfig entry and its work folder:

```bash
./cleanup.bash
```

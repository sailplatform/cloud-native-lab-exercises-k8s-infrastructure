# Solution — Question 4: Let the Cluster Pull from the Registry

Read this only after you tried the task yourself. The code at the end matters least. What
matters is the thinking before it. When you finish reading, close this file and solve the
task again on your own.

---

## Step 1 — Turn the problem into a checklist

In Azure, a permission is a **role assignment**. It has three parts:

| Part | Question it answers | Here |
|------|---------------------|------|
| **who** (principal) | Who gets the permission? | the cluster's **kubelet identity** |
| **what** (role) | Which actions are allowed? | `AcrPull`: download images only |
| **where** (scope) | On which resource? | the registry |

Why the **kubelet** identity? The kubelet is the program on each node that starts
containers. It is the one that downloads images. AKS gives it its own identity, separate
from the cluster's identity.

---

## Step 2 — Decide what must happen first

1. Find the three values in Terraform: the registry's `id`, and the kubelet identity's
   `object_id`.
2. Add one `azurerm_role_assignment` resource.
3. `plan` and `apply`. Terraform creates the cluster first, because the role assignment refers
   to it.

Choose the **smallest** role that does the job. `AcrPush` or `Owner` would also let the
cluster pull, but they allow much more. This is the **principle of least privilege**.

---

## Step 3 — Find the right page in the docs

- Role assignments: <https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment>
- The cluster's attributes: the **Attributes Reference** of the `kubernetes_cluster` page lists
  `kubelet_identity`, with an `object_id`.
- ACR roles: <https://learn.microsoft.com/azure/container-registry/container-registry-roles>

---

## Step 4 — Use `--help` to pick only what you need

```bash
az role assignment list --help
```

| My need | Command |
|---------|---------|
| list the roles on the registry | `az role assignment list --scope <registry id> -o table` |
| find the kubelet identity | `az aks show -g <rg> -n <name> --query identityProfile.kubeletidentity.objectId -o tsv` |

---

## Step 5 — Build it step by step

Replace the `# TODO` line in `main.tf`:

```hcl
# Let the cluster's nodes (the kubelet identity) pull images from the registry
resource "azurerm_role_assignment" "aks_acr_pull" {
  scope                            = azurerm_container_registry.acr.id
  role_definition_name             = "AcrPull"
  principal_id                     = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
  skip_service_principal_aad_check = true
}
```

- `kubelet_identity[0]`: the attribute is a list with one item, so `[0]` takes that item.
- `skip_service_principal_aad_check = true`: the identity was created a few seconds ago.
  This option stops Terraform from failing while Azure is still copying it to every region.

Then:

```bash
cd ~/lab-work/k8s-infra-tf04
terraform init
terraform validate
terraform plan
terraform apply
```

The plan shows 4 resources to add. Terraform creates them in the right order, because of the
references.

---

## Step 6 — Check the result yourself

```bash
ACR_ID=$(az acr show -n "$(terraform output -raw acr_login_server | cut -d. -f1)" --query id -o tsv)
az role assignment list --scope "$ACR_ID" -o table
```

The table shows one row with the role `AcrPull`. Then run the validator from the question
folder:

```bash
./validate.bash
```

---

## Step 7 — When something goes wrong

| What you see | What it means | What to do |
|--------------|---------------|------------|
| `AuthorizationFailed … roleAssignments/write` | Your account can't give out permissions | Ask the subscription owner for the *User Access Administrator* or *Owner* role |
| `PrincipalNotFound` | The new identity isn't visible everywhere yet | Add `skip_service_principal_aad_check = true`, or run `terraform apply` again |
| `Unsupported attribute "kubelet_identity"` | A typo, or `[0]` is missing | `azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id` |
| Check 5 fails | You gave a second role too | Keep only `AcrPull` |

---

## Cheat sheet

| Goal | Code or command |
|------|-----------------|
| Give a permission | `azurerm_role_assignment` with `scope`, `role_definition_name`, `principal_id` |
| Who pulls images in AKS | `azurerm_kubernetes_cluster.<name>.kubelet_identity[0].object_id` |
| List permissions on a resource | `az role assignment list --scope <id> -o table` |

**What to remember:** every permission is who + what + where. Choose the smallest "what" that
works.

---

**Now close this file.** Run `./cleanup.bash` and `./setup.bash`, then solve the task again
on your own until `./validate.bash` passes.

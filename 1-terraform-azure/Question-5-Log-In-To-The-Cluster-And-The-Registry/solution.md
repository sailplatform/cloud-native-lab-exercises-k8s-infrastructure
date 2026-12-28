# Solution — Question 5: Log In to the Cluster and the Registry

Read this only after you tried the task yourself. The commands at the end matter least. What
matters is the thinking before them. When you finish reading, close this file and solve the
task again on your own.

---

## Step 1 — Turn the problem into a checklist

| Words in the problem | What it means for you |
|----------------------|-----------------------|
| talk to the cluster with `kubectl` | install `kubectl`, then get the cluster's credentials |
| push images with `docker` | log Docker in to the registry |
| copy the sample image into the registry | pull it, give it a new name, push it |
| run it on the cluster | a deployment called `hello` that uses **your registry's** copy |

---

## Step 2 — Decide what must happen first

1. **Install kubectl.**
2. **Log in to the cluster:** `az aks get-credentials` writes the cluster's address and a
   key into your **kubeconfig** file (`~/.kube/config`).
3. **Log in to the registry:** `az acr login` gives Docker a short-lived token. It uses your
   Azure login, so you need no registry password.
4. **Copy the image:** `docker pull`, `docker tag`, `docker push`.
5. **Run it:** `kubectl create deployment`.

An image's name says **where it lives**. `myacr.azurecr.io/aks-helloworld:v1` means: the
registry `myacr.azurecr.io`, the repository `aks-helloworld`, the tag `v1`. To push an image to
your registry, you give it a name that starts with your registry's address.

---

## Step 3 — Find the right page in the docs

- Connect to AKS: <https://learn.microsoft.com/azure/aks/learn/quick-kubernetes-deploy-cli#connect-to-the-cluster>
- Push to ACR: <https://learn.microsoft.com/azure/container-registry/container-registry-get-started-docker-cli>

---

## Step 4 — Use `--help` to pick only what you need

```bash
az aks get-credentials --help
az acr login --help
kubectl create deployment --help
```

| My need | Command |
|---------|---------|
| install kubectl | `sudo az aks install-cli` |
| log in to the cluster | `az aks get-credentials -g <rg> -n <cluster>` |
| log in to the registry | `az acr login -n <registry>` |
| run an image | `kubectl create deployment <name> --image=<image>` |

---

## Step 5 — Build it step by step

Set two variables, so you can copy the next commands as they are:

```bash
cd ~/lab-work/k8s-infra-tf05
ACR=$(terraform output -raw acr_login_server)
echo "$ACR"
```

**5a. Install kubectl**

```bash
sudo az aks install-cli
kubectl version --client
```

**5b. Log in to the cluster**

```bash
az aks get-credentials --resource-group lab-k8sinfra-tf05-rg --name aks-tf05
kubectl config get-contexts
kubectl get nodes
```

`get-credentials` adds a **context** called `aks-tf05` and makes it the current one. A context
is "which cluster, as which user". `kubectl get nodes` shows the 2 nodes.

**5c. Log in to the registry and copy the image**

```bash
az acr login --name "${ACR%%.*}"
docker pull mcr.microsoft.com/azuredocs/aks-helloworld:v1
docker tag mcr.microsoft.com/azuredocs/aks-helloworld:v1 "$ACR/aks-helloworld:v1"
docker push "$ACR/aks-helloworld:v1"
```

`${ACR%%.*}` cuts off everything from the first dot, so it gives the registry's short name.
`docker tag` doesn't copy anything. It only adds a second name to the same image.

If you work on a Mac with Apple silicon, add `--platform linux/amd64` to `docker pull`. AKS
nodes use Intel/AMD processors.

**5d. Run it on the cluster**

```bash
kubectl create deployment hello --image="$ACR/aks-helloworld:v1"
kubectl rollout status deployment/hello
```

The deployment goes into the `default` namespace, because you didn't name another one.

---

## Step 6 — Check the result yourself

```bash
az acr repository show-tags --name "${ACR%%.*}" --repository aks-helloworld -o table
kubectl get deployment hello
kubectl get pods -o wide
```

To see the app, forward a port from your jumpbox to the deployment. Run this in a second
terminal, and stop it with `Ctrl + C`:

```bash
kubectl port-forward deployment/hello 8080:80
```

Then, in the first terminal:

```bash
curl -s http://localhost:8080 | head -5
```

Then run the validator from the question folder:

```bash
./validate.bash
```

---

## Step 7 — When something goes wrong

| What you see | What it means | What to do |
|--------------|---------------|------------|
| `unauthorized: authentication required` on `docker push` | Docker isn't logged in to this registry | `az acr login --name <registry>` |
| Pod status `ImagePullBackOff` | The cluster can't download the image | Check the image name and tag. Check the AcrPull permission (Question 4) |
| `The connection to the server localhost:8080 was refused` | kubectl has no cluster context | `az aks get-credentials …` |
| `no matching manifest for linux/arm64` | You pulled on a Mac with Apple silicon | `docker pull --platform linux/amd64 …` |
| `kubectl` talks to the wrong cluster | Another context is current | `kubectl config use-context aks-tf05` |

---

## Cheat sheet

| Goal | Command |
|------|---------|
| Install kubectl | `sudo az aks install-cli` |
| Log in to a cluster | `az aks get-credentials -g <rg> -n <cluster>` |
| See and switch contexts | `kubectl config get-contexts`, `kubectl config use-context <name>` |
| Log in to a registry | `az acr login -n <registry>` |
| Copy an image to your registry | `docker pull`, `docker tag <src> <acr>/<repo>:<tag>`, `docker push` |
| Run an image | `kubectl create deployment <name> --image=<image>` |
| Reach a pod from your jumpbox | `kubectl port-forward deployment/<name> <local>:<container>` |

**What to remember:** two logins, two tools. `az aks get-credentials` is for `kubectl`, and
`az acr login` is for `docker`.

---

**Now close this file.** Run `./cleanup.bash` and `./setup.bash`, then solve the task again
on your own until `./validate.bash` passes.

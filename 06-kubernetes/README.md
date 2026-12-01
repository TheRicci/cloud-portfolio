# Kubernetes on AWS and Azure

A short-lived, side-by-side Kubernetes lab. The exact same workload, security rules, and 10-case test suite are deployed separately to **Amazon EKS** and **Azure AKS**, exposed through a plain `type: LoadBalancer` Service with zero cloud-specific annotations, tested from outside and inside the cluster, and torn down automatically with a leftover resource audit.

> **Verification status:** AWS EKS (`1.37`) passed all **10/10** test cases with `0` dropped requests and clean teardown/audit ([`tests/results/aws/summary.md`](tests/results/aws/summary.md)). Azure AKS static checks pass; live AKS run is pending.

---

## Architecture: How Kubernetes Connects to the Cloud

In managed Kubernetes (EKS and AKS), the cloud provider runs the **Control Plane** while your **Data Plane** (worker nodes) runs inside your cloud network. This diagram shows how `kubectl`, external HTTP traffic, in-cluster DNS, and cloud load balancers connect in this lab:

```mermaid
flowchart LR
    User["Your Machine (/32 IP) - kubectl + curl"]

    subgraph CloudControl["Managed Control Plane (AWS EKS / Azure AKS)"]
        API["kube-apiserver + PodSecurity (restricted)"]
        Sched["Scheduler + Controllers + PDB"]
        CCM["Cloud Controller Manager"]
        API --- Sched
        API --- CCM
    end

    subgraph CloudNet["Cloud Network (VPC 10.78.0.0/16 or AKS VNet)"]
        LB["Cloud Load Balancer :80 (Classic ELB / Standard LB)"]

        subgraph Node1["Worker Node 1 (AZ / Zone 1)"]
            KP1["kubelet + kube-proxy + CNI (cloud-managed)"]
            Pod1["echo Pod 1 (:5678) [lab]"]
            DNS["CoreDNS (auto-installed in kube-system)"]
            KP1 --- Pod1
        end

        subgraph Node2["Worker Node 2 (AZ / Zone 2)"]
            KP2["kubelet + kube-proxy + CNI (cloud-managed)"]
            Pod2["echo Pod 2 (:5678) [lab]"]
            TestPod["dns-check Pod (Case 5)"]
            KP2 --- Pod2
        end
    end

    User -->|"1. kubectl (restricted /32)"| API
    CCM -->|"2. Provisions LB"| LB
    User -->|"3. HTTP :80 (loadBalancerSourceRanges)"| LB
    LB -->|"4. NodePort :3xxxx"| KP1
    LB -->|"4. NodePort :3xxxx"| KP2
    KP1 -->|"5. Pod IP :5678"| Pod1
    KP2 -->|"5. Pod IP :5678"| Pod2
    TestPod -->|"6. DNS query: echo.lab.svc.cluster.local"| DNS
    TestPod -->|"ClusterIP :80 -> kube-proxy"| KP2
```

### 1. What AWS and Azure Provide Automatically

Before you apply a single YAML manifest, Terraform provisions the cluster and **EKS / AKS automatically run the Kubernetes platform layer** for you:

- **Control Plane (`kube-apiserver`, `etcd`, `kube-scheduler`, `kube-controller-manager`):** Hosted and managed by AWS/Azure. You never SSH into control-plane nodes or manage `etcd`.
- **Cloud Controller Manager (CCM):** Provided by AWS/Azure inside the control plane. It watches Kubernetes objects and talks to cloud APIs — e.g., when it sees a `Service` with `type: LoadBalancer`, it creates a real Classic ELB (AWS) or Standard Load Balancer (Azure).
- **In-Cluster DNS (`CoreDNS` in `kube-system`):** Automatically installed by both EKS and AKS. Whenever you create a Kubernetes `Service` named `echo` in namespace `lab`, CoreDNS automatically serves `echo.lab.svc.cluster.local` inside the cluster (this is where Case 5's DNS resolution comes from — we did not install DNS ourselves).
- **Node Networking (`CNI` + `kube-proxy`):** Automatically installed on every worker node so each Pod gets its own IP address and `kube-proxy` routes `ClusterIP` and `NodePort` traffic to healthy Pod IPs across nodes. *(AKS also pre-installs `metrics-server` and `konnectivity-agent`; EKS does not install `metrics-server` by default.)*

### 2. What We Deploy on Top (`deploy/k8s/`) and Why

Everything in [`deploy/k8s/`](deploy/k8s/) is our own application layer built on top of that cloud platform:

- **The workload inside each Pod ([`deployment.yaml`](deploy/k8s/deployment.yaml)):**
  Runs `hashicorp/http-echo:1.0` on port `5678`, answering `GET /` with plain-text `v1` (or `v2` during updates). We use `http-echo` instead of a custom app or heavy web server because it is a tiny, stateless binary that runs non-root on a read-only filesystem with zero registry setup, and its text output immediately proves *which revision* (`v1` vs `v2`) served each request.
- **Why each manifest & setting was chosen:**
  - **[`namespace.yaml`](deploy/k8s/namespace.yaml) (`lab` + `PodSecurity: restricted`):** Enforces Kubernetes' strictest built-in Pod Security Standard at `kube-apiserver` so any privileged or root pod is rejected before it can even be scheduled (Case 10).
  - **`replicas: 2` + `topologySpreadConstraints` (`DoNotSchedule`):** Two replicas alone could land on the same VM; `topologySpreadConstraints` forces 1 Pod onto Node 1 and 1 Pod onto Node 2 so losing a node never kills both pods.
  - **`RollingUpdate` (`maxUnavailable: 0`, `maxSurge: 1`) + `readinessProbe`:** Creates the new Pod first and waits for `HTTP GET / :5678` to pass before terminating an old Pod. If a release fails (Case 7), the bad Pod stalls while the old Pods keep serving 100% of traffic.
  - **`preStop: sleep 5`:** When a Pod is terminated during an update or node drain, Kubernetes deletes the container and updates network rules in parallel. Sleeping 5s gives `kube-proxy` and the cloud LB time to remove the Pod from their target lists before it stops answering (`0` dropped requests in Cases 6 & 9).
  - **`securityContext` + `automountServiceAccountToken: false`:** Runs as non-root UID/GID `65532`, read-only root filesystem, `allowPrivilegeEscalation: false`, `capabilities.drop: [ALL]`, `RuntimeDefault` seccomp, and no mounted Kubernetes API token — required to pass `PodSecurity: restricted`.
  - **`resources` (`25m`–`100m` CPU, `16Mi`–`64Mi` RAM):** Reserves predictable capacity on small 2-vCPU nodes without starving system pods.
  - **[`pdb.yaml`](deploy/k8s/pdb.yaml) (`PodDisruptionBudget: minAvailable: 1`):** Prevents voluntary node maintenance (`kubectl drain` in Case 9) from evicting both replicas at once. Combined with `topologySpreadConstraints`, the drained Pod's replacement stays `Pending` until `uncordon`.
  - **[`service.yaml`](deploy/k8s/service.yaml) (`type: LoadBalancer`, `:80 -> :5678`):** Creates a stable internal `ClusterIP` (registered in CoreDNS), opens a `NodePort` (`30000–32767`) on both nodes, and asks the cloud's CCM to provision an external load balancer. We deliberately omit cloud-specific annotations so AWS and Azure show their native defaults (Classic ELB + DNS name vs Standard LB + IP), restricted to your `/32` via `loadBalancerSourceRanges`.

---

## AWS EKS vs Azure AKS: How They Differ

Both clusters run the exact same Kubernetes workload and manifests, yet AWS and Azure split control-plane ownership, networking, identity, and load balancing very differently:

| Dimension | AWS (EKS) | Azure (AKS) |
| --- | --- | --- |
| **Terraform footprint & ownership** | **Explicit:** you build the VPC, IGW, route table, 2 public subnets with ELB discovery tags (`kubernetes.io/role/elb`), 2 IAM roles, cluster, and managed node group ([`aws/main.tf`](aws/main.tf)) | **Managed:** 1 Resource Group + 1 cluster block; AKS automatically builds and owns the VNet, NSGs, load balancer, and disks inside a separate node resource group (`rg-...-nodes`) ([`azure/main.tf`](azure/main.tf)) |
| **Control plane pricing & lifecycle** | `$0.10/hr` per cluster; jumps to `$0.60/hr` (6x) if a cluster enters Extended Support unless `upgrade_policy = STANDARD` is set | `$0/hr` on `sku_tier = "Free"` (no SLA); `$0.10/hr` for Standard tier with uptime SLA and LTS options |
| **API lockdown & node join** | Locking `public_access_cidrs` to `/32` **requires `endpoint_private_access = true` too** — otherwise worker nodes in the VPC try to register over the IP-filtered public endpoint and fail | `api_server_access_profile.authorized_ip_ranges` filters external `kubectl` traffic while AKS nodes still talk to the control plane through Azure's managed tunnel |
| **Cluster auth & `kubeconfig`** | EKS Access Entries (`authentication_mode = "API"`, `bootstrap_cluster_creator_admin_permissions = true`); `aws eks update-kubeconfig` writes an `exec` plugin calling `aws eks get-token` | `SystemAssigned` managed identity (or Entra ID); `az aks get-credentials` writes client certs / Azure auth into the kubeconfig |
| **Pod IAM / workload identity** | Node IAM role is shared by default; per-pod least privilege requires **IRSA** (OIDC + `sts:AssumeRoleWithWebIdentity`) or **EKS Pod Identity** | Node VMSS identity is shared by default; per-pod least privilege uses **Microsoft Entra Workload ID** (federated OIDC tokens on service accounts) |
| **Plain `Service` (`type: LoadBalancer`)** | Creates a **Classic Load Balancer (ELB)** by default and exposes a **DNS hostname**; NLB or L7 ALB require annotations or installing the **AWS Load Balancer Controller** | Creates a **Standard SKU Azure Load Balancer** (`load_balancer_sku = "standard"`) and exposes a **public IPv4 address**; L7 ingress is available via managed AGIC / App Routing add-ons |
| **Source IP filtering (`loadBalancerSourceRanges`)** | Managed as inbound rules on the Classic ELB security group | Managed as NSG rules on the AKS node subnet while keeping `AzureLoadBalancer` health probe traffic allowed |
| **CNI, pod IPs & network policy** | **Amazon VPC CNI** gives every pod a real VPC secondary IP (fast, no overlay, but pods per node are capped by ENI/IP limits per instance type); network policies need VPC CNI policy mode, Cilium, or Calico | **Azure CNI** (`network_plugin = "azure"`) also assigns VNet IPs to pods (or **Azure CNI Overlay** to isolate pod CIDRs); paired here with built-in **Azure NPM** (`network_policy = "azure"` — note Azure CNI Powered by Cilium is replacing NPM) |
| **Node OS, sizing & default add-ons** | Defaults to Amazon Linux 2023 (`AL2023_x86_64_STANDARD`), `20 GB` disk, flexible small instances (`t3.medium`), and ships `vpc-cni`, `coredns`, `kube-proxy` (no `metrics-server` by default) | Defaults to Ubuntu / Azure Linux VMSS nodes, larger OS disk (`64 GB` here), enforces **system node pool rules** (reserves system capacity and blocks some small burstable SKUs, hence `Standard_D2s_v5`), and pre-installs `coredns`, `konnectivity`, and `metrics-server` |
| **Control plane logs & cost traps** | Control plane logs go to CloudWatch Logs (disabled here via `enabled_cluster_log_types = []`); no NAT gateway is used so nodes use public IPs to pull images | Control plane diagnostic logs route to Log Analytics if enabled; Azure Standard LB also handles node outbound SNAT without needing a separate NAT gateway |
| **Teardown order** | Must delete the `lab` namespace first and wait for the ELB finalizer + ENIs to disappear, otherwise `terraform destroy` hangs deleting the VPC/subnets | Deleting the namespace removes the LB frontend; `terraform destroy` deletes the RG and AKS cleans up `rg-...-nodes` |

Live timing and cost measurements from running this lab go in [`docs/aws-vs-azure.md`](docs/aws-vs-azure.md) once `deploy/session.sh aws` and `deploy/session.sh azure` complete.

---

## What It Demonstrates

- **Separate cloud runs, shared showcase:** Each cloud has its own Terraform root (`aws/`, `azure/`) with no shared state and runs in its own isolated deploy → test → evidence → destroy session (`deploy/session.sh aws`, then `deploy/session.sh azure`).
- **Deploy and test separation:** `deploy/` only provisions infrastructure and applies manifests without asserting anything. `tests/` only reads the cluster and drives workload changes via `kubectl` against any kubeconfig context.
- **Portable, hardened manifests:** One set of YAML manifests runs unchanged on both clouds: `RollingUpdate` (`maxUnavailable: 0`, `maxSurge: 1`), readiness/liveness probes, `preStop` sleep (`5s`), `topologySpreadConstraints` across nodes, `PodDisruptionBudget` (`minAvailable: 1`), `restricted` Pod Security Standard, and a plain `type: LoadBalancer` Service.
- **Ten real failure/resilience checks:** Readiness, pod placement, LB provisioning, external HTTP traffic, in-cluster DNS, zero-downtime rolling update, stalled bad release, rollback, node drain, and admission rejection of a privileged root pod.
- **Guarded teardown:** Every exit (including failures and `Ctrl-C`) deletes the workload namespace first to remove the cloud load balancer, runs `terraform destroy`, removes the temporary kubeconfig, and audits the cloud account for leftover resources.

---

## How a Session Works

Each cloud runs independently via `deploy/session.sh <cloud>`:

| Phase | What happens |
| --- | --- |
| Preflight | Checks tools (`terraform`, `kubectl`, `jq`, `curl`, `aws`/`az`), cloud login, Azure provider registration, and confirms budget alert + typed `apply <cloud>` |
| Create | `terraform apply`, then `deploy/get-kubeconfig.sh` writes an isolated `.kube/<cloud>.config` and waits for the API |
| Deploy | `deploy/apply.sh <context> v1` creates the `lab` namespace, `echo` Deployment, PDB, and `LoadBalancer` Service |
| Test | `tests/run-tests.sh <context> tests/results/<cloud>` executes all 10 cases and writes per-case logs + `results.json` |
| Evidence | Saves `nodes.txt`, `pods.txt`, `service.txt`, `deployment.txt`, `rollout-history.txt`, `events.txt`, `session.json`, and `summary.md` before teardown |
| Teardown | `tests/teardown.sh <cloud>` deletes the namespace (removing the LB), runs `terraform destroy`, deletes `.kube/<cloud>.config`, and runs `tests/audit-leftovers.sh` |

A hard time limit (`MAX_SESSION_SECONDS`, default 90 minutes) skips testing and starts teardown if exceeded. The session exits non-zero if any test fails or the leftover audit finds anything.

---

## The Test Cases

| # | Case | Pass rule |
| --- | --- | --- |
| 1 | Cluster ready | 2 nodes `Ready` and all `kube-system` pods ready |
| 2 | First rollout | `v1` rolls out with 1 pod on each node |
| 3 | Load balancer | Service gets an external address; records address kind (`dns-name` vs `ip`) and cloud LB type |
| 4 | Traffic from outside | 20 of 20 HTTP requests through the LB return `200` and `v1` |
| 5 | Cluster DNS | A restricted pod inside the cluster resolves and fetches `echo.lab.svc.cluster.local` (`v1`) |
| 6 | Rolling update | Updates `v1` → `v2` (rev 2) under a 200 ms request loop with `0` failed requests |
| 7 | Bad release | Sets a nonexistent image tag (rev 3); rollout stalls while `v2` pods keep serving with `0` failed requests |
| 8 | Rollback | `kubectl rollout undo` reverts the failed release (rev 3) back to `v2` (rev 2, the last good version) |
| 9 | Node drain | Drains 1 node while requests flow: `0` failed requests, `echo` stays up, pods rebalance after uncordon |
| 10 | Insecure pod | A privileged root pod (`privileged: true`, `runAsUser: 0`) is rejected by the namespace `PodSecurity` (`restricted`) rules |

> **Why Case 8 brings `v2` back (not `v1`):** The revision sequence across the test suite is `rev 1: v1` (initial deploy) → `rev 2: v2` (Case 6 rolling update) → `rev 3: nonexistent image` (Case 7 bad release). Case 8 runs `kubectl rollout undo` right after Case 7, so it rolls back the broken revision 3 to the last healthy revision (`v2`).

Stretch cases (not built): AWS Load Balancer Controller (ALB/NLB), HorizontalPodAutoscaler, and NetworkPolicy enforcement tests.

---

## Artifacts and Logs Saved Per Session

Running `deploy/session.sh aws` and `deploy/session.sh azure` writes separated, committable artifacts to `tests/results/<cloud>/`:

- `session-log.md` — timestamped log of deploy, test run, and teardown/audit
- `session.json` — cluster creation, kubeconfig/API wait, `v1` deploy, and total session timings
- `results.json` — machine-readable pass/fail, durations, and observations for all 10 cases
- `summary.md` — Markdown summary table generated from `session.json` and `results.json`
- `01-cluster-ready.txt` .. `10-insecure-pod-rejected.txt` — raw output and `OBS` lines for each test case
- `nodes.txt`, `pods.txt`, `service.txt`, `deployment.txt`, `rollout-history.txt`, `events.txt` — cluster state snapshots captured right before teardown (with your public `/32` IP redacted from `service.txt` and `events.txt`)

---

## Layout

| Path | Purpose |
| --- | --- |
| `aws/`, `azure/` | Separate Terraform roots with no shared state |
| `deploy/` | `session.sh`, `get-kubeconfig.sh`, `apply.sh`, and `k8s/` manifests |
| `tests/` | `run-tests.sh`, `config.env`, `lib.sh`, `cases/`, `fixtures/`, `teardown.sh`, `audit-leftovers.sh`, and `results/` |
| `ci/` | Static-check GitHub Actions workflow (`k8s-aws-azure-static.yml`) |
| `docs/aws-vs-azure.md` | Detailed side-by-side measured results sheet |

---

## Security and Secret Boundaries

- No secret variables: authentication relies on `aws` / `az` CLI sessions. Never commit keys, tokens, account IDs, or subscription IDs.
- Both cluster APIs and `loadBalancerSourceRanges` restrict access to your current public IP (`/32`), and `session.sh` redacts that IP from saved `service.txt` / `events.txt` artifacts.
- Temporary kubeconfigs are written to `.kube/<cloud>.config` (git-ignored, mode `600`) and deleted at teardown; `~/.kube/config` is untouched.
- Workloads comply with the Kubernetes `restricted` Pod Security Standard (`runAsNonRoot`, numeric UID/GID `65532`, `readOnlyRootFilesystem: true`, `allowPrivilegeEscalation: false`, `capabilities.drop: [ALL]`, `RuntimeDefault` seccomp, `automountServiceAccountToken: false`).
- Remote encrypted state backends are provided in `aws/backend.tf.example` and `azure/backend.tf.example`.

---

## Before Any Apply

1. Choose one region per cloud and confirm node size availability (`t3.medium` on AWS, `Standard_D2s_v5` on Azure).
2. Pick a Kubernetes minor version (`K8S_VERSION`) in standard support on both EKS and AKS today.
3. Create a budget alert (~$10) on each cloud.
4. On Azure, register resource providers if not already registered:
   ```bash
   az provider register --namespace Microsoft.ContainerService
   az provider register --namespace Microsoft.Network
   az provider register --namespace Microsoft.Compute
   ```
5. Ensure `terraform`, `kubectl`, `jq`, `curl`, and `aws` / `az` CLI are installed and authenticated.
6. Copy `backend.tf.example` to `backend.tf` in each root (or pass `-backend=false` / `-backend-config=...` via `TF_INIT_ARGS` for local-state lab runs).

---

## Running a Session

Run each cloud separately from Git Bash / Linux / macOS:

```bash
export REGION=<region>
export K8S_VERSION=<minor, for example 1.34>
# optional: AWS_NODE_TYPE, AZURE_NODE_SIZE, TF_INIT_ARGS="-backend=false"
./deploy/session.sh aws
./deploy/session.sh azure
```

To test an existing cluster without provisioning, point `KUBECONFIG` at it and run `./tests/run-tests.sh <context> <folder>`. If a session script is interrupted, run `./tests/teardown.sh <cloud>` from the same machine and inspect the audit output.

---

## What I Would Add in Production

Ingress with TLS and cert-manager/ACM, GitOps delivery instead of `kubectl apply`, private cluster endpoints with bastion/VPN access, NAT/egress control, Cluster Autoscaler or Karpenter, private container registries with image signing/scanning, IRSA / EKS Pod Identity and Azure Workload Identity instead of broad node IAM roles, NetworkPolicies, and Prometheus/Loki observability.

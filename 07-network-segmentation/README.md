# Network Segmentation and Reachability

A hands-on multi-cloud lab that builds an identical three-tier network (`web`, `app`, `db`) on **AWS** and **Azure**, proves every allow and deny path with an automated 17-row TCP matrix, and runs three controlled fault-injection drills—breaking the network out-of-band, diagnosing the root cause with each cloud's native analyzer, checking Terraform drift, and restoring everything to green before teardown.

## What it demonstrates

- **Strict tier isolation:** `web` reaches `app` (`8080`), `app` reaches `db` (`5432`), and `web` cannot reach `db` directly. Private tiers cannot initiate connections back to `web` or sideways to each other.
- **No accidental internet egress:** `app` and `db` have no route or outbound path to the internet by network design—not merely because nothing is listening.
- **Silent drop vs. closed port (`timeout` vs. `refused`):** A blocked packet is dropped silently (`timeout`); an allowed packet hitting a closed port returns `refused`. Every deny row in the matrix has a matching allow control to the same destination and port, so a dead service can never masquerade as a firewall rule.
- **Out-of-band drift & native diagnosis:** Three drills simulate common real-world mistakes (a quick-fix rule, a lower-layer NACL/route break, and an accidental public IP), prove the matrix catches each one, pinpoint it with AWS Reachability Analyzer or Azure Network Watcher, and restore the baseline cleanly.

Out of scope on purpose: NAT gateways, managed firewalls, VPNs, peering, private endpoints, DNS, and load balancers. Each host runs a minimal Python HTTP listener via `cloud-init` with zero package installs, since private tiers have no internet access.


## Tooling

A TCP probe tells you *whether* a packet arrived (`open`, `refused`, or `timeout`), but not *which rule, NACL, or route* allowed or dropped it. To bridge data-plane symptoms and control-plane root causes, this lab pairs active probes with each cloud's native network diagnostics:

### AWS VPC Reachability Analyzer
- **What it is:** A static, configuration-analysis service in Amazon VPC (`create-network-insights-path` + `start-network-insights-analysis`). Rather than sending live packets over the wire, it models the AWS network graph from source to destination—evaluating ENIs, Security Groups, stateless Network ACLs, route tables, and Internet Gateways—and outputs `NetworkPathFound` (`true`/`false`), the ordered hop-by-hop component path (`ForwardPathComponents` / `ReturnPathComponents`), and machine-readable `ExplanationCode`s (such as `SUBNET_ACL_RESTRICTION`) pinpointing the exact resource and rule responsible.
- **How we use it here:** During each drill's `diagnose` step, we create a temporary path, run an analysis, record the JSON into `tests/results/aws/diag-<drill>.txt`, and immediately delete the path and analysis before returning:
  - **Drill A (`quick-fix`):** `web_eni -> db_eni` on TCP `5432` confirms `NetworkPathFound: true` because of the injected SG rule.
  - **Drill B (`one-layer-down`):** `app_eni -> db_eni` on TCP `5432` proves Reachability Analyzer catches asymmetric stateless NACL drops (`NetworkPathFound: false`, `SUBNET_ACL_RESTRICTION` on default egress deny `32767`).
  - **Drill C (`exposure`):** `igw -> db_eni` on TCP `5432` with `--source-ip <your /32>` confirms an internet-exposed path exists (`NetworkPathFound: true`).
  - *(Running `REACHABILITY_ANALYZER=off` skips the $0.10/analysis calls and falls back to free `describe-security-group-rules` / `describe-network-acls` inspection.)*

### Azure Network Watcher (`test-ip-flow` & `show-next-hop`)
- **What it is:** A regional Azure network diagnostic service whose control-plane tools evaluate a VM's effective configuration without requiring any guest OS agent (`NetworkWatcherAgentLinux` is not needed for these two checks):
  - **IP Flow Verify (`az network watcher test-ip-flow`):** Takes a 5-tuple (VM, direction, protocol, local IP:port, remote IP:port) and evaluates all effective NSG rules (both subnet-level and NIC-level) to report `access` (`Allow` or `Deny`) and `ruleName` (the exact winning rule).
  - **Next Hop (`az network watcher show-next-hop`):** Resolves effective routing for a packet leaving a VM from a source IP to a destination IP (across Azure system routes, User-Defined Routes, and BGP) and reports `nextHopType` (such as `VirtualNetwork`, `Internet`, or `None`) and `routeTableId`.
- **How we use it here:** Azure separates firewall decisions from routing decisions, so each drill uses the matching Network Watcher tool:
  - **Drill A (`quick-fix`) & Drill C (`exposure`):** `test-ip-flow` tests inbound TCP `5432` to `db` (from `web`'s private IP in Drill A, and from your public `/32` in Drill C) and confirms `Allow` via the drill's priority-90 NSG rule.
  - **Drill B (`one-layer-down`):** `show-next-hop` from `app` to `db` confirms `nextHopType: None` from `app`'s UDR table—proving a routing blackhole rather than an NSG deny—paired with `az network route-table route show` to confirm the `drill-no-db` route.

### Supporting runner tools
- **AWS & Azure CLIs (`aws`, `az`):** Inject the out-of-band console-style faults in `drills/`, enforce `tests/checks/public-addresses.sh` (proving only `web` holds a public IP), and power `tests/audit-leftovers.sh` after `terraform destroy` so no orphaned resources or Elastic/Public IPs remain.
- **TCP reachability probes (`nc` / `/dev/tcp` via SSH):** Execute the 17-row matrix from `runner`, `web`, `app`, and `db` (jumping through `web` over SSH for private tiers) so every rule and route change is verified by real end-to-end packet behavior, not just control-plane state.


## How network segmentation works on AWS vs. Azure

Both clouds build segmented networks around the same three layers—**placement & routing**, **stateful filtering**, and **stateless/override controls**—but their **default behaviors are opposites**, which shapes how you lock down a 3-tier topology:

```text
  [ Operator /32 ]
         │  TCP 80, 22
         ▼
  ┌──────────────┐   TCP 8080, 22    ┌──────────────┐   TCP 5432      ┌──────────────┐
  │  web (.10)   │ ────────────────▶ │  app (.10)   │ ──────────────▶ │  db (.10)    │
  │  public IP   │                   │  no pub IP   │                 │  no pub IP   │
  └──────────────┘                   └──────────────┘                 └──────────────┘
         │                                  ▲                                ▲
         │         TCP 22 (admin jump)      │                                │
         └──────────────────────────────────┴────────────────────────────────┘
         │
         ▼  TCP 443 (web only)
    [ Internet ]       (app & db have NO internet route / NO outbound internet)
```

### 1. Subnet placement & internet egress
- **AWS:** A subnet is private if its **route table** has no route to an Internet Gateway (`igw`). Here, `web` uses a public route table (`0.0.0.0/0 -> igw`), while `app` and `db` each use a private route table containing only the VPC `local` route.
- **Azure:** Every VNet gets a system default `0.0.0.0/0 -> Internet` route automatically, and traditionally Azure provided implicit outbound SNAT even without a public IP. To lock down `app` and `db` cleanly, this lab sets `default_outbound_access_enabled = false` on both subnets **and** adds an explicit `DenyInternetOutbound` NSG rule (`priority 4000`).

### 2. Default intra-network traffic (Deny-by-default vs. Allow-by-default)
- **AWS Security Groups** deny all inbound traffic by default until an explicit allow rule is added, and rules can reference **another Security Group ID** directly (e.g., `db` allows `5432` from `app`'s SG, not just a CIDR).
- **Azure NSGs** include a built-in `AllowVnetInBound` rule (`priority 65000`) that lets **every subnet in the VNet talk to every other subnet** by default. To truly segment `web`, `app`, and `db`, each subnet NSG adds an explicit `DenyVnetInbound` rule at `priority 4000`, with allow rules placed above it (`100` and `110`).

### 3. Stateful vs. stateless layers and routing overrides
- **AWS** has two filtering layers: stateful **Security Groups** (if inbound is allowed, return traffic is automatically allowed) and stateless **Network ACLs** at the subnet boundary (inbound and outbound ephemeral return ports must both be allowed explicitly).
- **Azure** has **no stateless NACL layer**—NSGs are stateful. Instead, lower-layer breaks typically happen in **User-Defined Routes (UDRs)** attached to a subnet (e.g. a route with `nextHopType = None` blackholing traffic even when NSGs allow it).


## Design

| Tier | AWS (`10.40.0.0/16`) | Azure (`10.41.0.0/16`) | Host IP | Listening ports | Public IP |
| --- | --- | --- | --- | --- | --- |
| `web` | `10.40.0.0/24` | `10.41.0.0/24` | `.10` | `22`, `80` | Yes |
| `app` | `10.40.1.0/24` | `10.41.1.0/24` | `.10` | `22`, `8080` | No |
| `db` | `10.40.2.0/24` | `10.41.2.0/24` | `.10` | `22`, `5432` | No |

Allowed paths: `runner/32` → `web` (`80`, `22`); `web` → `app` (`8080`, `22`); `web` → `db` (`22`); `app` → `db` (`5432`); `web` → `internet` (`443`). Everything else is denied.

| Aspect | AWS implementation | Azure implementation |
| --- | --- | --- |
| **Intra-network default** | SG denies all inbound unless explicitly allowed | NSG adds `DenyVnetInbound` (priority `4000`) to override `AllowVnetInBound` (`65000`) |
| **Rule attachment** | One SG per tier; `app` and `db` reference source SG IDs | One NSG per subnet; allow rules at `100` and `110` |
| **Internet blocking** | Private route tables (`app`, `db`) have only `local` route | `default_outbound_access_enabled = false` + `DenyInternetOutbound` at `4000` |
| **Routing tables** | Public RT (`0.0.0.0/0 -> igw`) + separate private RTs for `app` and `db` | Empty UDR table attached to `app` subnet (Drill B adds a `None` route) |
| **Diagnosis** | VPC Reachability Analyzer + rule/NACL inspection | Network Watcher `test-ip-flow` + `show-next-hop` |


## The verification matrix

`tests/matrix.csv` defines **17 probes** executed via `tests/probe.sh` (`nc -z -v -w 3`, falling back to `timeout 3` + `/dev/tcp`). Each probe prints one classification: `open`, `refused`, `timeout`, or `other`.

- An **allow** row passes only on `open`.
- A **deny** row passes only on `timeout`. A `refused` result on a deny row fails the test because it proves packets reached the host instead of being dropped by the network.
- Every deny row is paired with an allow row targeting the same host and port from another source, proving the listener is alive.

| # | From | To | Port | Expect | What it proves |
| --- | --- | --- | --- | --- | --- |
| 1 | `runner` | `web` | 80 | `open` | Front door works from operator `/32` |
| 2 | `runner` | `web` | 22 | `open` | Admin SSH works from operator `/32` |
| 3 | `runner` | `web` | 5432 | `timeout` | Unlisted port is blocked externally |
| 4 | `web` | `app` | 8080 | `open` | Web tier reaches app tier |
| 5 | `web` | `app` | 22 | `open` | SSH jump path to app host |
| 6 | `web` | `db` | 5432 | `timeout` | **Segmentation:** web cannot bypass app to reach db |
| 7 | `web` | `db` | 22 | `open` | SSH jump path to db host |
| 8 | `app` | `db` | 5432 | `open` | App reaches db (paired control for row 6) |
| 9 | `app` | `db` | 22 | `timeout` | No lateral SSH between private tiers |
| 10 | `app` | `web` | 80 | `timeout` | App cannot initiate connections back to web |
| 11 | `app` | `web` | 22 | `timeout` | App cannot SSH back to web |
| 12 | `db` | `app` | 8080 | `timeout` | Db cannot initiate connections back to app (control: row 4) |
| 13 | `db` | `web` | 80 | `timeout` | Db cannot initiate connections back to web |
| 14 | `db` | `web` | 22 | `timeout` | Db cannot SSH back to web |
| 15 | `web` | `internet` | 443 | `open` | Public tier has egress (`1.1.1.1`, no DNS) |
| 16 | `app` | `internet` | 443 | `timeout` | App tier has no internet egress |
| 17 | `db` | `internet` | 443 | `timeout` | Data tier has no internet egress (control: row 15) |

In addition to the 17 rows, `tests/checks/public-addresses.sh` queries the cloud API directly and fails if more than one public IP exists in the lab or if it is not attached to `web`.


## Fault-injection drills: break, observe, diagnose, fix

Every drill follows the same loop in `session.sh`: **break out-of-band → run matrix (must match `drills/expected/<drill>-<cloud>.txt` exactly) → check Terraform drift → run cloud diagnostics → restore → re-run matrix to 17/17 green**.

### Drill A — `quick-fix` (Over-permissive firewall rule)
- **What gets broken:** Simulates an engineer adding a "temporary" rule so `web` can query `db` directly on `5432`.
  - *AWS:* `authorize-security-group-ingress` adds TCP `5432` from `web` SG on `db` SG (description `net-lab-drill-quick-fix`).
  - *Azure:* `az network nsg rule create` adds `AllowWebToDb-drill` at priority `90` on `db` NSG (beating `DenyVnetInbound` at `4000`).
- **How it is observed:** Matrix row **6 (`web -> db:5432`) flips from `timeout` to `open`** (`6:open`). All other 16 rows and `public-addresses` remain unchanged.
- **How it is diagnosed:**
  - *AWS:* Reachability Analyzer (`web_eni -> db_eni:5432`) reports `NetworkPathFound: true`; rule inspection names `net-lab-drill-quick-fix`.
  - *Azure:* `az network watcher test-ip-flow` inbound to `db` on `5432` from `web` returns `Allow` naming `AllowWebToDb-drill`.
- **How it is fixed:** `restore` revokes the SG rule by description (AWS) or deletes `AllowWebToDb-drill` (Azure), then polls `web -> db:5432` until it returns `timeout` and re-runs the full matrix.

### Drill B — `one-layer-down` (Rules look right, lower layer breaks traffic)
- **What gets broken:** All SGs/NSGs remain untouched, but a lower network layer silently drops `app -> db:5432`.
  - *AWS (stateless NACL return-traffic trap):* Creates a custom Network ACL on `db` subnet allowing ingress `22` from `web` and `5432` from `app`, and egress `1024-65535` **only to `web`**. Ephemeral return packets from `db` to `app` hit the implicit NACL deny. SSH from `web` keeps working.
  - *Azure (routing blackhole trap):* Adds UDR `drill-no-db` on `app`'s route table sending `db` subnet CIDR to `nextHopType = None`.
- **How it is observed:** Matrix row **8 (`app -> db:5432`) flips from `open` to `timeout`** (`8:timeout`), while row 7 (`web -> db:22`) stays `open`.
- **How it is diagnosed:**
  - *AWS:* Reachability Analyzer (`app_eni -> db_eni:5432`) returns `NetworkPathFound: false` with `ExplanationCode: SUBNET_ACL_RESTRICTION` on egress rule `32767` (`deny 0.0.0.0/0`), and NACL inspection confirms no outbound allow covers `app`'s CIDR.
  - *Azure:* `az network watcher show-next-hop` (`app -> db`) returns `nextHopType: None` on `app`'s route table, and `az network route-table route show` confirms `drill-no-db`.
- **How it is fixed:** Re-associates `db` subnet with the VPC's default NACL and deletes the custom NACL (AWS), or deletes route `drill-no-db` (Azure), then polls `app -> db:5432` until `open` and re-runs the full matrix.

### Drill C — `exposure` (Accidental public IP on the data tier)
- **What gets broken:** Attaches a public IP directly to `db` and opens TCP `5432` to the operator's `/32`.
  - *AWS:* Allocates and associates an Elastic IP to `db`, adds `0.0.0.0/0 -> igw` to `db`'s private route table, and allows `5432` from `$MY_IP/32` on `db` SG (`net-lab-drill-exposure`).
  - *Azure:* Creates and attaches a Standard Public IP (`pip-net-lab-drill-exposure`) to `db`'s NIC and adds `AllowMyIpToDb-drill` at priority `90`. No route change is needed because Azure's system internet route already exists.
- **How it is observed:**
  - `wait_outside` confirms `<db_public_ip>:5432` answers `open` from the internet, and `public-addresses` fails (`public-addresses:fail`).
  - **Key cloud difference:** On **AWS**, adding the Elastic IP + IGW route gives `db` internet egress too, so **row 17 (`db -> internet:443`) also flips to `open`** (`17:open`). On **Azure**, `DenyInternetOutbound` at `4000` still blocks outbound traffic from `db`, so **row 17 stays `timeout`**.
- **How it is diagnosed:**
  - *AWS:* Reachability Analyzer (`igw -> db_eni:5432`, `--source-ip $MY_IP`) returns `NetworkPathFound: true`, outside probe returns `open`, and SG inspection names `net-lab-drill-exposure`.
  - *Azure:* `az network watcher test-ip-flow` inbound from `$MY_IP` to `db:5432` returns `Allow` naming `AllowMyIpToDb-drill`, and the outside probe returns `open`.
- **How it is fixed:** Revokes the SG/NSG rule, removes the `0.0.0.0/0` route (AWS) or disassociates the NIC public IP (Azure), releases/deletes the public IP, waits for restoration (`db -> internet:443` `timeout` on AWS), and re-runs the full matrix.


## Measured results (AWS live session)

Recorded from a full live session in `us-east-1` (`session_id: s12022141`, Reachability Analyzer `on`) — raw artifacts in [tests/results/aws/](tests/results/aws/):

- **Session summary ([session.json](tests/results/aws/session.json)):** `failures: 0` | `terraform apply`: `45s` | baseline green: `91s` (single 17-row matrix pass: `81s`) | total session incl. teardown: `1,095s` (~18 min).
- **Baseline ([matrix-baseline.csv](tests/results/aws/matrix-baseline.csv)):** `17/17` rows passed, `public-addresses` passed (`1` public IP, on `web`).
- **Drill A (`quick-fix`):** Caught `6:open` (`diff-drill-quick-fix.txt` empty). Reachability Analyzer reported `NetworkPathFound: true` ([diag-quick-fix.txt](tests/results/aws/diag-quick-fix.txt)). `terraform plan -detailed-exitcode` returned **`0`** (standalone `aws_vpc_security_group_ingress_rule` resources do not detect out-of-band rules added directly to the SG). Restored to `17/17` green.
- **Drill B (`one-layer-down`):** Caught `8:timeout` (`diff-drill-one-layer-down.txt` empty). Reachability Analyzer reported `NetworkPathFound: false` with `ExplanationCode: "SUBNET_ACL_RESTRICTION"` on egress rule `32767` ([diag-one-layer-down.txt](tests/results/aws/diag-one-layer-down.txt)), proving it models stateless NACL return paths. `terraform plan -detailed-exitcode` returned **`0`** (NACL association is outside Terraform). Restored to `17/17` green.
- **Drill C (`exposure`):** Caught `17:open` and `public-addresses:fail`. Reachability Analyzer (`igw -> db_eni:5432`, `--source-ip`) reported `NetworkPathFound: true` ([diag-exposure.txt](tests/results/aws/diag-exposure.txt)). `terraform plan -detailed-exitcode` returned **`2`** ([tfplan-drift-exposure.txt](tests/results/aws/tfplan-drift-exposure.txt)), flagging `aws_instance.host["db"]` for replacement because `associate_public_ip_address` drifted from `false` to `true`. Restored to `17/17` green.
- **Teardown & audit ([session-log.md](tests/results/aws/session-log.md)):** All 27 Terraform resources destroyed cleanly; `audit-leftovers.sh` exited `0` (`Audit clean: nothing tagged project=net-lab remains.`).

*(Azure live session results will be added here and in [docs/aws-vs-azure.md](docs/aws-vs-azure.md) once run.)*


## How a session works

| Phase | What happens |
| --- | --- |
| **Preflight** | Checks tools (`terraform`, `ssh`, `ssh-keygen`, `jq`, `curl`, `nc` or `timeout`, `aws`/`az`), generates an ephemeral ed25519 key in `tests/.session/` (unless `SSH_KEY` is set), and checks cloud auth / Azure resource providers. |
| **Guardrails** | Confirms your budget alert, detects your public `/32`, runs `terraform plan`, and requires typing `apply <cloud>`. |
| **Create** | `terraform apply`, saves outputs to `tests/.session/<cloud>.hosts`, waits for SSH (through `web` for `app`/`db`) and `cloud-init`. |
| **Baseline** | Polls the 17-row matrix + `public-addresses` until green (up to 5 minutes). Skips drills if baseline fails. |
| **Drills** | Runs `quick-fix`, `one-layer-down`, and `exposure` in sequence, saving `matrix-*`, `diff-drill-*`, `diag-*`, and `tfplan-drift-*`. |
| **Teardown** | Runs on every exit (`EXIT`/`INT`/`TERM` trap): restores every drill, runs `terraform destroy`, deletes local `.session` files and ephemeral SSH keys, and runs `audit-leftovers.sh`. |

Hard limit: 60 minutes, after which remaining drills are skipped and teardown starts.


## Layout

| Path | Purpose |
| --- | --- |
| `aws/`, `azure/` | Isolated Terraform roots with no shared state. Outputs carry every ID the drills need. |
| `common/cloud-init.yaml.tftpl` | Shared bootstrap: minimal Python HTTP listener `systemd` unit on the tier port; zero packages installed. |
| `session.sh` | End-to-end session orchestrator for one cloud at a time. |
| `tests/` | `matrix.csv`, `probe.sh`, `run-matrix.sh`, `checks/public-addresses.sh`, `lib.sh`, `teardown.sh`, `audit-leftovers.sh`, and `results/<cloud>/`. |
| `drills/` | `quick-fix-<cloud>.sh`, `one-layer-down-<cloud>.sh`, `exposure-<cloud>.sh` (`break`, `diagnose`, `restore`), plus `expected/`. |
| `docs/aws-vs-azure.md` | Side-by-side measured AWS vs. Azure comparison table. |
| `ci/` | Static-check GitHub Actions workflow (`shellcheck`, matrix CSV validation, drill contract checks, `terraform fmt`/`validate`). |


## Security and secret boundaries

- No secret variables: authentication relies solely on your active `aws` / `az` CLI login.
- SSH is key-only using a disposable per-session ed25519 key generated in `tests/.session/` and deleted on teardown (unless `SSH_KEY` is explicitly set).
- Ports `22` and `80` on `web` are restricted to your current public IP (`/32`)—never `0.0.0.0/0`, not even during drills.
- On AWS, IMDSv2 (`http_tokens = "required"`) is enforced and root EBS volumes are encrypted.
- Remote encrypted state backends (`backend.tf.example` in each root) keep state off disk/git.
- Everything is tagged `project=net-lab` + `session=<id>` for automated leftover auditing.


## Running a session

### Prerequisites
1. Choose one region per cloud and verify `t3.micro` (AWS) / `Standard_B2ats_v2` (Azure) availability.
2. Create a ~$5 budget alert on each cloud.
3. On Azure, register `Microsoft.Network` and `Microsoft.Compute`.
4. Copy `backend.tf.example` → `backend.tf` in `aws/` and `azure/` pointing to your state bucket / storage account.
5. Ensure `terraform`, `ssh`, `ssh-keygen`, `jq`, `curl`, `bash`, and `nc` (or `timeout` for `/dev/tcp` fallback) are installed, and log in with `aws` / `az`.

### Commands
```bash
export REGION=<region>
# optional: export SSH_KEY=~/.ssh/<key> TF_INIT_ARGS="-backend-config=..."
# optional: export REACHABILITY_ANALYZER=off   # AWS only: skips the 3 paid Reachability Analyzer runs ($0.10 each)
./session.sh aws        # run one cloud at a time
./session.sh azure
```

Results are written to `tests/results/<cloud>/`. If a session is interrupted, run `./tests/teardown.sh <cloud>` from the same machine and verify `audit-leftovers.sh` prints clean.


## Cost

| Item | AWS | Azure |
| --- | --- | --- |
| 3 small VMs | `t3.micro`, ~$0.0104/h each | `Standard_B2ats_v2`, ~$0.0094/h each (verify region) |
| 1 public IPv4 (`web` only) | $0.005/h | Standard public IP (verify hourly rate) |
| Disks | 8 GB `gp3` each (~$0.001/h each) | Default Ubuntu OS disk (~30 GB each, `Standard_LRS`) |
| Diagnosis tool | Reachability Analyzer ($0.10/analysis, 3 per session) | Network Watcher (1,000 free checks/month) |
| NAT / Firewall / VPN / LB | None | None |

| Cloud | Estimate (45 min session) | Actual |
| --- | --- | --- |
| **AWS** | ~$0.35 (~$0.05 with `REACHABILITY_ANALYZER=off`) | Pending next-day billing check (18 min actual runtime) |
| **Azure** | ~$0.05 (unverified) | Pending live run |

---

## What I would add in production

- **Flow logs on both clouds** to capture rejected traffic records (AWS VPC Flow Logs to CloudWatch/S3; Azure VNet Flow Logs, since new NSG flow logs are deprecated ahead of their September 30, 2027 retirement).
- **Network policy as code** checked in CI on every PR.
- **Scheduled synthetic reachability checks** running continuously against live environments.
- **Controlled outbound egress** (NAT Gateway or egress firewall) rather than zero egress, so private workloads can pull patches and OS updates securely.

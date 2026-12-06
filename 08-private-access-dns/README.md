# Private Access and DNS

A short-lived lab about one idea: a private network can reach a cloud service without the internet, and **DNS decides whether it takes that private path**. A host with no route to the internet reads from cloud storage on AWS and on Azure, and the checks prove which names resolve to private addresses, which calls work, and which fail and why. Then three deliberate breaks show how each failure looks. Each cloud is run separately and takes about 30 to 40 minutes.

## What it demonstrates

- A private host (no public IP, no route to the internet, no NAT) reaches a cloud service. AWS: S3 through a **gateway endpoint** and STS through an **interface endpoint**. Azure: Blob storage through a **private endpoint** and a **private DNS zone**.
- The same service name resolves to a **private** address inside the network and a **public** address outside it. Three vantage points prove it: the private host, a public jump host in the same network, and your own machine.
- Two private-path mechanisms that behave differently. A gateway endpoint works by route, so the name still resolves to a public address. An interface or private endpoint works by DNS, so the name resolves to a private address.
- Two kinds of failure that look alike and are not: **unreachable** (a timeout, the network's fault) and **denied** (a 403, the identity's fault).
- Three drills, each caught by exactly the expected checks and diagnosed from the cloud's own describe commands.
- A teardown that restores every drill first, destroys, then audits for leftovers.

## How a session works

| Phase | What happens |
| --- | --- |
| Preflight | Tools, login and settings are checked. You confirm a budget alert and type `apply <cloud>` |
| Create | `terraform apply`, then the outputs and a hosts file are saved. SSH and cloud-init are awaited on both hosts |
| Seed (Azure) | The jump host writes two test blobs through the private endpoint |
| Baseline | All checks must pass. The script retries for up to 10 minutes while roles and DNS settle |
| Drills | For each of the three: break, run all checks, compare with the expected set, diagnose, restore, run all checks again |
| Teardown | Restore every drill, `terraform destroy`, audit for leftovers. It runs on every exit |

## The checks

`tests/checks.csv` holds one row per check: where it runs, which probe, and the expected outcome class. The outcome classes are `private`, `public` and `nodns` for DNS, and `ok`, `timeout`, `denied`, `wrong`, `refused`, `notoken` and `other` for calls.

| # | From | Probe | Expect | What it proves |
| --- | --- | --- | --- | --- |
| 1 | private host | dns-private-service | private | Inside the network the service name resolves to a private address |
| 2 | jump host | dns-private-service | private | The answer follows the network, not the host |
| 3 | your machine | dns-private-service | public | Outside the network the same name resolves publicly |
| 4 | private host | service-call | ok | The service answers although there is no internet route |
| 5 | private host | data-read | ok | The identity reads what it is allowed to read |
| 6 | private host | data-denied | denied | Reachable but not authorized is a different failure from unreachable |
| 7 | private host | dns-gateway | public | AWS only. A gateway endpoint works by route, so the name stays public |
| 8 | private host | unlisted-service | timeout | A service with no private path is unreachable |
| 9 | private host | egress | timeout | The private host has no way to the internet |
| 10 | jump host | egress | open | Control: the public host does have internet |
| 11 | your machine | anon-access | denied | The data is not public |

The AWS probes call STS, S3 and SQS with the AWS CLI on the private host (Amazon Linux 2023 includes it, and `service-call` sets `AWS_STS_REGIONAL_ENDPOINTS=regional` so `us-east-1` uses the regional interface endpoint). The Azure probes use the host's managed identity token and `curl` against the Blob REST API. Probes only look. They never change anything.

## The drills

Each drill breaks the network from the cloud CLI, like a person clicking in the console, so Terraform does not know. A drill counts only if the failing checks match the expected list in `drills/expected/` exactly, class included.

| Drill | AWS | Azure |
| --- | --- | --- |
| A, dns-off: the name stops pointing at the endpoint | Private DNS is switched off on the interface endpoint. Rows 1 and 2 turn `public`, row 4 times out | The private DNS zone is unlinked from the virtual network. Rows 1 and 2 turn `public`, rows 4, 5 and 6 time out |
| B, path-gone: what the name leads to disappears | The S3 gateway endpoint is detached from the route table. DNS is unchanged, rows 5 and 6 time out | The record in the private zone is deleted. The name stops resolving, rows 1, 2, 4, 5 and 6 turn `nodns` |
| C, firewall: DNS is right but the packets are dropped | The endpoint's security group loses its HTTPS rule. Row 4 times out, DNS stays private | An NSG rule on the private subnet denies HTTPS to the endpoint subnet. Rows 4, 5 and 6 time out, DNS stays private |

Diagnosis is free read-only CLI output saved to `diag-<drill>.txt`. The drill script checks that the output names the cause.

## Measured results

### AWS (`us-east-1`, session `s12061717`)

- **Create:** `89s` (24 resources) | **Baseline green (11/11):** `274s` | **Total incl. teardown:** `1353s` (~22.5 min) | **Failures:** `0` | **Audit:** clean
- **Baseline proof ([`checks-baseline.csv`](tests/results/aws/checks-baseline.csv)):** `sts.us-east-1.amazonaws.com` resolved `private` from both `client` and `jump` and `public` from `runner`; `s3.us-east-1.amazonaws.com` stayed `public` on `client` while `data-read` returned `ok` and `data-denied` returned `denied`; `unlisted-service` (SQS) and `egress` both timed out on `client` while `jump` egress was `open`.
- **Drill A (`dns-off`):** [`diag-dns-off.txt`](tests/results/aws/diag-dns-off.txt) recorded `"PrivateDnsEnabled": false` and `sts.us-east-1.amazonaws.com` resolving to public `13.217.79.90`; rows `1:public`, `2:public`, `4:timeout` failed while S3 (`5`, `6`) kept passing.
- **Drill B (`path-gone`):** [`diag-path-gone.txt`](tests/results/aws/diag-path-gone.txt) showed the private route table reduced to `10.50.0.0/16 -> local` with `s3.us-east-1.amazonaws.com` still resolving to public `52.216.24.174`; rows `5:timeout` and `6:timeout` failed while STS (`4`) kept passing.
- **Drill C (`firewall`):** [`diag-firewall.txt`](tests/results/aws/diag-firewall.txt) showed `[]` inbound rules on the endpoint security group while `sts.us-east-1.amazonaws.com` still resolved to private `10.50.1.39`; only row `4:timeout` failed.


## Layout

| Path | Purpose |
| --- | --- |
| `aws/`, `azure/` | Separate Terraform roots with no shared state |
| `session.sh` | One full session on one cloud |
| `deploy/seed-azure.sh` | Runs on the Azure jump host and writes the two test blobs |
| `tests/` | `checks.csv`, `run-checks.sh`, `lib.sh`, `probes/<cloud>/`, `teardown.sh`, `audit-leftovers.sh`, and `results/` for committed evidence |
| `drills/` | `<drill>-<cloud>.sh` with `break`, `diagnose` and `restore`, and `expected/` |
| `docs/aws-vs-azure.md` | Side-by-side measured results, to fill in after real sessions |

## Security and secret boundaries

- There are no secret variables. Do not put a key, token, account ID or subscription ID in the repository, variables, state or screenshots. Authentication is the cloud CLI's own login.
- SSH is key-only, and port 22 on the jump host is open to your current public IP as a `/32` and to nothing else. The private host is reached only through the jump host.
- The private host has no access keys. On AWS it uses an instance role that can read the `allowed/` prefix of one bucket. On Azure it uses a managed identity with the Blob Data Reader role on one container.
- The bucket and the storage account are private: block public access on S3, and on Azure public network access off, account keys off and anonymous access off.
- Use a remote, encrypted state backend (`backend.tf.example` in each root).
- The bucket name and storage account name contain no account or subscription ID.

## Before any apply

1. Choose one region per cloud. Confirm the VM size exists there (`t3.micro` on AWS, `Standard_B2ats_v2` on Azure).
2. Create a budget alert of about $5 on each cloud. The script asks you to confirm.
3. Azure: register the providers `Microsoft.Network`, `Microsoft.Compute` and `Microsoft.Storage`. The script checks.
4. Have `terraform`, `ssh`, `ssh-keygen`, `jq`, `curl`, `python3` and the cloud CLI installed, and be logged in. If `SSH_KEY` is unset, `session.sh` generates an ephemeral key in `tests/.session/` and removes it on teardown.
5. Create the remote state backend and copy `backend.tf.example` to `backend.tf` in each root.

## Running a session

```bash
export REGION=<region>
# optional: export SSH_KEY=~/.ssh/<key> TF_INIT_ARGS="-backend-config=..."
./session.sh aws        # one cloud at a time
./session.sh azure
```

Results go to `tests/results/<cloud>/`: `session.json`, `session-log.md`, `checks-<phase>.csv`, `mismatch-<phase>.txt`, `diff-drill-<name>.txt` and `diag-<name>.txt`. Commit them after the session. If the script is killed, run `tests/teardown.sh <cloud>` from the same machine and read the audit output.

## What I would add in production

Endpoint policies to limit which buckets and accounts the private path may reach, private DNS forwarding for hybrid networks, Private Link service for your own services, flow logs and DNS query logs to prove which path real traffic took, a route-level or firewall egress allow-list instead of no egress at all, and infrastructure tests that run on every change.

# EKS vs AKS: measured results

Fill this in from `tests/results/aws/` and `tests/results/azure/` after a real session on each cloud.
Do not write numbers that a session did not produce. The "Expect" column is a guess to check, not a fact.

| Measure | Expect (verify) | AWS | Azure |
| --- | --- | --- | --- |
| Kubernetes version | Same minor on both | `1.37` (`v1.37.1-eks-91f89a9`) | |
| Node size and OS image | | `t3.medium` x 2, `Amazon Linux 2023.12.20261118` | |
| Control plane price per hour | EKS $0.10, AKS Free $0 | `$0.10` (standard support) | |
| Cluster creation (seconds) | EKS about 10 to 15 min, AKS about 5 min | `667s` (~11m 7s) | |
| Nodes ready (seconds after creation) | | `3s` (system pods `4s`) | |
| First rollout (seconds) | | `2s` (`14s` deploy v1) | |
| Load balancer type from a plain Service | EKS classic, AKS standard SKU | `classic` (Classic ELB) | |
| Address kind and seconds to appear | EKS DNS name, AKS IP | `dns-name` in `2s` | |
| Seconds to first answer through the load balancer | | `11s` | |
| Rolling update: failed requests | 0 | `0` of `21` (`4s`) | |
| Bad release: failed requests | 0 | `0` of `36` | |
| Node drain: failed requests, seconds | 0 | `0` of `34`, `15s` drain (`3s` recovery) | |
| Rollback (seconds) | | `4s` (`rev 4` -> `v2`) | |
| Test cases failed | 0 | `0` (10/10 passed) | |
| Session length (seconds) | | `1797s` total (`978s` before teardown) | |
| Estimated cost | | ~$0.25–$0.30/hr | |
| Actual cost, next day | | Pending Cost Explorer | |

## How you reach the cluster

- **AWS:** `aws eks update-kubeconfig` writes an `exec` credential plugin (`aws eks get-token`) into `.kube/aws.config` using EKS Access Entries (`authentication_mode = "API"`).
- **Azure:** *(Pending session)*

## Surprises

One line each: anything that behaved differently on the two clouds.

-

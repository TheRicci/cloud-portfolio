# AWS vs Azure: private access and DNS, measured results

Fill this in from `tests/results/aws/` and `tests/results/azure/` after a real session on each cloud.
Do not write numbers that a session did not produce. The "Expect" column is a guess to check, not a fact.

| Measure | Expect (verify) | AWS | Azure |
| --- | --- | --- | --- |
| Private path used for storage | AWS gateway endpoint (route), Azure private endpoint (DNS) | Gateway endpoint (`vpce-...`) on private route table | |
| Private path used for an API service | AWS interface endpoint, Azure not used | Interface endpoint (`sts.us-east-1.amazonaws.com`) | |
| Terraform objects needed for the private path | Azure needs more: endpoint, zone, link, zone group | `aws_vpc_endpoint` (2) + SG/rule | |
| Where DNS is wired | AWS: one flag on the endpoint. Azure: zone, link and zone group | `private_dns_enabled = true` on STS endpoint | |
| Storage name resolved from the private host | Private on Azure, public on AWS for S3 | `public` (`52.216.24.174` for S3; `10.50.1.39` for STS) | |
| Storage name resolved from your machine | Public on both | `public` (`sts.us-east-1.amazonaws.com` public) | |
| Time to create the whole environment (seconds) | | `89` | |
| Time for the baseline to turn green (seconds) | Longer on Azure if roles are slow | `274` | |
| Drill A: failing checks and classes | | `1:public`, `2:public`, `4:timeout` | |
| Drill B: failing checks and classes | | `5:timeout`, `6:timeout` | |
| Drill C: failing checks and classes | | `4:timeout` | |
| Time for DNS changes to show (seconds) | | ~30s–274s (included in baseline/drill loops) | |
| Error text for unreachable vs denied | | `timeout` vs `denied` (403) | |
| Session length (seconds) | | `1353` (before teardown: `1105`) | |
| Estimated cost | | | |
| Actual cost, next day | | | |

## What each diagnosis showed

One line per drill and cloud: the command, and the line of its output that named the cause.

## Surprises

One line each: anything that behaved differently on the two clouds.

-

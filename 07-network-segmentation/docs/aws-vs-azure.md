# AWS vs Azure: segmentation and reachability, measured results

Fill this in from `tests/results/aws/` and `tests/results/azure/` after a real session on each cloud.
Do not write numbers that a session did not produce. The "Expect" column is a guess to check, not a fact.

## Matrix and drills

| Measure | Expect (verify) | AWS | Azure |
| --- | --- | --- | --- |
| Baseline green after (seconds) | | 91 | |
| Rows failing in drill A | Row 6 shows open on both | Row 6 (`open`) | |
| Rows failing in drill B | Row 8 shows timeout on both | Row 8 (`timeout`) | |
| Rows and checks failing in drill C | AWS: row 17 and public-addresses. Azure: public-addresses only | Row 17 (`open`) and `public-addresses` (`fail`) | |
| Matrix run time (seconds) | Under 2 minutes | 81 (17 rows) | |
| Time for a rule change to take effect (seconds) | | < 120 (within first poll) | |
| Session length (seconds) | 30 to 40 minutes | 1,095 (~18 min) | |

## The differences the project exists to record

| Difference | What the session showed | AWS | Azure |
| --- | --- | --- | --- |
| Default inside the network | AWS denies until allowed. Azure allows until denied (`AllowVnetInBound`) | Confirmed: baseline denied `web -> db:5432` and all unlisted lateral paths without any explicit deny rules | |
| The stateless layer | The return-traffic trap exists only on AWS. Azure gets the routing trap instead | Confirmed: custom NACL on `db` subnet without egress to `app` broke `app -> db:5432` (`timeout`) while `web -> db:22` stayed `open` | |
| What a public address brings | AWS: egress comes with it (row 17 fails). Azure: `DenyInternetOutbound` still applies | Confirmed: EIP + IGW route opened `db -> internet:443` (`17:open`) | |
| Without the route, is the AWS address useless? | | Not tested separately (Drill C adds EIP + `0.0.0.0/0 -> igw` together; Reachability Analyzer required `igw` route) | n/a |
| Silent drops | Both clouds should answer blocked packets with nothing, so blocks look like timeouts | Confirmed: every blocked path returned `timeout` (zero `refused`) | |
| Does Terraform notice drift? (`terraform plan -detailed-exitcode`) | A: B: C: | A: `0` (standalone SG rule missed), B: `0` (NACL association missed), C: `2` (`aws_instance.host["db"]` replacement due to `associate_public_ip_address` drift) | |

## What each diagnostic tool said

One line per drill and cloud: the command, and the line of its output that named the cause.

| Drill | AWS | Azure |
| --- | --- | --- |
| A | `start-network-insights-analysis` (`web_eni -> db_eni:5432`): `"NetworkPathFound": true`; rule `net-lab-drill-quick-fix` on `db` SG | |
| B (did Reachability Analyzer miss the missing return rule?) | No—it caught it: `"NetworkPathFound": false`, `"ExplanationCode": "SUBNET_ACL_RESTRICTION"` on egress rule `32767` (`deny 0.0.0.0/0`) of the custom NACL | |
| C | `start-network-insights-analysis` (`igw -> db_eni:5432`, `--source-ip`): `"NetworkPathFound": true`; rule `net-lab-drill-exposure` + outside probe `open` | |

## Cost

| | Estimate | Actual, next day |
| --- | --- | --- |
| AWS | | |
| Azure | | |

## Surprises

One line each: anything that behaved differently on the two clouds.

-

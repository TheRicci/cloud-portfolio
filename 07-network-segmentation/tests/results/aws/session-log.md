00:41:31 Generated ephemeral SSH key at /c/Users/Ricci/Documents/GitHub/cloud-portfolio/07-network-segmentation/tests/.session/aws.key
00:41:35 Cloud: aws   Region: us-east-1
00:41:35 Estimated cost: about $0.35 for a 45 minute session, of which $0.30 is 3 Reachability Analyzer analyses. REACHABILITY_ANALYZER=off cuts it to about $0.05. Unverified.
00:41:35 Hard time limit: 60 minutes.
00:42:42 Waiting for SSH and cloud-init on all three hosts (the private ones are reached through the web host)
00:43:29 Baseline: every row and check must pass before any drill
1   runner -> web      80    expect=open     got=open        pass
2   runner -> web      22    expect=open     got=open        pass
3   runner -> web      5432  expect=timeout  got=timeout     pass
4   web    -> app      8080  expect=open     got=open        pass
5   web    -> app      22    expect=open     got=open        pass
6   web    -> db       5432  expect=timeout  got=timeout     pass
7   web    -> db       22    expect=open     got=open        pass
8   app    -> db       5432  expect=open     got=open        pass
9   app    -> db       22    expect=timeout  got=timeout     pass
10  app    -> web      80    expect=timeout  got=timeout     pass
11  app    -> web      22    expect=timeout  got=timeout     pass
12  db     -> app      8080  expect=timeout  got=timeout     pass
13  db     -> web      80    expect=timeout  got=timeout     pass
14  db     -> web      22    expect=timeout  got=timeout     pass
15  web    -> internet 443   expect=open     got=open        pass
16  app    -> internet 443   expect=timeout  got=timeout     pass
17  db     -> internet 443   expect=timeout  got=timeout     pass
ok: one public address, on the web host (100.60.70.65)
check public-addresses: pass
0 of 17 rows failed, 0 check(s) failed (baseline)
00:45:00 PASS: baseline is fully green
00:45:01 Drill quick-fix: break
1   runner -> web      80    expect=open     got=open        pass
2   runner -> web      22    expect=open     got=open        pass
3   runner -> web      5432  expect=timeout  got=timeout     pass
4   web    -> app      8080  expect=open     got=open        pass
5   web    -> app      22    expect=open     got=open        pass
6   web    -> db       5432  expect=timeout  got=open        fail
7   web    -> db       22    expect=open     got=open        pass
8   app    -> db       5432  expect=open     got=open        pass
9   app    -> db       22    expect=timeout  got=timeout     pass
10  app    -> web      80    expect=timeout  got=timeout     pass
11  app    -> web      22    expect=timeout  got=timeout     pass
12  db     -> app      8080  expect=timeout  got=timeout     pass
13  db     -> web      80    expect=timeout  got=timeout     pass
14  db     -> web      22    expect=timeout  got=timeout     pass
15  web    -> internet 443   expect=open     got=open        pass
16  app    -> internet 443   expect=timeout  got=timeout     pass
17  db     -> internet 443   expect=timeout  got=timeout     pass
ok: one public address, on the web host (100.60.70.65)
check public-addresses: pass
1 of 17 rows failed, 0 check(s) failed (drill-quick-fix)
00:46:37 PASS: drill quick-fix: the tests caught exactly the expected rows and checks
00:46:46 drill quick-fix: terraform plan -detailed-exitcode returned 0
00:47:16 PASS: drill quick-fix: the diagnosis names the cause (diag-quick-fix.txt)
00:47:16 Drill quick-fix: restore
1   runner -> web      80    expect=open     got=open        pass
2   runner -> web      22    expect=open     got=open        pass
3   runner -> web      5432  expect=timeout  got=timeout     pass
4   web    -> app      8080  expect=open     got=open        pass
5   web    -> app      22    expect=open     got=open        pass
6   web    -> db       5432  expect=timeout  got=timeout     pass
7   web    -> db       22    expect=open     got=open        pass
8   app    -> db       5432  expect=open     got=open        pass
9   app    -> db       22    expect=timeout  got=timeout     pass
10  app    -> web      80    expect=timeout  got=timeout     pass
11  app    -> web      22    expect=timeout  got=timeout     pass
12  db     -> app      8080  expect=timeout  got=timeout     pass
13  db     -> web      80    expect=timeout  got=timeout     pass
14  db     -> web      22    expect=timeout  got=timeout     pass
15  web    -> internet 443   expect=open     got=open        pass
16  app    -> internet 443   expect=timeout  got=timeout     pass
17  db     -> internet 443   expect=timeout  got=timeout     pass
ok: one public address, on the web host (100.60.70.65)
check public-addresses: pass
0 of 17 rows failed, 0 check(s) failed (after-quick-fix)
00:48:54 PASS: drill quick-fix: restored and the matrix is fully green again
00:48:54 Drill one-layer-down: break
1   runner -> web      80    expect=open     got=open        pass
2   runner -> web      22    expect=open     got=open        pass
3   runner -> web      5432  expect=timeout  got=timeout     pass
4   web    -> app      8080  expect=open     got=open        pass
5   web    -> app      22    expect=open     got=open        pass
6   web    -> db       5432  expect=timeout  got=timeout     pass
7   web    -> db       22    expect=open     got=open        pass
8   app    -> db       5432  expect=open     got=timeout     fail
9   app    -> db       22    expect=timeout  got=timeout     pass
10  app    -> web      80    expect=timeout  got=timeout     pass
11  app    -> web      22    expect=timeout  got=timeout     pass
12  db     -> app      8080  expect=timeout  got=timeout     pass
13  db     -> web      80    expect=timeout  got=timeout     pass
14  db     -> web      22    expect=timeout  got=timeout     pass
15  web    -> internet 443   expect=open     got=open        pass
16  app    -> internet 443   expect=timeout  got=timeout     pass
17  db     -> internet 443   expect=timeout  got=timeout     pass
ok: one public address, on the web host (100.60.70.65)
check public-addresses: pass
1 of 17 rows failed, 0 check(s) failed (drill-one-layer-down)
00:50:47 PASS: drill one-layer-down: the tests caught exactly the expected rows and checks
00:50:56 drill one-layer-down: terraform plan -detailed-exitcode returned 0
00:51:26 PASS: drill one-layer-down: the diagnosis names the cause (diag-one-layer-down.txt)
00:51:26 Drill one-layer-down: restore
1   runner -> web      80    expect=open     got=open        pass
2   runner -> web      22    expect=open     got=open        pass
3   runner -> web      5432  expect=timeout  got=timeout     pass
4   web    -> app      8080  expect=open     got=open        pass
5   web    -> app      22    expect=open     got=open        pass
6   web    -> db       5432  expect=timeout  got=timeout     pass
7   web    -> db       22    expect=open     got=open        pass
8   app    -> db       5432  expect=open     got=open        pass
9   app    -> db       22    expect=timeout  got=timeout     pass
10  app    -> web      80    expect=timeout  got=timeout     pass
11  app    -> web      22    expect=timeout  got=timeout     pass
12  db     -> app      8080  expect=timeout  got=timeout     pass
13  db     -> web      80    expect=timeout  got=timeout     pass
14  db     -> web      22    expect=timeout  got=timeout     pass
15  web    -> internet 443   expect=open     got=open        pass
16  app    -> internet 443   expect=timeout  got=timeout     pass
17  db     -> internet 443   expect=timeout  got=timeout     pass
ok: one public address, on the web host (100.60.70.65)
check public-addresses: pass
0 of 17 rows failed, 0 check(s) failed (after-one-layer-down)
00:53:12 PASS: drill one-layer-down: restored and the matrix is fully green again
00:53:13 Drill exposure: break
1   runner -> web      80    expect=open     got=open        pass
2   runner -> web      22    expect=open     got=open        pass
3   runner -> web      5432  expect=timeout  got=timeout     pass
4   web    -> app      8080  expect=open     got=open        pass
5   web    -> app      22    expect=open     got=open        pass
6   web    -> db       5432  expect=timeout  got=timeout     pass
7   web    -> db       22    expect=open     got=open        pass
8   app    -> db       5432  expect=open     got=open        pass
9   app    -> db       22    expect=timeout  got=timeout     pass
10  app    -> web      80    expect=timeout  got=timeout     pass
11  app    -> web      22    expect=timeout  got=timeout     pass
12  db     -> app      8080  expect=timeout  got=timeout     pass
13  db     -> web      80    expect=timeout  got=timeout     pass
14  db     -> web      22    expect=timeout  got=timeout     pass
15  web    -> internet 443   expect=open     got=open        pass
16  app    -> internet 443   expect=timeout  got=timeout     pass
17  db     -> internet 443   expect=timeout  got=open        fail
fail: expected only 100.60.70.65, found: 100.60.70.65 3.229.111.176
check public-addresses: fail
1 of 17 rows failed, 1 check(s) failed (drill-exposure)
00:55:12 PASS: drill exposure: the tests caught exactly the expected rows and checks
00:55:21 drill exposure: terraform plan -detailed-exitcode returned 2
00:55:53 PASS: drill exposure: the diagnosis names the cause (diag-exposure.txt)
00:55:54 Drill exposure: restore
1   runner -> web      80    expect=open     got=open        pass
2   runner -> web      22    expect=open     got=open        pass
3   runner -> web      5432  expect=timeout  got=timeout     pass
4   web    -> app      8080  expect=open     got=open        pass
5   web    -> app      22    expect=open     got=open        pass
6   web    -> db       5432  expect=timeout  got=timeout     pass
7   web    -> db       22    expect=open     got=open        pass
8   app    -> db       5432  expect=open     got=open        pass
9   app    -> db       22    expect=timeout  got=timeout     pass
10  app    -> web      80    expect=timeout  got=timeout     pass
11  app    -> web      22    expect=timeout  got=timeout     pass
12  db     -> app      8080  expect=timeout  got=timeout     pass
13  db     -> web      80    expect=timeout  got=timeout     pass
14  db     -> web      22    expect=timeout  got=timeout     pass
15  web    -> internet 443   expect=open     got=open        pass
16  app    -> internet 443   expect=timeout  got=timeout     pass
17  db     -> internet 443   expect=timeout  got=timeout     pass
ok: one public address, on the web host (100.60.70.65)
check public-addresses: pass
0 of 17 rows failed, 0 check(s) failed (after-exposure)
00:57:51 PASS: drill exposure: restored and the matrix is fully green again
00:57:53 Session finished with 0 failure(s). Teardown and the leftover audit run now.
00:57:53 Tearing down
00:57:54 Restoring exposure-aws.sh
00:58:09 Restoring one-layer-down-aws.sh
00:58:17 Restoring quick-fix-aws.sh
[0m[1mdata.aws_ssm_parameter.ubuntu: Reading...[0m[0m
[0m[1mdata.aws_availability_zones.available: Reading...[0m[0m
[0m[1maws_key_pair.lab: Refreshing state... [id=net-lab-s12022141][0m
[0m[1maws_vpc.lab: Refreshing state... [id=vpc-061bfa5d8d18723d3][0m
[0m[1mdata.aws_ssm_parameter.ubuntu: Read complete after 0s [id=/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id][0m
[0m[1mdata.aws_availability_zones.available: Read complete after 0s [id=us-east-1][0m
[0m[1maws_internet_gateway.lab: Refreshing state... [id=igw-055d991f273187c30][0m
[0m[1maws_route_table.private["app"]: Refreshing state... [id=rtb-06c447a8585c8f800][0m
[0m[1maws_route_table.private["db"]: Refreshing state... [id=rtb-0a4a5e5d0cc197422][0m
[0m[1maws_security_group.tier["app"]: Refreshing state... [id=sg-07a98107805fc1a51][0m
[0m[1maws_security_group.tier["db"]: Refreshing state... [id=sg-0a98f0b555223e838][0m
[0m[1maws_subnet.tier["web"]: Refreshing state... [id=subnet-005a8a42683e2ca19][0m
[0m[1maws_subnet.tier["db"]: Refreshing state... [id=subnet-0eb73aaec67fc00c5][0m
[0m[1maws_security_group.tier["web"]: Refreshing state... [id=sg-0cba5c5dce3eef26d][0m
[0m[1maws_subnet.tier["app"]: Refreshing state... [id=subnet-0547daca322b60ba9][0m
[0m[1maws_route_table.public: Refreshing state... [id=rtb-02db29d7089f2e3a1][0m
[0m[1maws_vpc_security_group_ingress_rule.db_ssh: Refreshing state... [id=sgr-098e0d117a9672e22][0m
[0m[1maws_vpc_security_group_ingress_rule.web_ssh: Refreshing state... [id=sgr-0d13a16f638899036][0m
[0m[1maws_vpc_security_group_ingress_rule.app_ssh: Refreshing state... [id=sgr-04fa9068634d63bd3][0m
[0m[1maws_vpc_security_group_egress_rule.all["db"]: Refreshing state... [id=sgr-0e94d5c8c5c35779b][0m
[0m[1maws_vpc_security_group_egress_rule.all["web"]: Refreshing state... [id=sgr-0fa24133b95886b80][0m
[0m[1maws_vpc_security_group_ingress_rule.app_service: Refreshing state... [id=sgr-0237d7fa3a0963e52][0m
[0m[1maws_vpc_security_group_egress_rule.all["app"]: Refreshing state... [id=sgr-0b3cc1debe3c5e002][0m
[0m[1maws_vpc_security_group_ingress_rule.db_service: Refreshing state... [id=sgr-00628f2ac3be314e1][0m
[0m[1maws_vpc_security_group_ingress_rule.web_http: Refreshing state... [id=sgr-0afe415ec77e77d09][0m
[0m[1maws_route_table_association.private["app"]: Refreshing state... [id=rtbassoc-001a06d6521a6a66f][0m
[0m[1maws_route_table_association.web: Refreshing state... [id=rtbassoc-0e8220c4fd0196d26][0m
[0m[1maws_route_table_association.private["db"]: Refreshing state... [id=rtbassoc-0c4b2fb35255e2434][0m
[0m[1maws_instance.host["db"]: Refreshing state... [id=i-0828837938d900321][0m
[0m[1maws_instance.host["app"]: Refreshing state... [id=i-0f548c1c5363866cc][0m
[0m[1maws_instance.host["web"]: Refreshing state... [id=i-017f4e8f384830afc][0m

Terraform used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
  [31m-[0m destroy[0m

Terraform will perform the following actions:

[1m  # aws_instance.host["app"][0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_instance" "host" {
      [31m-[0m[0m ami                                  = (sensitive value) [90m-> null[0m[0m
      [31m-[0m[0m arn                                  = "arn:aws:ec2:us-east-1:563364225515:instance/i-0f548c1c5363866cc" [90m-> null[0m[0m
      [31m-[0m[0m associate_public_ip_address          = false [90m-> null[0m[0m
      [31m-[0m[0m availability_zone                    = "us-east-1a" [90m-> null[0m[0m
      [31m-[0m[0m cpu_core_count                       = 1 [90m-> null[0m[0m
      [31m-[0m[0m cpu_threads_per_core                 = 2 [90m-> null[0m[0m
      [31m-[0m[0m disable_api_stop                     = false [90m-> null[0m[0m
      [31m-[0m[0m disable_api_termination              = false [90m-> null[0m[0m
      [31m-[0m[0m ebs_optimized                        = false [90m-> null[0m[0m
      [31m-[0m[0m get_password_data                    = false [90m-> null[0m[0m
      [31m-[0m[0m hibernation                          = false [90m-> null[0m[0m
      [31m-[0m[0m id                                   = "i-0f548c1c5363866cc" [90m-> null[0m[0m
      [31m-[0m[0m instance_initiated_shutdown_behavior = "stop" [90m-> null[0m[0m
      [31m-[0m[0m instance_state                       = "running" [90m-> null[0m[0m
      [31m-[0m[0m instance_type                        = "t3.micro" [90m-> null[0m[0m
      [31m-[0m[0m ipv6_address_count                   = 0 [90m-> null[0m[0m
      [31m-[0m[0m ipv6_addresses                       = [] [90m-> null[0m[0m
      [31m-[0m[0m key_name                             = "net-lab-s12022141" [90m-> null[0m[0m
      [31m-[0m[0m monitoring                           = false [90m-> null[0m[0m
      [31m-[0m[0m placement_partition_number           = 0 [90m-> null[0m[0m
      [31m-[0m[0m primary_network_interface_id         = "eni-0690a662f05372c43" [90m-> null[0m[0m
      [31m-[0m[0m private_dns                          = "ip-10-40-1-10.ec2.internal" [90m-> null[0m[0m
      [31m-[0m[0m private_ip                           = "10.40.1.10" [90m-> null[0m[0m
      [31m-[0m[0m secondary_private_ips                = [] [90m-> null[0m[0m
      [31m-[0m[0m security_groups                      = [] [90m-> null[0m[0m
      [31m-[0m[0m source_dest_check                    = true [90m-> null[0m[0m
      [31m-[0m[0m subnet_id                            = "subnet-0547daca322b60ba9" [90m-> null[0m[0m
      [31m-[0m[0m tags                                 = {
          [31m-[0m[0m "Name" = "net-lab-s12022141-app"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all                             = {
          [31m-[0m[0m "Name"    = "net-lab-s12022141-app"
          [31m-[0m[0m "project" = "net-lab"
          [31m-[0m[0m "session" = "s12022141"
        } [90m-> null[0m[0m
      [31m-[0m[0m tenancy                              = "default" [90m-> null[0m[0m
      [31m-[0m[0m user_data                            = "433ada98d55e7d092a7ee3beafac775c78339b10" [90m-> null[0m[0m
      [31m-[0m[0m user_data_replace_on_change          = false [90m-> null[0m[0m
      [31m-[0m[0m vpc_security_group_ids               = [
          [31m-[0m[0m "sg-07a98107805fc1a51",
        ] [90m-> null[0m[0m
        [90m# (9 unchanged attributes hidden)[0m[0m

      [31m-[0m[0m capacity_reservation_specification {
          [31m-[0m[0m capacity_reservation_preference = "open" [90m-> null[0m[0m
        }

      [31m-[0m[0m cpu_options {
          [31m-[0m[0m core_count       = 1 [90m-> null[0m[0m
          [31m-[0m[0m threads_per_core = 2 [90m-> null[0m[0m
            [90m# (1 unchanged attribute hidden)[0m[0m
        }

      [31m-[0m[0m credit_specification {
          [31m-[0m[0m cpu_credits = "unlimited" [90m-> null[0m[0m
        }

      [31m-[0m[0m enclave_options {
          [31m-[0m[0m enabled = false [90m-> null[0m[0m
        }

      [31m-[0m[0m maintenance_options {
          [31m-[0m[0m auto_recovery = "default" [90m-> null[0m[0m
        }

      [31m-[0m[0m metadata_options {
          [31m-[0m[0m http_endpoint               = "enabled" [90m-> null[0m[0m
          [31m-[0m[0m http_protocol_ipv6          = "disabled" [90m-> null[0m[0m
          [31m-[0m[0m http_put_response_hop_limit = 2 [90m-> null[0m[0m
          [31m-[0m[0m http_tokens                 = "required" [90m-> null[0m[0m
          [31m-[0m[0m instance_metadata_tags      = "disabled" [90m-> null[0m[0m
        }

      [31m-[0m[0m private_dns_name_options {
          [31m-[0m[0m enable_resource_name_dns_a_record    = false [90m-> null[0m[0m
          [31m-[0m[0m enable_resource_name_dns_aaaa_record = false [90m-> null[0m[0m
          [31m-[0m[0m hostname_type                        = "ip-name" [90m-> null[0m[0m
        }

      [31m-[0m[0m root_block_device {
          [31m-[0m[0m delete_on_termination = true [90m-> null[0m[0m
          [31m-[0m[0m device_name           = "/dev/sda1" [90m-> null[0m[0m
          [31m-[0m[0m encrypted             = true [90m-> null[0m[0m
          [31m-[0m[0m iops                  = 3000 [90m-> null[0m[0m
          [31m-[0m[0m kms_key_id            = "arn:aws:kms:us-east-1:563364225515:key/2aec216f-1cd2-4ae2-9a72-b24473149cb5" [90m-> null[0m[0m
          [31m-[0m[0m tags                  = {} [90m-> null[0m[0m
          [31m-[0m[0m tags_all              = {
              [31m-[0m[0m "project" = "net-lab"
              [31m-[0m[0m "session" = "s12022141"
            } [90m-> null[0m[0m
          [31m-[0m[0m throughput            = 125 [90m-> null[0m[0m
          [31m-[0m[0m volume_id             = "vol-02cd19c42b706ae68" [90m-> null[0m[0m
          [31m-[0m[0m volume_size           = 8 [90m-> null[0m[0m
          [31m-[0m[0m volume_type           = "gp3" [90m-> null[0m[0m
        }
    }

[1m  # aws_instance.host["db"][0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_instance" "host" {
      [31m-[0m[0m ami                                  = (sensitive value) [90m-> null[0m[0m
      [31m-[0m[0m arn                                  = "arn:aws:ec2:us-east-1:563364225515:instance/i-0828837938d900321" [90m-> null[0m[0m
      [31m-[0m[0m associate_public_ip_address          = false [90m-> null[0m[0m
      [31m-[0m[0m availability_zone                    = "us-east-1a" [90m-> null[0m[0m
      [31m-[0m[0m cpu_core_count                       = 1 [90m-> null[0m[0m
      [31m-[0m[0m cpu_threads_per_core                 = 2 [90m-> null[0m[0m
      [31m-[0m[0m disable_api_stop                     = false [90m-> null[0m[0m
      [31m-[0m[0m disable_api_termination              = false [90m-> null[0m[0m
      [31m-[0m[0m ebs_optimized                        = false [90m-> null[0m[0m
      [31m-[0m[0m get_password_data                    = false [90m-> null[0m[0m
      [31m-[0m[0m hibernation                          = false [90m-> null[0m[0m
      [31m-[0m[0m id                                   = "i-0828837938d900321" [90m-> null[0m[0m
      [31m-[0m[0m instance_initiated_shutdown_behavior = "stop" [90m-> null[0m[0m
      [31m-[0m[0m instance_state                       = "running" [90m-> null[0m[0m
      [31m-[0m[0m instance_type                        = "t3.micro" [90m-> null[0m[0m
      [31m-[0m[0m ipv6_address_count                   = 0 [90m-> null[0m[0m
      [31m-[0m[0m ipv6_addresses                       = [] [90m-> null[0m[0m
      [31m-[0m[0m key_name                             = "net-lab-s12022141" [90m-> null[0m[0m
      [31m-[0m[0m monitoring                           = false [90m-> null[0m[0m
      [31m-[0m[0m placement_partition_number           = 0 [90m-> null[0m[0m
      [31m-[0m[0m primary_network_interface_id         = "eni-0d79ed9e9fa9f0e7c" [90m-> null[0m[0m
      [31m-[0m[0m private_dns                          = "ip-10-40-2-10.ec2.internal" [90m-> null[0m[0m
      [31m-[0m[0m private_ip                           = "10.40.2.10" [90m-> null[0m[0m
      [31m-[0m[0m secondary_private_ips                = [] [90m-> null[0m[0m
      [31m-[0m[0m security_groups                      = [] [90m-> null[0m[0m
      [31m-[0m[0m source_dest_check                    = true [90m-> null[0m[0m
      [31m-[0m[0m subnet_id                            = "subnet-0eb73aaec67fc00c5" [90m-> null[0m[0m
      [31m-[0m[0m tags                                 = {
          [31m-[0m[0m "Name" = "net-lab-s12022141-db"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all                             = {
          [31m-[0m[0m "Name"    = "net-lab-s12022141-db"
          [31m-[0m[0m "project" = "net-lab"
          [31m-[0m[0m "session" = "s12022141"
        } [90m-> null[0m[0m
      [31m-[0m[0m tenancy                              = "default" [90m-> null[0m[0m
      [31m-[0m[0m user_data                            = "218aa41340a7da94ef8d20833ad42b5be2dba46e" [90m-> null[0m[0m
      [31m-[0m[0m user_data_replace_on_change          = false [90m-> null[0m[0m
      [31m-[0m[0m vpc_security_group_ids               = [
          [31m-[0m[0m "sg-0a98f0b555223e838",
        ] [90m-> null[0m[0m
        [90m# (9 unchanged attributes hidden)[0m[0m

      [31m-[0m[0m capacity_reservation_specification {
          [31m-[0m[0m capacity_reservation_preference = "open" [90m-> null[0m[0m
        }

      [31m-[0m[0m cpu_options {
          [31m-[0m[0m core_count       = 1 [90m-> null[0m[0m
          [31m-[0m[0m threads_per_core = 2 [90m-> null[0m[0m
            [90m# (1 unchanged attribute hidden)[0m[0m
        }

      [31m-[0m[0m credit_specification {
          [31m-[0m[0m cpu_credits = "unlimited" [90m-> null[0m[0m
        }

      [31m-[0m[0m enclave_options {
          [31m-[0m[0m enabled = false [90m-> null[0m[0m
        }

      [31m-[0m[0m maintenance_options {
          [31m-[0m[0m auto_recovery = "default" [90m-> null[0m[0m
        }

      [31m-[0m[0m metadata_options {
          [31m-[0m[0m http_endpoint               = "enabled" [90m-> null[0m[0m
          [31m-[0m[0m http_protocol_ipv6          = "disabled" [90m-> null[0m[0m
          [31m-[0m[0m http_put_response_hop_limit = 2 [90m-> null[0m[0m
          [31m-[0m[0m http_tokens                 = "required" [90m-> null[0m[0m
          [31m-[0m[0m instance_metadata_tags      = "disabled" [90m-> null[0m[0m
        }

      [31m-[0m[0m private_dns_name_options {
          [31m-[0m[0m enable_resource_name_dns_a_record    = false [90m-> null[0m[0m
          [31m-[0m[0m enable_resource_name_dns_aaaa_record = false [90m-> null[0m[0m
          [31m-[0m[0m hostname_type                        = "ip-name" [90m-> null[0m[0m
        }

      [31m-[0m[0m root_block_device {
          [31m-[0m[0m delete_on_termination = true [90m-> null[0m[0m
          [31m-[0m[0m device_name           = "/dev/sda1" [90m-> null[0m[0m
          [31m-[0m[0m encrypted             = true [90m-> null[0m[0m
          [31m-[0m[0m iops                  = 3000 [90m-> null[0m[0m
          [31m-[0m[0m kms_key_id            = "arn:aws:kms:us-east-1:563364225515:key/2aec216f-1cd2-4ae2-9a72-b24473149cb5" [90m-> null[0m[0m
          [31m-[0m[0m tags                  = {} [90m-> null[0m[0m
          [31m-[0m[0m tags_all              = {
              [31m-[0m[0m "project" = "net-lab"
              [31m-[0m[0m "session" = "s12022141"
            } [90m-> null[0m[0m
          [31m-[0m[0m throughput            = 125 [90m-> null[0m[0m
          [31m-[0m[0m volume_id             = "vol-0703523e541c83df6" [90m-> null[0m[0m
          [31m-[0m[0m volume_size           = 8 [90m-> null[0m[0m
          [31m-[0m[0m volume_type           = "gp3" [90m-> null[0m[0m
        }
    }

[1m  # aws_instance.host["web"][0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_instance" "host" {
      [31m-[0m[0m ami                                  = (sensitive value) [90m-> null[0m[0m
      [31m-[0m[0m arn                                  = "arn:aws:ec2:us-east-1:563364225515:instance/i-017f4e8f384830afc" [90m-> null[0m[0m
      [31m-[0m[0m associate_public_ip_address          = true [90m-> null[0m[0m
      [31m-[0m[0m availability_zone                    = "us-east-1a" [90m-> null[0m[0m
      [31m-[0m[0m cpu_core_count                       = 1 [90m-> null[0m[0m
      [31m-[0m[0m cpu_threads_per_core                 = 2 [90m-> null[0m[0m
      [31m-[0m[0m disable_api_stop                     = false [90m-> null[0m[0m
      [31m-[0m[0m disable_api_termination              = false [90m-> null[0m[0m
      [31m-[0m[0m ebs_optimized                        = false [90m-> null[0m[0m
      [31m-[0m[0m get_password_data                    = false [90m-> null[0m[0m
      [31m-[0m[0m hibernation                          = false [90m-> null[0m[0m
      [31m-[0m[0m id                                   = "i-017f4e8f384830afc" [90m-> null[0m[0m
      [31m-[0m[0m instance_initiated_shutdown_behavior = "stop" [90m-> null[0m[0m
      [31m-[0m[0m instance_state                       = "running" [90m-> null[0m[0m
      [31m-[0m[0m instance_type                        = "t3.micro" [90m-> null[0m[0m
      [31m-[0m[0m ipv6_address_count                   = 0 [90m-> null[0m[0m
      [31m-[0m[0m ipv6_addresses                       = [] [90m-> null[0m[0m
      [31m-[0m[0m key_name                             = "net-lab-s12022141" [90m-> null[0m[0m
      [31m-[0m[0m monitoring                           = false [90m-> null[0m[0m
      [31m-[0m[0m placement_partition_number           = 0 [90m-> null[0m[0m
      [31m-[0m[0m primary_network_interface_id         = "eni-00d0b82d27062e8dd" [90m-> null[0m[0m
      [31m-[0m[0m private_dns                          = "ip-10-40-0-10.ec2.internal" [90m-> null[0m[0m
      [31m-[0m[0m private_ip                           = "10.40.0.10" [90m-> null[0m[0m
      [31m-[0m[0m public_dns                           = "ec2-100-60-70-65.compute-1.amazonaws.com" [90m-> null[0m[0m
      [31m-[0m[0m public_ip                            = "100.60.70.65" [90m-> null[0m[0m
      [31m-[0m[0m secondary_private_ips                = [] [90m-> null[0m[0m
      [31m-[0m[0m security_groups                      = [] [90m-> null[0m[0m
      [31m-[0m[0m source_dest_check                    = true [90m-> null[0m[0m
      [31m-[0m[0m subnet_id                            = "subnet-005a8a42683e2ca19" [90m-> null[0m[0m
      [31m-[0m[0m tags                                 = {
          [31m-[0m[0m "Name" = "net-lab-s12022141-web"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all                             = {
          [31m-[0m[0m "Name"    = "net-lab-s12022141-web"
          [31m-[0m[0m "project" = "net-lab"
          [31m-[0m[0m "session" = "s12022141"
        } [90m-> null[0m[0m
      [31m-[0m[0m tenancy                              = "default" [90m-> null[0m[0m
      [31m-[0m[0m user_data                            = "49e798b1ed4ab6fc0b6fdda8544a211f831f46d3" [90m-> null[0m[0m
      [31m-[0m[0m user_data_replace_on_change          = false [90m-> null[0m[0m
      [31m-[0m[0m vpc_security_group_ids               = [
          [31m-[0m[0m "sg-0cba5c5dce3eef26d",
        ] [90m-> null[0m[0m
        [90m# (7 unchanged attributes hidden)[0m[0m

      [31m-[0m[0m capacity_reservation_specification {
          [31m-[0m[0m capacity_reservation_preference = "open" [90m-> null[0m[0m
        }

      [31m-[0m[0m cpu_options {
          [31m-[0m[0m core_count       = 1 [90m-> null[0m[0m
          [31m-[0m[0m threads_per_core = 2 [90m-> null[0m[0m
            [90m# (1 unchanged attribute hidden)[0m[0m
        }

      [31m-[0m[0m credit_specification {
          [31m-[0m[0m cpu_credits = "unlimited" [90m-> null[0m[0m
        }

      [31m-[0m[0m enclave_options {
          [31m-[0m[0m enabled = false [90m-> null[0m[0m
        }

      [31m-[0m[0m maintenance_options {
          [31m-[0m[0m auto_recovery = "default" [90m-> null[0m[0m
        }

      [31m-[0m[0m metadata_options {
          [31m-[0m[0m http_endpoint               = "enabled" [90m-> null[0m[0m
          [31m-[0m[0m http_protocol_ipv6          = "disabled" [90m-> null[0m[0m
          [31m-[0m[0m http_put_response_hop_limit = 2 [90m-> null[0m[0m
          [31m-[0m[0m http_tokens                 = "required" [90m-> null[0m[0m
          [31m-[0m[0m instance_metadata_tags      = "disabled" [90m-> null[0m[0m
        }

      [31m-[0m[0m private_dns_name_options {
          [31m-[0m[0m enable_resource_name_dns_a_record    = false [90m-> null[0m[0m
          [31m-[0m[0m enable_resource_name_dns_aaaa_record = false [90m-> null[0m[0m
          [31m-[0m[0m hostname_type                        = "ip-name" [90m-> null[0m[0m
        }

      [31m-[0m[0m root_block_device {
          [31m-[0m[0m delete_on_termination = true [90m-> null[0m[0m
          [31m-[0m[0m device_name           = "/dev/sda1" [90m-> null[0m[0m
          [31m-[0m[0m encrypted             = true [90m-> null[0m[0m
          [31m-[0m[0m iops                  = 3000 [90m-> null[0m[0m
          [31m-[0m[0m kms_key_id            = "arn:aws:kms:us-east-1:563364225515:key/2aec216f-1cd2-4ae2-9a72-b24473149cb5" [90m-> null[0m[0m
          [31m-[0m[0m tags                  = {} [90m-> null[0m[0m
          [31m-[0m[0m tags_all              = {
              [31m-[0m[0m "project" = "net-lab"
              [31m-[0m[0m "session" = "s12022141"
            } [90m-> null[0m[0m
          [31m-[0m[0m throughput            = 125 [90m-> null[0m[0m
          [31m-[0m[0m volume_id             = "vol-002c1318ef8c503d9" [90m-> null[0m[0m
          [31m-[0m[0m volume_size           = 8 [90m-> null[0m[0m
          [31m-[0m[0m volume_type           = "gp3" [90m-> null[0m[0m
        }
    }

[1m  # aws_internet_gateway.lab[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_internet_gateway" "lab" {
      [31m-[0m[0m arn      = "arn:aws:ec2:us-east-1:563364225515:internet-gateway/igw-055d991f273187c30" [90m-> null[0m[0m
      [31m-[0m[0m id       = "igw-055d991f273187c30" [90m-> null[0m[0m
      [31m-[0m[0m owner_id = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m tags     = {
          [31m-[0m[0m "Name" = "net-lab-s12022141"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all = {
          [31m-[0m[0m "Name"    = "net-lab-s12022141"
          [31m-[0m[0m "project" = "net-lab"
          [31m-[0m[0m "session" = "s12022141"
        } [90m-> null[0m[0m
      [31m-[0m[0m vpc_id   = "vpc-061bfa5d8d18723d3" [90m-> null[0m[0m
    }

[1m  # aws_key_pair.lab[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_key_pair" "lab" {
      [31m-[0m[0m arn             = "arn:aws:ec2:us-east-1:563364225515:key-pair/net-lab-s12022141" [90m-> null[0m[0m
      [31m-[0m[0m fingerprint     = "tHpUiTudMQURSt4FyMh7DSBWbiMpy6TqvaXfWiiJePs=" [90m-> null[0m[0m
      [31m-[0m[0m id              = "net-lab-s12022141" [90m-> null[0m[0m
      [31m-[0m[0m key_name        = "net-lab-s12022141" [90m-> null[0m[0m
      [31m-[0m[0m key_pair_id     = "key-03a8b75c3e8108586" [90m-> null[0m[0m
      [31m-[0m[0m key_type        = "ed25519" [90m-> null[0m[0m
      [31m-[0m[0m public_key      = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMwbFsmv1uMXrcrkyGNboTjLSNrhUSe2JlgtogXccVhu net-lab-aws" [90m-> null[0m[0m
      [31m-[0m[0m tags            = {} [90m-> null[0m[0m
      [31m-[0m[0m tags_all        = {
          [31m-[0m[0m "project" = "net-lab"
          [31m-[0m[0m "session" = "s12022141"
        } [90m-> null[0m[0m
        [90m# (1 unchanged attribute hidden)[0m[0m
    }

[1m  # aws_route_table.private["app"][0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_route_table" "private" {
      [31m-[0m[0m arn              = "arn:aws:ec2:us-east-1:563364225515:route-table/rtb-06c447a8585c8f800" [90m-> null[0m[0m
      [31m-[0m[0m id               = "rtb-06c447a8585c8f800" [90m-> null[0m[0m
      [31m-[0m[0m owner_id         = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m propagating_vgws = [] [90m-> null[0m[0m
      [31m-[0m[0m route            = [] [90m-> null[0m[0m
      [31m-[0m[0m tags             = {
          [31m-[0m[0m "Name" = "net-lab-s12022141-private-app"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all         = {
          [31m-[0m[0m "Name"    = "net-lab-s12022141-private-app"
          [31m-[0m[0m "project" = "net-lab"
          [31m-[0m[0m "session" = "s12022141"
        } [90m-> null[0m[0m
      [31m-[0m[0m vpc_id           = "vpc-061bfa5d8d18723d3" [90m-> null[0m[0m
    }

[1m  # aws_route_table.private["db"][0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_route_table" "private" {
      [31m-[0m[0m arn              = "arn:aws:ec2:us-east-1:563364225515:route-table/rtb-0a4a5e5d0cc197422" [90m-> null[0m[0m
      [31m-[0m[0m id               = "rtb-0a4a5e5d0cc197422" [90m-> null[0m[0m
      [31m-[0m[0m owner_id         = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m propagating_vgws = [] [90m-> null[0m[0m
      [31m-[0m[0m route            = [] [90m-> null[0m[0m
      [31m-[0m[0m tags             = {
          [31m-[0m[0m "Name" = "net-lab-s12022141-private-db"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all         = {
          [31m-[0m[0m "Name"    = "net-lab-s12022141-private-db"
          [31m-[0m[0m "project" = "net-lab"
          [31m-[0m[0m "session" = "s12022141"
        } [90m-> null[0m[0m
      [31m-[0m[0m vpc_id           = "vpc-061bfa5d8d18723d3" [90m-> null[0m[0m
    }

[1m  # aws_route_table.public[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_route_table" "public" {
      [31m-[0m[0m arn              = "arn:aws:ec2:us-east-1:563364225515:route-table/rtb-02db29d7089f2e3a1" [90m-> null[0m[0m
      [31m-[0m[0m id               = "rtb-02db29d7089f2e3a1" [90m-> null[0m[0m
      [31m-[0m[0m owner_id         = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m propagating_vgws = [] [90m-> null[0m[0m
      [31m-[0m[0m route            = [
          [31m-[0m[0m {
              [31m-[0m[0m cidr_block                 = "0.0.0.0/0"
              [31m-[0m[0m gateway_id                 = "igw-055d991f273187c30"
                [90m# (11 unchanged attributes hidden)[0m[0m
            },
        ] [90m-> null[0m[0m
      [31m-[0m[0m tags             = {
          [31m-[0m[0m "Name" = "net-lab-s12022141-public"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all         = {
          [31m-[0m[0m "Name"    = "net-lab-s12022141-public"
          [31m-[0m[0m "project" = "net-lab"
          [31m-[0m[0m "session" = "s12022141"
        } [90m-> null[0m[0m
      [31m-[0m[0m vpc_id           = "vpc-061bfa5d8d18723d3" [90m-> null[0m[0m
    }

[1m  # aws_route_table_association.private["app"][0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_route_table_association" "private" {
      [31m-[0m[0m id             = "rtbassoc-001a06d6521a6a66f" [90m-> null[0m[0m
      [31m-[0m[0m route_table_id = "rtb-06c447a8585c8f800" [90m-> null[0m[0m
      [31m-[0m[0m subnet_id      = "subnet-0547daca322b60ba9" [90m-> null[0m[0m
        [90m# (1 unchanged attribute hidden)[0m[0m
    }

[1m  # aws_route_table_association.private["db"][0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_route_table_association" "private" {
      [31m-[0m[0m id             = "rtbassoc-0c4b2fb35255e2434" [90m-> null[0m[0m
      [31m-[0m[0m route_table_id = "rtb-0a4a5e5d0cc197422" [90m-> null[0m[0m
      [31m-[0m[0m subnet_id      = "subnet-0eb73aaec67fc00c5" [90m-> null[0m[0m
        [90m# (1 unchanged attribute hidden)[0m[0m
    }

[1m  # aws_route_table_association.web[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_route_table_association" "web" {
      [31m-[0m[0m id             = "rtbassoc-0e8220c4fd0196d26" [90m-> null[0m[0m
      [31m-[0m[0m route_table_id = "rtb-02db29d7089f2e3a1" [90m-> null[0m[0m
      [31m-[0m[0m subnet_id      = "subnet-005a8a42683e2ca19" [90m-> null[0m[0m
        [90m# (1 unchanged attribute hidden)[0m[0m
    }

[1m  # aws_security_group.tier["app"][0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_security_group" "tier" {
      [31m-[0m[0m arn                    = "arn:aws:ec2:us-east-1:563364225515:security-group/sg-07a98107805fc1a51" [90m-> null[0m[0m
      [31m-[0m[0m description            = "app tier" [90m-> null[0m[0m
      [31m-[0m[0m egress                 = [
          [31m-[0m[0m {
              [31m-[0m[0m cidr_blocks      = [
                  [31m-[0m[0m "0.0.0.0/0",
                ]
              [31m-[0m[0m description      = "all outbound"
              [31m-[0m[0m from_port        = 0
              [31m-[0m[0m ipv6_cidr_blocks = []
              [31m-[0m[0m prefix_list_ids  = []
              [31m-[0m[0m protocol         = "-1"
              [31m-[0m[0m security_groups  = []
              [31m-[0m[0m self             = false
              [31m-[0m[0m to_port          = 0
            },
        ] [90m-> null[0m[0m
      [31m-[0m[0m id                     = "sg-07a98107805fc1a51" [90m-> null[0m[0m
      [31m-[0m[0m ingress                = [
          [31m-[0m[0m {
              [31m-[0m[0m cidr_blocks      = []
              [31m-[0m[0m description      = "8080 from web"
              [31m-[0m[0m from_port        = 8080
              [31m-[0m[0m ipv6_cidr_blocks = []
              [31m-[0m[0m prefix_list_ids  = []
              [31m-[0m[0m protocol         = "tcp"
              [31m-[0m[0m security_groups  = [
                  [31m-[0m[0m "sg-0cba5c5dce3eef26d",
                ]
              [31m-[0m[0m self             = false
              [31m-[0m[0m to_port          = 8080
            },
          [31m-[0m[0m {
              [31m-[0m[0m cidr_blocks      = []
              [31m-[0m[0m description      = "ssh from web"
              [31m-[0m[0m from_port        = 22
              [31m-[0m[0m ipv6_cidr_blocks = []
              [31m-[0m[0m prefix_list_ids  = []
              [31m-[0m[0m protocol         = "tcp"
              [31m-[0m[0m security_groups  = [
                  [31m-[0m[0m "sg-0cba5c5dce3eef26d",
                ]
              [31m-[0m[0m self             = false
              [31m-[0m[0m to_port          = 22
            },
        ] [90m-> null[0m[0m
      [31m-[0m[0m name                   = "net-lab-s12022141-app" [90m-> null[0m[0m
      [31m-[0m[0m owner_id               = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m revoke_rules_on_delete = false [90m-> null[0m[0m
      [31m-[0m[0m tags                   = {
          [31m-[0m[0m "Name" = "net-lab-s12022141-app"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all               = {
          [31m-[0m[0m "Name"    = "net-lab-s12022141-app"
          [31m-[0m[0m "project" = "net-lab"
          [31m-[0m[0m "session" = "s12022141"
        } [90m-> null[0m[0m
      [31m-[0m[0m vpc_id                 = "vpc-061bfa5d8d18723d3" [90m-> null[0m[0m
        [90m# (1 unchanged attribute hidden)[0m[0m
    }

[1m  # aws_security_group.tier["db"][0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_security_group" "tier" {
      [31m-[0m[0m arn                    = "arn:aws:ec2:us-east-1:563364225515:security-group/sg-0a98f0b555223e838" [90m-> null[0m[0m
      [31m-[0m[0m description            = "db tier" [90m-> null[0m[0m
      [31m-[0m[0m egress                 = [
          [31m-[0m[0m {
              [31m-[0m[0m cidr_blocks      = [
                  [31m-[0m[0m "0.0.0.0/0",
                ]
              [31m-[0m[0m description      = "all outbound"
              [31m-[0m[0m from_port        = 0
              [31m-[0m[0m ipv6_cidr_blocks = []
              [31m-[0m[0m prefix_list_ids  = []
              [31m-[0m[0m protocol         = "-1"
              [31m-[0m[0m security_groups  = []
              [31m-[0m[0m self             = false
              [31m-[0m[0m to_port          = 0
            },
        ] [90m-> null[0m[0m
      [31m-[0m[0m id                     = "sg-0a98f0b555223e838" [90m-> null[0m[0m
      [31m-[0m[0m ingress                = [
          [31m-[0m[0m {
              [31m-[0m[0m cidr_blocks      = []
              [31m-[0m[0m description      = "5432 from app"
              [31m-[0m[0m from_port        = 5432
              [31m-[0m[0m ipv6_cidr_blocks = []
              [31m-[0m[0m prefix_list_ids  = []
              [31m-[0m[0m protocol         = "tcp"
              [31m-[0m[0m security_groups  = [
                  [31m-[0m[0m "sg-07a98107805fc1a51",
                ]
              [31m-[0m[0m self             = false
              [31m-[0m[0m to_port          = 5432
            },
          [31m-[0m[0m {
              [31m-[0m[0m cidr_blocks      = []
              [31m-[0m[0m description      = "ssh from web"
              [31m-[0m[0m from_port        = 22
              [31m-[0m[0m ipv6_cidr_blocks = []
              [31m-[0m[0m prefix_list_ids  = []
              [31m-[0m[0m protocol         = "tcp"
              [31m-[0m[0m security_groups  = [
                  [31m-[0m[0m "sg-0cba5c5dce3eef26d",
                ]
              [31m-[0m[0m self             = false
              [31m-[0m[0m to_port          = 22
            },
        ] [90m-> null[0m[0m
      [31m-[0m[0m name                   = "net-lab-s12022141-db" [90m-> null[0m[0m
      [31m-[0m[0m owner_id               = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m revoke_rules_on_delete = false [90m-> null[0m[0m
      [31m-[0m[0m tags                   = {
          [31m-[0m[0m "Name" = "net-lab-s12022141-db"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all               = {
          [31m-[0m[0m "Name"    = "net-lab-s12022141-db"
          [31m-[0m[0m "project" = "net-lab"
          [31m-[0m[0m "session" = "s12022141"
        } [90m-> null[0m[0m
      [31m-[0m[0m vpc_id                 = "vpc-061bfa5d8d18723d3" [90m-> null[0m[0m
        [90m# (1 unchanged attribute hidden)[0m[0m
    }

[1m  # aws_security_group.tier["web"][0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_security_group" "tier" {
      [31m-[0m[0m arn                    = "arn:aws:ec2:us-east-1:563364225515:security-group/sg-0cba5c5dce3eef26d" [90m-> null[0m[0m
      [31m-[0m[0m description            = "web tier" [90m-> null[0m[0m
      [31m-[0m[0m egress                 = [
          [31m-[0m[0m {
              [31m-[0m[0m cidr_blocks      = [
                  [31m-[0m[0m "0.0.0.0/0",
                ]
              [31m-[0m[0m description      = "all outbound"
              [31m-[0m[0m from_port        = 0
              [31m-[0m[0m ipv6_cidr_blocks = []
              [31m-[0m[0m prefix_list_ids  = []
              [31m-[0m[0m protocol         = "-1"
              [31m-[0m[0m security_groups  = []
              [31m-[0m[0m self             = false
              [31m-[0m[0m to_port          = 0
            },
        ] [90m-> null[0m[0m
      [31m-[0m[0m id                     = "sg-0cba5c5dce3eef26d" [90m-> null[0m[0m
      [31m-[0m[0m ingress                = [
          [31m-[0m[0m {
              [31m-[0m[0m cidr_blocks      = [
                  [31m-[0m[0m "187.3.149.145/32",
                ]
              [31m-[0m[0m description      = "http from the operator"
              [31m-[0m[0m from_port        = 80
              [31m-[0m[0m ipv6_cidr_blocks = []
              [31m-[0m[0m prefix_list_ids  = []
              [31m-[0m[0m protocol         = "tcp"
              [31m-[0m[0m security_groups  = []
              [31m-[0m[0m self             = false
              [31m-[0m[0m to_port          = 80
            },
          [31m-[0m[0m {
              [31m-[0m[0m cidr_blocks      = [
                  [31m-[0m[0m "187.3.149.145/32",
                ]
              [31m-[0m[0m description      = "ssh from the operator"
              [31m-[0m[0m from_port        = 22
              [31m-[0m[0m ipv6_cidr_blocks = []
              [31m-[0m[0m prefix_list_ids  = []
              [31m-[0m[0m protocol         = "tcp"
              [31m-[0m[0m security_groups  = []
              [31m-[0m[0m self             = false
              [31m-[0m[0m to_port          = 22
            },
        ] [90m-> null[0m[0m
      [31m-[0m[0m name                   = "net-lab-s12022141-web" [90m-> null[0m[0m
      [31m-[0m[0m owner_id               = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m revoke_rules_on_delete = false [90m-> null[0m[0m
      [31m-[0m[0m tags                   = {
          [31m-[0m[0m "Name" = "net-lab-s12022141-web"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all               = {
          [31m-[0m[0m "Name"    = "net-lab-s12022141-web"
          [31m-[0m[0m "project" = "net-lab"
          [31m-[0m[0m "session" = "s12022141"
        } [90m-> null[0m[0m
      [31m-[0m[0m vpc_id                 = "vpc-061bfa5d8d18723d3" [90m-> null[0m[0m
        [90m# (1 unchanged attribute hidden)[0m[0m
    }

[1m  # aws_subnet.tier["app"][0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_subnet" "tier" {
      [31m-[0m[0m arn                                            = "arn:aws:ec2:us-east-1:563364225515:subnet/subnet-0547daca322b60ba9" [90m-> null[0m[0m
      [31m-[0m[0m assign_ipv6_address_on_creation                = false [90m-> null[0m[0m
      [31m-[0m[0m availability_zone                              = "us-east-1a" [90m-> null[0m[0m
      [31m-[0m[0m availability_zone_id                           = "use1-az1" [90m-> null[0m[0m
      [31m-[0m[0m cidr_block                                     = "10.40.1.0/24" [90m-> null[0m[0m
      [31m-[0m[0m enable_dns64                                   = false [90m-> null[0m[0m
      [31m-[0m[0m enable_lni_at_device_index                     = 0 [90m-> null[0m[0m
      [31m-[0m[0m enable_resource_name_dns_a_record_on_launch    = false [90m-> null[0m[0m
      [31m-[0m[0m enable_resource_name_dns_aaaa_record_on_launch = false [90m-> null[0m[0m
      [31m-[0m[0m id                                             = "subnet-0547daca322b60ba9" [90m-> null[0m[0m
      [31m-[0m[0m ipv6_native                                    = false [90m-> null[0m[0m
      [31m-[0m[0m map_customer_owned_ip_on_launch                = false [90m-> null[0m[0m
      [31m-[0m[0m map_public_ip_on_launch                        = false [90m-> null[0m[0m
      [31m-[0m[0m owner_id                                       = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m private_dns_hostname_type_on_launch            = "ip-name" [90m-> null[0m[0m
      [31m-[0m[0m tags                                           = {
          [31m-[0m[0m "Name" = "net-lab-s12022141-app"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all                                       = {
          [31m-[0m[0m "Name"    = "net-lab-s12022141-app"
          [31m-[0m[0m "project" = "net-lab"
          [31m-[0m[0m "session" = "s12022141"
        } [90m-> null[0m[0m
      [31m-[0m[0m vpc_id                                         = "vpc-061bfa5d8d18723d3" [90m-> null[0m[0m
        [90m# (4 unchanged attributes hidden)[0m[0m
    }

[1m  # aws_subnet.tier["db"][0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_subnet" "tier" {
      [31m-[0m[0m arn                                            = "arn:aws:ec2:us-east-1:563364225515:subnet/subnet-0eb73aaec67fc00c5" [90m-> null[0m[0m
      [31m-[0m[0m assign_ipv6_address_on_creation                = false [90m-> null[0m[0m
      [31m-[0m[0m availability_zone                              = "us-east-1a" [90m-> null[0m[0m
      [31m-[0m[0m availability_zone_id                           = "use1-az1" [90m-> null[0m[0m
      [31m-[0m[0m cidr_block                                     = "10.40.2.0/24" [90m-> null[0m[0m
      [31m-[0m[0m enable_dns64                                   = false [90m-> null[0m[0m
      [31m-[0m[0m enable_lni_at_device_index                     = 0 [90m-> null[0m[0m
      [31m-[0m[0m enable_resource_name_dns_a_record_on_launch    = false [90m-> null[0m[0m
      [31m-[0m[0m enable_resource_name_dns_aaaa_record_on_launch = false [90m-> null[0m[0m
      [31m-[0m[0m id                                             = "subnet-0eb73aaec67fc00c5" [90m-> null[0m[0m
      [31m-[0m[0m ipv6_native                                    = false [90m-> null[0m[0m
      [31m-[0m[0m map_customer_owned_ip_on_launch                = false [90m-> null[0m[0m
      [31m-[0m[0m map_public_ip_on_launch                        = false [90m-> null[0m[0m
      [31m-[0m[0m owner_id                                       = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m private_dns_hostname_type_on_launch            = "ip-name" [90m-> null[0m[0m
      [31m-[0m[0m tags                                           = {
          [31m-[0m[0m "Name" = "net-lab-s12022141-db"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all                                       = {
          [31m-[0m[0m "Name"    = "net-lab-s12022141-db"
          [31m-[0m[0m "project" = "net-lab"
          [31m-[0m[0m "session" = "s12022141"
        } [90m-> null[0m[0m
      [31m-[0m[0m vpc_id                                         = "vpc-061bfa5d8d18723d3" [90m-> null[0m[0m
        [90m# (4 unchanged attributes hidden)[0m[0m
    }

[1m  # aws_subnet.tier["web"][0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_subnet" "tier" {
      [31m-[0m[0m arn                                            = "arn:aws:ec2:us-east-1:563364225515:subnet/subnet-005a8a42683e2ca19" [90m-> null[0m[0m
      [31m-[0m[0m assign_ipv6_address_on_creation                = false [90m-> null[0m[0m
      [31m-[0m[0m availability_zone                              = "us-east-1a" [90m-> null[0m[0m
      [31m-[0m[0m availability_zone_id                           = "use1-az1" [90m-> null[0m[0m
      [31m-[0m[0m cidr_block                                     = "10.40.0.0/24" [90m-> null[0m[0m
      [31m-[0m[0m enable_dns64                                   = false [90m-> null[0m[0m
      [31m-[0m[0m enable_lni_at_device_index                     = 0 [90m-> null[0m[0m
      [31m-[0m[0m enable_resource_name_dns_a_record_on_launch    = false [90m-> null[0m[0m
      [31m-[0m[0m enable_resource_name_dns_aaaa_record_on_launch = false [90m-> null[0m[0m
      [31m-[0m[0m id                                             = "subnet-005a8a42683e2ca19" [90m-> null[0m[0m
      [31m-[0m[0m ipv6_native                                    = false [90m-> null[0m[0m
      [31m-[0m[0m map_customer_owned_ip_on_launch                = false [90m-> null[0m[0m
      [31m-[0m[0m map_public_ip_on_launch                        = true [90m-> null[0m[0m
      [31m-[0m[0m owner_id                                       = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m private_dns_hostname_type_on_launch            = "ip-name" [90m-> null[0m[0m
      [31m-[0m[0m tags                                           = {
          [31m-[0m[0m "Name" = "net-lab-s12022141-web"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all                                       = {
          [31m-[0m[0m "Name"    = "net-lab-s12022141-web"
          [31m-[0m[0m "project" = "net-lab"
          [31m-[0m[0m "session" = "s12022141"
        } [90m-> null[0m[0m
      [31m-[0m[0m vpc_id                                         = "vpc-061bfa5d8d18723d3" [90m-> null[0m[0m
        [90m# (4 unchanged attributes hidden)[0m[0m
    }

[1m  # aws_vpc.lab[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_vpc" "lab" {
      [31m-[0m[0m arn                                  = "arn:aws:ec2:us-east-1:563364225515:vpc/vpc-061bfa5d8d18723d3" [90m-> null[0m[0m
      [31m-[0m[0m assign_generated_ipv6_cidr_block     = false [90m-> null[0m[0m
      [31m-[0m[0m cidr_block                           = "10.40.0.0/16" [90m-> null[0m[0m
      [31m-[0m[0m default_network_acl_id               = "acl-095fe113fc781c55d" [90m-> null[0m[0m
      [31m-[0m[0m default_route_table_id               = "rtb-01929d36c456f4143" [90m-> null[0m[0m
      [31m-[0m[0m default_security_group_id            = "sg-0ab1ce2eae2d1ca0d" [90m-> null[0m[0m
      [31m-[0m[0m dhcp_options_id                      = "dopt-03f5f029e397be7d9" [90m-> null[0m[0m
      [31m-[0m[0m enable_dns_hostnames                 = true [90m-> null[0m[0m
      [31m-[0m[0m enable_dns_support                   = true [90m-> null[0m[0m
      [31m-[0m[0m enable_network_address_usage_metrics = false [90m-> null[0m[0m
      [31m-[0m[0m id                                   = "vpc-061bfa5d8d18723d3" [90m-> null[0m[0m
      [31m-[0m[0m instance_tenancy                     = "default" [90m-> null[0m[0m
      [31m-[0m[0m ipv6_netmask_length                  = 0 [90m-> null[0m[0m
      [31m-[0m[0m main_route_table_id                  = "rtb-01929d36c456f4143" [90m-> null[0m[0m
      [31m-[0m[0m owner_id                             = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m tags                                 = {
          [31m-[0m[0m "Name" = "net-lab-s12022141"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all                             = {
          [31m-[0m[0m "Name"    = "net-lab-s12022141"
          [31m-[0m[0m "project" = "net-lab"
          [31m-[0m[0m "session" = "s12022141"
        } [90m-> null[0m[0m
        [90m# (4 unchanged attributes hidden)[0m[0m
    }

[1m  # aws_vpc_security_group_egress_rule.all["app"][0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_vpc_security_group_egress_rule" "all" {
      [31m-[0m[0m arn                    = "arn:aws:ec2:us-east-1:563364225515:security-group-rule/sgr-0b3cc1debe3c5e002" [90m-> null[0m[0m
      [31m-[0m[0m cidr_ipv4              = "0.0.0.0/0" [90m-> null[0m[0m
      [31m-[0m[0m description            = "all outbound" [90m-> null[0m[0m
      [31m-[0m[0m id                     = "sgr-0b3cc1debe3c5e002" [90m-> null[0m[0m
      [31m-[0m[0m ip_protocol            = "-1" [90m-> null[0m[0m
      [31m-[0m[0m security_group_id      = "sg-07a98107805fc1a51" [90m-> null[0m[0m
      [31m-[0m[0m security_group_rule_id = "sgr-0b3cc1debe3c5e002" [90m-> null[0m[0m
      [31m-[0m[0m tags_all               = {
          [31m-[0m[0m "project" = "net-lab"
          [31m-[0m[0m "session" = "s12022141"
        } [90m-> null[0m[0m
    }

[1m  # aws_vpc_security_group_egress_rule.all["db"][0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_vpc_security_group_egress_rule" "all" {
      [31m-[0m[0m arn                    = "arn:aws:ec2:us-east-1:563364225515:security-group-rule/sgr-0e94d5c8c5c35779b" [90m-> null[0m[0m
      [31m-[0m[0m cidr_ipv4              = "0.0.0.0/0" [90m-> null[0m[0m
      [31m-[0m[0m description            = "all outbound" [90m-> null[0m[0m
      [31m-[0m[0m id                     = "sgr-0e94d5c8c5c35779b" [90m-> null[0m[0m
      [31m-[0m[0m ip_protocol            = "-1" [90m-> null[0m[0m
      [31m-[0m[0m security_group_id      = "sg-0a98f0b555223e838" [90m-> null[0m[0m
      [31m-[0m[0m security_group_rule_id = "sgr-0e94d5c8c5c35779b" [90m-> null[0m[0m
      [31m-[0m[0m tags_all               = {
          [31m-[0m[0m "project" = "net-lab"
          [31m-[0m[0m "session" = "s12022141"
        } [90m-> null[0m[0m
    }

[1m  # aws_vpc_security_group_egress_rule.all["web"][0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_vpc_security_group_egress_rule" "all" {
      [31m-[0m[0m arn                    = "arn:aws:ec2:us-east-1:563364225515:security-group-rule/sgr-0fa24133b95886b80" [90m-> null[0m[0m
      [31m-[0m[0m cidr_ipv4              = "0.0.0.0/0" [90m-> null[0m[0m
      [31m-[0m[0m description            = "all outbound" [90m-> null[0m[0m
      [31m-[0m[0m id                     = "sgr-0fa24133b95886b80" [90m-> null[0m[0m
      [31m-[0m[0m ip_protocol            = "-1" [90m-> null[0m[0m
      [31m-[0m[0m security_group_id      = "sg-0cba5c5dce3eef26d" [90m-> null[0m[0m
      [31m-[0m[0m security_group_rule_id = "sgr-0fa24133b95886b80" [90m-> null[0m[0m
      [31m-[0m[0m tags_all               = {
          [31m-[0m[0m "project" = "net-lab"
          [31m-[0m[0m "session" = "s12022141"
        } [90m-> null[0m[0m
    }

[1m  # aws_vpc_security_group_ingress_rule.app_service[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_vpc_security_group_ingress_rule" "app_service" {
      [31m-[0m[0m arn                          = "arn:aws:ec2:us-east-1:563364225515:security-group-rule/sgr-0237d7fa3a0963e52" [90m-> null[0m[0m
      [31m-[0m[0m description                  = "8080 from web" [90m-> null[0m[0m
      [31m-[0m[0m from_port                    = 8080 [90m-> null[0m[0m
      [31m-[0m[0m id                           = "sgr-0237d7fa3a0963e52" [90m-> null[0m[0m
      [31m-[0m[0m ip_protocol                  = "tcp" [90m-> null[0m[0m
      [31m-[0m[0m referenced_security_group_id = "sg-0cba5c5dce3eef26d" [90m-> null[0m[0m
      [31m-[0m[0m security_group_id            = "sg-07a98107805fc1a51" [90m-> null[0m[0m
      [31m-[0m[0m security_group_rule_id       = "sgr-0237d7fa3a0963e52" [90m-> null[0m[0m
      [31m-[0m[0m tags_all                     = {
          [31m-[0m[0m "project" = "net-lab"
          [31m-[0m[0m "session" = "s12022141"
        } [90m-> null[0m[0m
      [31m-[0m[0m to_port                      = 8080 [90m-> null[0m[0m
    }

[1m  # aws_vpc_security_group_ingress_rule.app_ssh[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_vpc_security_group_ingress_rule" "app_ssh" {
      [31m-[0m[0m arn                          = "arn:aws:ec2:us-east-1:563364225515:security-group-rule/sgr-04fa9068634d63bd3" [90m-> null[0m[0m
      [31m-[0m[0m description                  = "ssh from web" [90m-> null[0m[0m
      [31m-[0m[0m from_port                    = 22 [90m-> null[0m[0m
      [31m-[0m[0m id                           = "sgr-04fa9068634d63bd3" [90m-> null[0m[0m
      [31m-[0m[0m ip_protocol                  = "tcp" [90m-> null[0m[0m
      [31m-[0m[0m referenced_security_group_id = "sg-0cba5c5dce3eef26d" [90m-> null[0m[0m
      [31m-[0m[0m security_group_id            = "sg-07a98107805fc1a51" [90m-> null[0m[0m
      [31m-[0m[0m security_group_rule_id       = "sgr-04fa9068634d63bd3" [90m-> null[0m[0m
      [31m-[0m[0m tags_all                     = {
          [31m-[0m[0m "project" = "net-lab"
          [31m-[0m[0m "session" = "s12022141"
        } [90m-> null[0m[0m
      [31m-[0m[0m to_port                      = 22 [90m-> null[0m[0m
    }

[1m  # aws_vpc_security_group_ingress_rule.db_service[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_vpc_security_group_ingress_rule" "db_service" {
      [31m-[0m[0m arn                          = "arn:aws:ec2:us-east-1:563364225515:security-group-rule/sgr-00628f2ac3be314e1" [90m-> null[0m[0m
      [31m-[0m[0m description                  = "5432 from app" [90m-> null[0m[0m
      [31m-[0m[0m from_port                    = 5432 [90m-> null[0m[0m
      [31m-[0m[0m id                           = "sgr-00628f2ac3be314e1" [90m-> null[0m[0m
      [31m-[0m[0m ip_protocol                  = "tcp" [90m-> null[0m[0m
      [31m-[0m[0m referenced_security_group_id = "sg-07a98107805fc1a51" [90m-> null[0m[0m
      [31m-[0m[0m security_group_id            = "sg-0a98f0b555223e838" [90m-> null[0m[0m
      [31m-[0m[0m security_group_rule_id       = "sgr-00628f2ac3be314e1" [90m-> null[0m[0m
      [31m-[0m[0m tags_all                     = {
          [31m-[0m[0m "project" = "net-lab"
          [31m-[0m[0m "session" = "s12022141"
        } [90m-> null[0m[0m
      [31m-[0m[0m to_port                      = 5432 [90m-> null[0m[0m
    }

[1m  # aws_vpc_security_group_ingress_rule.db_ssh[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_vpc_security_group_ingress_rule" "db_ssh" {
      [31m-[0m[0m arn                          = "arn:aws:ec2:us-east-1:563364225515:security-group-rule/sgr-098e0d117a9672e22" [90m-> null[0m[0m
      [31m-[0m[0m description                  = "ssh from web" [90m-> null[0m[0m
      [31m-[0m[0m from_port                    = 22 [90m-> null[0m[0m
      [31m-[0m[0m id                           = "sgr-098e0d117a9672e22" [90m-> null[0m[0m
      [31m-[0m[0m ip_protocol                  = "tcp" [90m-> null[0m[0m
      [31m-[0m[0m referenced_security_group_id = "sg-0cba5c5dce3eef26d" [90m-> null[0m[0m
      [31m-[0m[0m security_group_id            = "sg-0a98f0b555223e838" [90m-> null[0m[0m
      [31m-[0m[0m security_group_rule_id       = "sgr-098e0d117a9672e22" [90m-> null[0m[0m
      [31m-[0m[0m tags_all                     = {
          [31m-[0m[0m "project" = "net-lab"
          [31m-[0m[0m "session" = "s12022141"
        } [90m-> null[0m[0m
      [31m-[0m[0m to_port                      = 22 [90m-> null[0m[0m
    }

[1m  # aws_vpc_security_group_ingress_rule.web_http[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_vpc_security_group_ingress_rule" "web_http" {
      [31m-[0m[0m arn                    = "arn:aws:ec2:us-east-1:563364225515:security-group-rule/sgr-0afe415ec77e77d09" [90m-> null[0m[0m
      [31m-[0m[0m cidr_ipv4              = "187.3.149.145/32" [90m-> null[0m[0m
      [31m-[0m[0m description            = "http from the operator" [90m-> null[0m[0m
      [31m-[0m[0m from_port              = 80 [90m-> null[0m[0m
      [31m-[0m[0m id                     = "sgr-0afe415ec77e77d09" [90m-> null[0m[0m
      [31m-[0m[0m ip_protocol            = "tcp" [90m-> null[0m[0m
      [31m-[0m[0m security_group_id      = "sg-0cba5c5dce3eef26d" [90m-> null[0m[0m
      [31m-[0m[0m security_group_rule_id = "sgr-0afe415ec77e77d09" [90m-> null[0m[0m
      [31m-[0m[0m tags_all               = {
          [31m-[0m[0m "project" = "net-lab"
          [31m-[0m[0m "session" = "s12022141"
        } [90m-> null[0m[0m
      [31m-[0m[0m to_port                = 80 [90m-> null[0m[0m
    }

[1m  # aws_vpc_security_group_ingress_rule.web_ssh[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_vpc_security_group_ingress_rule" "web_ssh" {
      [31m-[0m[0m arn                    = "arn:aws:ec2:us-east-1:563364225515:security-group-rule/sgr-0d13a16f638899036" [90m-> null[0m[0m
      [31m-[0m[0m cidr_ipv4              = "187.3.149.145/32" [90m-> null[0m[0m
      [31m-[0m[0m description            = "ssh from the operator" [90m-> null[0m[0m
      [31m-[0m[0m from_port              = 22 [90m-> null[0m[0m
      [31m-[0m[0m id                     = "sgr-0d13a16f638899036" [90m-> null[0m[0m
      [31m-[0m[0m ip_protocol            = "tcp" [90m-> null[0m[0m
      [31m-[0m[0m security_group_id      = "sg-0cba5c5dce3eef26d" [90m-> null[0m[0m
      [31m-[0m[0m security_group_rule_id = "sgr-0d13a16f638899036" [90m-> null[0m[0m
      [31m-[0m[0m tags_all               = {
          [31m-[0m[0m "project" = "net-lab"
          [31m-[0m[0m "session" = "s12022141"
        } [90m-> null[0m[0m
      [31m-[0m[0m to_port                = 22 [90m-> null[0m[0m
    }

[1mPlan:[0m [0m0 to add, 0 to change, 27 to destroy.

Changes to Outputs:
  [31m-[0m[0m app_eni_id          = "eni-0690a662f05372c43" [90m-> null[0m[0m
  [31m-[0m[0m app_private_ip      = "10.40.1.10" [90m-> null[0m[0m
  [31m-[0m[0m app_sg_id           = "sg-07a98107805fc1a51" [90m-> null[0m[0m
  [31m-[0m[0m app_subnet_cidr     = "10.40.1.0/24" [90m-> null[0m[0m
  [31m-[0m[0m db_eni_id           = "eni-0d79ed9e9fa9f0e7c" [90m-> null[0m[0m
  [31m-[0m[0m db_instance_id      = "i-0828837938d900321" [90m-> null[0m[0m
  [31m-[0m[0m db_private_ip       = "10.40.2.10" [90m-> null[0m[0m
  [31m-[0m[0m db_route_table_id   = "rtb-0a4a5e5d0cc197422" [90m-> null[0m[0m
  [31m-[0m[0m db_sg_id            = "sg-0a98f0b555223e838" [90m-> null[0m[0m
  [31m-[0m[0m db_subnet_cidr      = "10.40.2.0/24" [90m-> null[0m[0m
  [31m-[0m[0m db_subnet_id        = "subnet-0eb73aaec67fc00c5" [90m-> null[0m[0m
  [31m-[0m[0m internet_gateway_id = "igw-055d991f273187c30" [90m-> null[0m[0m
  [31m-[0m[0m region              = "us-east-1" [90m-> null[0m[0m
  [31m-[0m[0m ssh_user            = "ubuntu" [90m-> null[0m[0m
  [31m-[0m[0m vpc_id              = "vpc-061bfa5d8d18723d3" [90m-> null[0m[0m
  [31m-[0m[0m web_eni_id          = "eni-00d0b82d27062e8dd" [90m-> null[0m[0m
  [31m-[0m[0m web_private_ip      = "10.40.0.10" [90m-> null[0m[0m
  [31m-[0m[0m web_public_ip       = "100.60.70.65" [90m-> null[0m[0m
  [31m-[0m[0m web_sg_id           = "sg-0cba5c5dce3eef26d" [90m-> null[0m[0m
  [31m-[0m[0m web_subnet_cidr     = "10.40.0.0/24" [90m-> null[0m[0m
[0m[1maws_route_table_association.private["db"]: Destroying... [id=rtbassoc-0c4b2fb35255e2434][0m[0m
[0m[1maws_route_table_association.web: Destroying... [id=rtbassoc-0e8220c4fd0196d26][0m[0m
[0m[1maws_vpc_security_group_egress_rule.all["app"]: Destroying... [id=sgr-0b3cc1debe3c5e002][0m[0m
[0m[1maws_route_table_association.private["app"]: Destroying... [id=rtbassoc-001a06d6521a6a66f][0m[0m
[0m[1maws_vpc_security_group_ingress_rule.web_http: Destroying... [id=sgr-0afe415ec77e77d09][0m[0m
[0m[1maws_vpc_security_group_egress_rule.all["web"]: Destroying... [id=sgr-0fa24133b95886b80][0m[0m
[0m[1maws_vpc_security_group_ingress_rule.db_service: Destroying... [id=sgr-00628f2ac3be314e1][0m[0m
[0m[1maws_vpc_security_group_ingress_rule.web_ssh: Destroying... [id=sgr-0d13a16f638899036][0m[0m
[0m[1maws_vpc_security_group_ingress_rule.app_ssh: Destroying... [id=sgr-04fa9068634d63bd3][0m[0m
[0m[1maws_vpc_security_group_ingress_rule.db_ssh: Destroying... [id=sgr-098e0d117a9672e22][0m[0m
[0m[1maws_vpc_security_group_egress_rule.all["app"]: Destruction complete after 1s[0m
[0m[1maws_vpc_security_group_ingress_rule.web_http: Destruction complete after 1s[0m
[0m[1maws_vpc_security_group_ingress_rule.db_service: Destruction complete after 1s[0m
[0m[1maws_vpc_security_group_ingress_rule.app_service: Destroying... [id=sgr-0237d7fa3a0963e52][0m[0m
[0m[1maws_vpc_security_group_ingress_rule.app_ssh: Destruction complete after 1s[0m
[0m[1maws_instance.host["app"]: Destroying... [id=i-0f548c1c5363866cc][0m[0m
[0m[1maws_instance.host["web"]: Destroying... [id=i-017f4e8f384830afc][0m[0m
[0m[1maws_vpc_security_group_ingress_rule.web_ssh: Destruction complete after 1s[0m
[0m[1maws_vpc_security_group_ingress_rule.db_ssh: Destruction complete after 1s[0m
[0m[1maws_vpc_security_group_egress_rule.all["db"]: Destroying... [id=sgr-0e94d5c8c5c35779b][0m[0m
[0m[1maws_instance.host["db"]: Destroying... [id=i-0828837938d900321][0m[0m
[0m[1maws_route_table_association.private["app"]: Destruction complete after 1s[0m
[0m[1maws_vpc_security_group_egress_rule.all["web"]: Destruction complete after 1s[0m
[0m[1maws_route_table_association.private["db"]: Destruction complete after 1s[0m
[0m[1maws_route_table.private["db"]: Destroying... [id=rtb-0a4a5e5d0cc197422][0m[0m
[0m[1maws_route_table.private["app"]: Destroying... [id=rtb-06c447a8585c8f800][0m[0m
[0m[1maws_vpc_security_group_ingress_rule.app_service: Destruction complete after 1s[0m
[0m[1maws_vpc_security_group_egress_rule.all["db"]: Destruction complete after 1s[0m
[0m[1maws_route_table_association.web: Destruction complete after 2s[0m
[0m[1maws_route_table.public: Destroying... [id=rtb-02db29d7089f2e3a1][0m[0m
[0m[1maws_route_table.private["db"]: Destruction complete after 1s[0m
[0m[1maws_route_table.private["app"]: Destruction complete after 1s[0m
[0m[1maws_route_table.public: Destruction complete after 1s[0m
[0m[1maws_internet_gateway.lab: Destroying... [id=igw-055d991f273187c30][0m[0m
[0m[1maws_instance.host["app"]: Still destroying... [id=i-0f548c1c5363866cc, 00m10s elapsed][0m[0m
[0m[1maws_instance.host["web"]: Still destroying... [id=i-017f4e8f384830afc, 00m10s elapsed][0m[0m
[0m[1maws_instance.host["db"]: Still destroying... [id=i-0828837938d900321, 00m10s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-055d991f273187c30, 00m10s elapsed][0m[0m
[0m[1maws_instance.host["app"]: Still destroying... [id=i-0f548c1c5363866cc, 00m20s elapsed][0m[0m
[0m[1maws_instance.host["web"]: Still destroying... [id=i-017f4e8f384830afc, 00m20s elapsed][0m[0m
[0m[1maws_instance.host["db"]: Still destroying... [id=i-0828837938d900321, 00m20s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Destruction complete after 19s[0m
[0m[1maws_instance.host["app"]: Still destroying... [id=i-0f548c1c5363866cc, 00m30s elapsed][0m[0m
[0m[1maws_instance.host["web"]: Still destroying... [id=i-017f4e8f384830afc, 00m30s elapsed][0m[0m
[0m[1maws_instance.host["db"]: Still destroying... [id=i-0828837938d900321, 00m30s elapsed][0m[0m
[0m[1maws_instance.host["db"]: Destruction complete after 32s[0m
[0m[1maws_instance.host["web"]: Destruction complete after 32s[0m
[0m[1maws_instance.host["app"]: Still destroying... [id=i-0f548c1c5363866cc, 00m40s elapsed][0m[0m
[0m[1maws_instance.host["app"]: Destruction complete after 42s[0m
[0m[1maws_key_pair.lab: Destroying... [id=net-lab-s12022141][0m[0m
[0m[1maws_subnet.tier["db"]: Destroying... [id=subnet-0eb73aaec67fc00c5][0m[0m
[0m[1maws_subnet.tier["web"]: Destroying... [id=subnet-005a8a42683e2ca19][0m[0m
[0m[1maws_subnet.tier["app"]: Destroying... [id=subnet-0547daca322b60ba9][0m[0m
[0m[1maws_security_group.tier["app"]: Destroying... [id=sg-07a98107805fc1a51][0m[0m
[0m[1maws_security_group.tier["web"]: Destroying... [id=sg-0cba5c5dce3eef26d][0m[0m
[0m[1maws_security_group.tier["db"]: Destroying... [id=sg-0a98f0b555223e838][0m[0m
[0m[1maws_key_pair.lab: Destruction complete after 0s[0m
[0m[1maws_subnet.tier["app"]: Destruction complete after 1s[0m
[0m[1maws_subnet.tier["db"]: Destruction complete after 1s[0m
[0m[1maws_subnet.tier["web"]: Destruction complete after 1s[0m
[0m[1maws_security_group.tier["app"]: Destruction complete after 1s[0m
[0m[1maws_security_group.tier["db"]: Destruction complete after 1s[0m
[0m[1maws_security_group.tier["web"]: Destruction complete after 1s[0m
[0m[1maws_vpc.lab: Destroying... [id=vpc-061bfa5d8d18723d3][0m[0m
[0m[1maws_vpc.lab: Destruction complete after 1s[0m
[0m[1m[32m
Destroy complete! Resources: 27 destroyed.[0m
00:59:45 Audit clean: nothing tagged project=net-lab remains.

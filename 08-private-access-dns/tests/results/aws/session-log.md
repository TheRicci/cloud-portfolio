20:17:50 Generated ephemeral SSH key at /c/Users/Ricci/Documents/GitHub/cloud-portfolio/08-private-access-dns/tests/.session/aws.key
20:17:52 Cloud: aws   Region: us-east-1
20:17:52 Estimated cost: about $0.05 per hour (two small VMs, one interface endpoint at $0.01 per hour, one public IPv4 address). Unverified.
20:17:53 Hard time limit: 60 minutes.
20:19:39 Waiting for SSH and cloud-init on the jump host and the private host
20:19:52 Baseline: every check must pass before any drill (waits for roles and DNS to settle)
1   client  dns-private-service    expect=private  got=public      fail
2   jump    dns-private-service    expect=private  got=public      fail
3   runner  dns-private-service    expect=public   got=public      pass
4   client  service-call           expect=ok       got=timeout     fail
5   client  data-read              expect=ok       got=ok          pass
6   client  data-denied            expect=denied   got=denied      pass
7   client  dns-gateway            expect=public   got=public      pass
8   client  unlisted-service       expect=timeout  got=timeout     pass
9   client  egress                 expect=timeout  got=timeout     pass
10  jump    egress                 expect=open     got=open        pass
11  runner  anon-access            expect=denied   got=denied      pass
3 of 11 checks failed (baseline)
1   client  dns-private-service    expect=private  got=public      fail
2   jump    dns-private-service    expect=private  got=public      fail
3   runner  dns-private-service    expect=public   got=public      pass
4   client  service-call           expect=ok       got=timeout     fail
5   client  data-read              expect=ok       got=ok          pass
6   client  data-denied            expect=denied   got=denied      pass
7   client  dns-gateway            expect=public   got=public      pass
8   client  unlisted-service       expect=timeout  got=timeout     pass
9   client  egress                 expect=timeout  got=timeout     pass
10  jump    egress                 expect=open     got=open        pass
11  runner  anon-access            expect=denied   got=denied      pass
3 of 11 checks failed (baseline)
1   client  dns-private-service    expect=private  got=private     pass
2   jump    dns-private-service    expect=private  got=private     pass
3   runner  dns-private-service    expect=public   got=public      pass
4   client  service-call           expect=ok       got=timeout     fail
5   client  data-read              expect=ok       got=ok          pass
6   client  data-denied            expect=denied   got=denied      pass
7   client  dns-gateway            expect=public   got=public      pass
8   client  unlisted-service       expect=timeout  got=timeout     pass
9   client  egress                 expect=timeout  got=timeout     pass
10  jump    egress                 expect=open     got=open        pass
11  runner  anon-access            expect=denied   got=denied      pass
1 of 11 checks failed (baseline)
1   client  dns-private-service    expect=private  got=private     pass
2   jump    dns-private-service    expect=private  got=private     pass
3   runner  dns-private-service    expect=public   got=public      pass
4   client  service-call           expect=ok       got=ok          pass
5   client  data-read              expect=ok       got=ok          pass
6   client  data-denied            expect=denied   got=denied      pass
7   client  dns-gateway            expect=public   got=public      pass
8   client  unlisted-service       expect=timeout  got=timeout     pass
9   client  egress                 expect=timeout  got=timeout     pass
10  jump    egress                 expect=open     got=open        pass
11  runner  anon-access            expect=denied   got=denied      pass
0 of 11 checks failed (baseline)
20:24:26 PASS: baseline is fully green
20:24:27 Drill dns-off: break
1   client  dns-private-service    expect=private  got=public      fail
2   jump    dns-private-service    expect=private  got=public      fail
3   runner  dns-private-service    expect=public   got=public      pass
4   client  service-call           expect=ok       got=timeout     fail
5   client  data-read              expect=ok       got=ok          pass
6   client  data-denied            expect=denied   got=denied      pass
7   client  dns-gateway            expect=public   got=public      pass
8   client  unlisted-service       expect=timeout  got=timeout     pass
9   client  egress                 expect=timeout  got=timeout     pass
10  jump    egress                 expect=open     got=open        pass
11  runner  anon-access            expect=denied   got=denied      pass
3 of 11 checks failed (drill-dns-off)
20:26:40 PASS: drill dns-off: the checks caught exactly the expected rows
20:26:47 PASS: drill dns-off: the diagnosis names the cause (diag-dns-off.txt)
20:26:48 Drill dns-off: restore
1   client  dns-private-service    expect=private  got=private     pass
2   jump    dns-private-service    expect=private  got=private     pass
3   runner  dns-private-service    expect=public   got=public      pass
4   client  service-call           expect=ok       got=ok          pass
5   client  data-read              expect=ok       got=ok          pass
6   client  data-denied            expect=denied   got=denied      pass
7   client  dns-gateway            expect=public   got=public      pass
8   client  unlisted-service       expect=timeout  got=timeout     pass
9   client  egress                 expect=timeout  got=timeout     pass
10  jump    egress                 expect=open     got=open        pass
11  runner  anon-access            expect=denied   got=denied      pass
0 of 11 checks failed (after-dns-off)
20:29:03 PASS: drill dns-off: restored and every check passes again
20:29:05 Drill path-gone: break
1   client  dns-private-service    expect=private  got=private     pass
2   jump    dns-private-service    expect=private  got=private     pass
3   runner  dns-private-service    expect=public   got=public      pass
4   client  service-call           expect=ok       got=ok          pass
5   client  data-read              expect=ok       got=timeout     fail
6   client  data-denied            expect=denied   got=timeout     fail
7   client  dns-gateway            expect=public   got=public      pass
8   client  unlisted-service       expect=timeout  got=timeout     pass
9   client  egress                 expect=timeout  got=timeout     pass
10  jump    egress                 expect=open     got=open        pass
11  runner  anon-access            expect=denied   got=denied      pass
2 of 11 checks failed (drill-path-gone)
20:32:15 PASS: drill path-gone: the checks caught exactly the expected rows
20:32:23 PASS: drill path-gone: the diagnosis names the cause (diag-path-gone.txt)
20:32:23 Drill path-gone: restore
1   client  dns-private-service    expect=private  got=private     pass
2   jump    dns-private-service    expect=private  got=private     pass
3   runner  dns-private-service    expect=public   got=public      pass
4   client  service-call           expect=ok       got=ok          pass
5   client  data-read              expect=ok       got=ok          pass
6   client  data-denied            expect=denied   got=denied      pass
7   client  dns-gateway            expect=public   got=public      pass
8   client  unlisted-service       expect=timeout  got=timeout     pass
9   client  egress                 expect=timeout  got=timeout     pass
10  jump    egress                 expect=open     got=open        pass
11  runner  anon-access            expect=denied   got=denied      pass
0 of 11 checks failed (after-path-gone)
20:33:33 PASS: drill path-gone: restored and every check passes again
20:33:34 Drill firewall: break
1   client  dns-private-service    expect=private  got=private     pass
2   jump    dns-private-service    expect=private  got=private     pass
3   runner  dns-private-service    expect=public   got=public      pass
4   client  service-call           expect=ok       got=timeout     fail
5   client  data-read              expect=ok       got=ok          pass
6   client  data-denied            expect=denied   got=denied      pass
7   client  dns-gateway            expect=public   got=public      pass
8   client  unlisted-service       expect=timeout  got=timeout     pass
9   client  egress                 expect=timeout  got=timeout     pass
10  jump    egress                 expect=open     got=open        pass
11  runner  anon-access            expect=denied   got=denied      pass
1 of 11 checks failed (drill-firewall)
20:34:54 PASS: drill firewall: the checks caught exactly the expected rows
20:35:02 PASS: drill firewall: the diagnosis names the cause (diag-firewall.txt)
20:35:02 Drill firewall: restore
1   client  dns-private-service    expect=private  got=private     pass
2   jump    dns-private-service    expect=private  got=private     pass
3   runner  dns-private-service    expect=public   got=public      pass
4   client  service-call           expect=ok       got=ok          pass
5   client  data-read              expect=ok       got=ok          pass
6   client  data-denied            expect=denied   got=denied      pass
7   client  dns-gateway            expect=public   got=public      pass
8   client  unlisted-service       expect=timeout  got=timeout     pass
9   client  egress                 expect=timeout  got=timeout     pass
10  jump    egress                 expect=open     got=open        pass
11  runner  anon-access            expect=denied   got=denied      pass
0 of 11 checks failed (after-firewall)
20:36:12 PASS: drill firewall: restored and every check passes again
20:36:14 Session finished with 0 failure(s). Teardown and the leftover audit run now.
20:36:14 Tearing down
20:36:15 Restoring dns-off-aws.sh
20:36:24 Restoring firewall-aws.sh
20:36:33 Restoring path-gone-aws.sh
[0m[1mrandom_string.suffix: Refreshing state... [id=i1vw2l][0m
[0m[1mdata.aws_ssm_parameter.al2023: Reading...[0m[0m
[0m[1mdata.aws_iam_policy_document.ec2_assume: Reading...[0m[0m
[0m[1mdata.aws_availability_zones.available: Reading...[0m[0m
[0m[1maws_key_pair.lab: Refreshing state... [id=pa-lab-s12061717][0m
[0m[1maws_vpc.lab: Refreshing state... [id=vpc-0280bcbfc1d542378][0m
[0m[1maws_s3_bucket.lab: Refreshing state... [id=pa-lab-s12061717-i1vw2l][0m
[0m[1mdata.aws_iam_policy_document.ec2_assume: Read complete after 0s [id=2851119427][0m
[0m[1maws_iam_role.client: Refreshing state... [id=pa-lab-s12061717-client][0m
[0m[1mdata.aws_availability_zones.available: Read complete after 1s [id=us-east-1][0m
[0m[1mdata.aws_ssm_parameter.al2023: Read complete after 1s [id=/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64][0m
[0m[1maws_iam_instance_profile.client: Refreshing state... [id=pa-lab-s12061717-client][0m
[0m[1maws_route_table.private: Refreshing state... [id=rtb-086dc4778eb9c5d09][0m
[0m[1maws_internet_gateway.lab: Refreshing state... [id=igw-0bbf120726552e362][0m
[0m[1maws_subnet.public: Refreshing state... [id=subnet-089f9b49dd641c2b3][0m
[0m[1maws_security_group.endpoint: Refreshing state... [id=sg-02c3406bc68aa4733][0m
[0m[1maws_subnet.private: Refreshing state... [id=subnet-0cccf78810ce57ff1][0m
[0m[1maws_security_group.jump: Refreshing state... [id=sg-0399d8ede2c0fcc54][0m
[0m[1maws_route_table.public: Refreshing state... [id=rtb-0808edcc9f2bb5541][0m
[0m[1maws_vpc_endpoint.s3: Refreshing state... [id=vpce-058c079c7c21bf859][0m
[0m[1maws_vpc_security_group_ingress_rule.endpoint_https: Refreshing state... [id=sgr-05e843b1022512077][0m
[0m[1maws_s3_bucket_public_access_block.lab: Refreshing state... [id=pa-lab-s12061717-i1vw2l][0m
[0m[1maws_s3_object.allowed: Refreshing state... [id=allowed/hello.txt][0m
[0m[1mdata.aws_iam_policy_document.client: Reading...[0m[0m
[0m[1maws_s3_object.secret: Refreshing state... [id=secret/hello.txt][0m
[0m[1mdata.aws_iam_policy_document.client: Read complete after 0s [id=4247174682][0m
[0m[1maws_iam_role_policy.client: Refreshing state... [id=pa-lab-s12061717-client:allowed-prefix-only][0m
[0m[1maws_route_table_association.private: Refreshing state... [id=rtbassoc-0f29108adce9dc53b][0m
[0m[1maws_vpc_endpoint.sts: Refreshing state... [id=vpce-0ab3a60b30af20cf6][0m
[0m[1maws_security_group.client: Refreshing state... [id=sg-0179ded41679192e4][0m
[0m[1maws_instance.jump: Refreshing state... [id=i-02cafae65c96107be][0m
[0m[1maws_route_table_association.public: Refreshing state... [id=rtbassoc-09af7c0b835ac14ed][0m
[0m[1maws_instance.client: Refreshing state... [id=i-017a0b270964cd513][0m

Terraform used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
  [31m-[0m destroy[0m

Terraform will perform the following actions:

[1m  # aws_iam_instance_profile.client[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_iam_instance_profile" "client" {
      [31m-[0m[0m arn         = "arn:aws:iam::563364225515:instance-profile/pa-lab-s12061717-client" [90m-> null[0m[0m
      [31m-[0m[0m create_date = "2026-12-06T20:18:10Z" [90m-> null[0m[0m
      [31m-[0m[0m id          = "pa-lab-s12061717-client" [90m-> null[0m[0m
      [31m-[0m[0m name        = "pa-lab-s12061717-client" [90m-> null[0m[0m
      [31m-[0m[0m path        = "/" [90m-> null[0m[0m
      [31m-[0m[0m role        = "pa-lab-s12061717-client" [90m-> null[0m[0m
      [31m-[0m[0m tags        = {} [90m-> null[0m[0m
      [31m-[0m[0m tags_all    = {
          [31m-[0m[0m "project" = "pa-lab"
          [31m-[0m[0m "session" = "s12061717"
        } [90m-> null[0m[0m
      [31m-[0m[0m unique_id   = "AIPAYGKY74HVTEBJFFUIZ" [90m-> null[0m[0m
        [90m# (1 unchanged attribute hidden)[0m[0m
    }

[1m  # aws_iam_role.client[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_iam_role" "client" {
      [31m-[0m[0m arn                   = "arn:aws:iam::563364225515:role/pa-lab-s12061717-client" [90m-> null[0m[0m
      [31m-[0m[0m assume_role_policy    = jsonencode(
            {
              [31m-[0m[0m Statement = [
                  [31m-[0m[0m {
                      [31m-[0m[0m Action    = "sts:AssumeRole"
                      [31m-[0m[0m Effect    = "Allow"
                      [31m-[0m[0m Principal = {
                          [31m-[0m[0m Service = "ec2.amazonaws.com"
                        }
                    },
                ]
              [31m-[0m[0m Version   = "2012-10-17"
            }
        ) [90m-> null[0m[0m
      [31m-[0m[0m create_date           = "2026-12-06T20:18:10Z" [90m-> null[0m[0m
      [31m-[0m[0m force_detach_policies = false [90m-> null[0m[0m
      [31m-[0m[0m id                    = "pa-lab-s12061717-client" [90m-> null[0m[0m
      [31m-[0m[0m managed_policy_arns   = [] [90m-> null[0m[0m
      [31m-[0m[0m max_session_duration  = 3600 [90m-> null[0m[0m
      [31m-[0m[0m name                  = "pa-lab-s12061717-client" [90m-> null[0m[0m
      [31m-[0m[0m path                  = "/" [90m-> null[0m[0m
      [31m-[0m[0m tags                  = {} [90m-> null[0m[0m
      [31m-[0m[0m tags_all              = {
          [31m-[0m[0m "project" = "pa-lab"
          [31m-[0m[0m "session" = "s12061717"
        } [90m-> null[0m[0m
      [31m-[0m[0m unique_id             = "AROAYGKY74HV6ADZGGHLP" [90m-> null[0m[0m
        [90m# (3 unchanged attributes hidden)[0m[0m

      [31m-[0m[0m inline_policy {
          [31m-[0m[0m name   = "allowed-prefix-only" [90m-> null[0m[0m
          [31m-[0m[0m policy = jsonencode(
                {
                  [31m-[0m[0m Statement = [
                      [31m-[0m[0m {
                          [31m-[0m[0m Action   = "s3:GetObject"
                          [31m-[0m[0m Effect   = "Allow"
                          [31m-[0m[0m Resource = "arn:aws:s3:::pa-lab-s12061717-i1vw2l/allowed/*"
                        },
                      [31m-[0m[0m {
                          [31m-[0m[0m Action    = "s3:ListBucket"
                          [31m-[0m[0m Condition = {
                              [31m-[0m[0m StringLike = {
                                  [31m-[0m[0m "s3:prefix" = "allowed/*"
                                }
                            }
                          [31m-[0m[0m Effect    = "Allow"
                          [31m-[0m[0m Resource  = "arn:aws:s3:::pa-lab-s12061717-i1vw2l"
                        },
                    ]
                  [31m-[0m[0m Version   = "2012-10-17"
                }
            ) [90m-> null[0m[0m
        }
    }

[1m  # aws_iam_role_policy.client[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_iam_role_policy" "client" {
      [31m-[0m[0m id          = "pa-lab-s12061717-client:allowed-prefix-only" [90m-> null[0m[0m
      [31m-[0m[0m name        = "allowed-prefix-only" [90m-> null[0m[0m
      [31m-[0m[0m policy      = jsonencode(
            {
              [31m-[0m[0m Statement = [
                  [31m-[0m[0m {
                      [31m-[0m[0m Action   = "s3:GetObject"
                      [31m-[0m[0m Effect   = "Allow"
                      [31m-[0m[0m Resource = "arn:aws:s3:::pa-lab-s12061717-i1vw2l/allowed/*"
                    },
                  [31m-[0m[0m {
                      [31m-[0m[0m Action    = "s3:ListBucket"
                      [31m-[0m[0m Condition = {
                          [31m-[0m[0m StringLike = {
                              [31m-[0m[0m "s3:prefix" = "allowed/*"
                            }
                        }
                      [31m-[0m[0m Effect    = "Allow"
                      [31m-[0m[0m Resource  = "arn:aws:s3:::pa-lab-s12061717-i1vw2l"
                    },
                ]
              [31m-[0m[0m Version   = "2012-10-17"
            }
        ) [90m-> null[0m[0m
      [31m-[0m[0m role        = "pa-lab-s12061717-client" [90m-> null[0m[0m
        [90m# (1 unchanged attribute hidden)[0m[0m
    }

[1m  # aws_instance.client[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_instance" "client" {
      [31m-[0m[0m ami                                  = (sensitive value) [90m-> null[0m[0m
      [31m-[0m[0m arn                                  = "arn:aws:ec2:us-east-1:563364225515:instance/i-017a0b270964cd513" [90m-> null[0m[0m
      [31m-[0m[0m associate_public_ip_address          = false [90m-> null[0m[0m
      [31m-[0m[0m availability_zone                    = "us-east-1a" [90m-> null[0m[0m
      [31m-[0m[0m cpu_core_count                       = 1 [90m-> null[0m[0m
      [31m-[0m[0m cpu_threads_per_core                 = 2 [90m-> null[0m[0m
      [31m-[0m[0m disable_api_stop                     = false [90m-> null[0m[0m
      [31m-[0m[0m disable_api_termination              = false [90m-> null[0m[0m
      [31m-[0m[0m ebs_optimized                        = false [90m-> null[0m[0m
      [31m-[0m[0m get_password_data                    = false [90m-> null[0m[0m
      [31m-[0m[0m hibernation                          = false [90m-> null[0m[0m
      [31m-[0m[0m iam_instance_profile                 = "pa-lab-s12061717-client" [90m-> null[0m[0m
      [31m-[0m[0m id                                   = "i-017a0b270964cd513" [90m-> null[0m[0m
      [31m-[0m[0m instance_initiated_shutdown_behavior = "stop" [90m-> null[0m[0m
      [31m-[0m[0m instance_state                       = "running" [90m-> null[0m[0m
      [31m-[0m[0m instance_type                        = "t3.micro" [90m-> null[0m[0m
      [31m-[0m[0m ipv6_address_count                   = 0 [90m-> null[0m[0m
      [31m-[0m[0m ipv6_addresses                       = [] [90m-> null[0m[0m
      [31m-[0m[0m key_name                             = "pa-lab-s12061717" [90m-> null[0m[0m
      [31m-[0m[0m monitoring                           = false [90m-> null[0m[0m
      [31m-[0m[0m placement_partition_number           = 0 [90m-> null[0m[0m
      [31m-[0m[0m primary_network_interface_id         = "eni-0d03e112854de35a7" [90m-> null[0m[0m
      [31m-[0m[0m private_dns                          = "ip-10-50-1-87.ec2.internal" [90m-> null[0m[0m
      [31m-[0m[0m private_ip                           = "10.50.1.87" [90m-> null[0m[0m
      [31m-[0m[0m secondary_private_ips                = [] [90m-> null[0m[0m
      [31m-[0m[0m security_groups                      = [] [90m-> null[0m[0m
      [31m-[0m[0m source_dest_check                    = true [90m-> null[0m[0m
      [31m-[0m[0m subnet_id                            = "subnet-0cccf78810ce57ff1" [90m-> null[0m[0m
      [31m-[0m[0m tags                                 = {
          [31m-[0m[0m "Name" = "pa-lab-s12061717-client"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all                             = {
          [31m-[0m[0m "Name"    = "pa-lab-s12061717-client"
          [31m-[0m[0m "project" = "pa-lab"
          [31m-[0m[0m "session" = "s12061717"
        } [90m-> null[0m[0m
      [31m-[0m[0m tenancy                              = "default" [90m-> null[0m[0m
      [31m-[0m[0m user_data_replace_on_change          = false [90m-> null[0m[0m
      [31m-[0m[0m vpc_security_group_ids               = [
          [31m-[0m[0m "sg-0179ded41679192e4",
        ] [90m-> null[0m[0m
        [90m# (8 unchanged attributes hidden)[0m[0m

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
          [31m-[0m[0m device_name           = "/dev/xvda" [90m-> null[0m[0m
          [31m-[0m[0m encrypted             = true [90m-> null[0m[0m
          [31m-[0m[0m iops                  = 3000 [90m-> null[0m[0m
          [31m-[0m[0m kms_key_id            = "arn:aws:kms:us-east-1:563364225515:key/2aec216f-1cd2-4ae2-9a72-b24473149cb5" [90m-> null[0m[0m
          [31m-[0m[0m tags                  = {} [90m-> null[0m[0m
          [31m-[0m[0m tags_all              = {
              [31m-[0m[0m "project" = "pa-lab"
              [31m-[0m[0m "session" = "s12061717"
            } [90m-> null[0m[0m
          [31m-[0m[0m throughput            = 125 [90m-> null[0m[0m
          [31m-[0m[0m volume_id             = "vol-084d9ecb0d3b74442" [90m-> null[0m[0m
          [31m-[0m[0m volume_size           = 8 [90m-> null[0m[0m
          [31m-[0m[0m volume_type           = "gp3" [90m-> null[0m[0m
        }
    }

[1m  # aws_instance.jump[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_instance" "jump" {
      [31m-[0m[0m ami                                  = (sensitive value) [90m-> null[0m[0m
      [31m-[0m[0m arn                                  = "arn:aws:ec2:us-east-1:563364225515:instance/i-02cafae65c96107be" [90m-> null[0m[0m
      [31m-[0m[0m associate_public_ip_address          = true [90m-> null[0m[0m
      [31m-[0m[0m availability_zone                    = "us-east-1a" [90m-> null[0m[0m
      [31m-[0m[0m cpu_core_count                       = 1 [90m-> null[0m[0m
      [31m-[0m[0m cpu_threads_per_core                 = 2 [90m-> null[0m[0m
      [31m-[0m[0m disable_api_stop                     = false [90m-> null[0m[0m
      [31m-[0m[0m disable_api_termination              = false [90m-> null[0m[0m
      [31m-[0m[0m ebs_optimized                        = false [90m-> null[0m[0m
      [31m-[0m[0m get_password_data                    = false [90m-> null[0m[0m
      [31m-[0m[0m hibernation                          = false [90m-> null[0m[0m
      [31m-[0m[0m id                                   = "i-02cafae65c96107be" [90m-> null[0m[0m
      [31m-[0m[0m instance_initiated_shutdown_behavior = "stop" [90m-> null[0m[0m
      [31m-[0m[0m instance_state                       = "running" [90m-> null[0m[0m
      [31m-[0m[0m instance_type                        = "t3.micro" [90m-> null[0m[0m
      [31m-[0m[0m ipv6_address_count                   = 0 [90m-> null[0m[0m
      [31m-[0m[0m ipv6_addresses                       = [] [90m-> null[0m[0m
      [31m-[0m[0m key_name                             = "pa-lab-s12061717" [90m-> null[0m[0m
      [31m-[0m[0m monitoring                           = false [90m-> null[0m[0m
      [31m-[0m[0m placement_partition_number           = 0 [90m-> null[0m[0m
      [31m-[0m[0m primary_network_interface_id         = "eni-0d783dbb40ed2b48d" [90m-> null[0m[0m
      [31m-[0m[0m private_dns                          = "ip-10-50-0-245.ec2.internal" [90m-> null[0m[0m
      [31m-[0m[0m private_ip                           = "10.50.0.245" [90m-> null[0m[0m
      [31m-[0m[0m public_dns                           = "ec2-98-92-88-63.compute-1.amazonaws.com" [90m-> null[0m[0m
      [31m-[0m[0m public_ip                            = "98.92.88.63" [90m-> null[0m[0m
      [31m-[0m[0m secondary_private_ips                = [] [90m-> null[0m[0m
      [31m-[0m[0m security_groups                      = [] [90m-> null[0m[0m
      [31m-[0m[0m source_dest_check                    = true [90m-> null[0m[0m
      [31m-[0m[0m subnet_id                            = "subnet-089f9b49dd641c2b3" [90m-> null[0m[0m
      [31m-[0m[0m tags                                 = {
          [31m-[0m[0m "Name" = "pa-lab-s12061717-jump"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all                             = {
          [31m-[0m[0m "Name"    = "pa-lab-s12061717-jump"
          [31m-[0m[0m "project" = "pa-lab"
          [31m-[0m[0m "session" = "s12061717"
        } [90m-> null[0m[0m
      [31m-[0m[0m tenancy                              = "default" [90m-> null[0m[0m
      [31m-[0m[0m user_data_replace_on_change          = false [90m-> null[0m[0m
      [31m-[0m[0m vpc_security_group_ids               = [
          [31m-[0m[0m "sg-0399d8ede2c0fcc54",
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
          [31m-[0m[0m device_name           = "/dev/xvda" [90m-> null[0m[0m
          [31m-[0m[0m encrypted             = true [90m-> null[0m[0m
          [31m-[0m[0m iops                  = 3000 [90m-> null[0m[0m
          [31m-[0m[0m kms_key_id            = "arn:aws:kms:us-east-1:563364225515:key/2aec216f-1cd2-4ae2-9a72-b24473149cb5" [90m-> null[0m[0m
          [31m-[0m[0m tags                  = {} [90m-> null[0m[0m
          [31m-[0m[0m tags_all              = {
              [31m-[0m[0m "project" = "pa-lab"
              [31m-[0m[0m "session" = "s12061717"
            } [90m-> null[0m[0m
          [31m-[0m[0m throughput            = 125 [90m-> null[0m[0m
          [31m-[0m[0m volume_id             = "vol-0bcfa34bc00bb0e3f" [90m-> null[0m[0m
          [31m-[0m[0m volume_size           = 8 [90m-> null[0m[0m
          [31m-[0m[0m volume_type           = "gp3" [90m-> null[0m[0m
        }
    }

[1m  # aws_internet_gateway.lab[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_internet_gateway" "lab" {
      [31m-[0m[0m arn      = "arn:aws:ec2:us-east-1:563364225515:internet-gateway/igw-0bbf120726552e362" [90m-> null[0m[0m
      [31m-[0m[0m id       = "igw-0bbf120726552e362" [90m-> null[0m[0m
      [31m-[0m[0m owner_id = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m tags     = {
          [31m-[0m[0m "Name" = "pa-lab-s12061717"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all = {
          [31m-[0m[0m "Name"    = "pa-lab-s12061717"
          [31m-[0m[0m "project" = "pa-lab"
          [31m-[0m[0m "session" = "s12061717"
        } [90m-> null[0m[0m
      [31m-[0m[0m vpc_id   = "vpc-0280bcbfc1d542378" [90m-> null[0m[0m
    }

[1m  # aws_key_pair.lab[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_key_pair" "lab" {
      [31m-[0m[0m arn             = "arn:aws:ec2:us-east-1:563364225515:key-pair/pa-lab-s12061717" [90m-> null[0m[0m
      [31m-[0m[0m fingerprint     = "Eh6vjqWNDW8FxXSkuXhySL0LyBN7R5yBkm3BkVxB/V4=" [90m-> null[0m[0m
      [31m-[0m[0m id              = "pa-lab-s12061717" [90m-> null[0m[0m
      [31m-[0m[0m key_name        = "pa-lab-s12061717" [90m-> null[0m[0m
      [31m-[0m[0m key_pair_id     = "key-0c7c75937e26b6a12" [90m-> null[0m[0m
      [31m-[0m[0m key_type        = "ed25519" [90m-> null[0m[0m
      [31m-[0m[0m public_key      = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIK5AMeSn5K191Y7x1s7LLuNgs28VrWOvl4r1wFjZ6ReD pa-lab-aws" [90m-> null[0m[0m
      [31m-[0m[0m tags            = {} [90m-> null[0m[0m
      [31m-[0m[0m tags_all        = {
          [31m-[0m[0m "project" = "pa-lab"
          [31m-[0m[0m "session" = "s12061717"
        } [90m-> null[0m[0m
        [90m# (1 unchanged attribute hidden)[0m[0m
    }

[1m  # aws_route_table.private[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_route_table" "private" {
      [31m-[0m[0m arn              = "arn:aws:ec2:us-east-1:563364225515:route-table/rtb-086dc4778eb9c5d09" [90m-> null[0m[0m
      [31m-[0m[0m id               = "rtb-086dc4778eb9c5d09" [90m-> null[0m[0m
      [31m-[0m[0m owner_id         = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m propagating_vgws = [] [90m-> null[0m[0m
      [31m-[0m[0m route            = [] [90m-> null[0m[0m
      [31m-[0m[0m tags             = {
          [31m-[0m[0m "Name" = "pa-lab-s12061717-private"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all         = {
          [31m-[0m[0m "Name"    = "pa-lab-s12061717-private"
          [31m-[0m[0m "project" = "pa-lab"
          [31m-[0m[0m "session" = "s12061717"
        } [90m-> null[0m[0m
      [31m-[0m[0m vpc_id           = "vpc-0280bcbfc1d542378" [90m-> null[0m[0m
    }

[1m  # aws_route_table.public[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_route_table" "public" {
      [31m-[0m[0m arn              = "arn:aws:ec2:us-east-1:563364225515:route-table/rtb-0808edcc9f2bb5541" [90m-> null[0m[0m
      [31m-[0m[0m id               = "rtb-0808edcc9f2bb5541" [90m-> null[0m[0m
      [31m-[0m[0m owner_id         = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m propagating_vgws = [] [90m-> null[0m[0m
      [31m-[0m[0m route            = [
          [31m-[0m[0m {
              [31m-[0m[0m cidr_block                 = "0.0.0.0/0"
              [31m-[0m[0m gateway_id                 = "igw-0bbf120726552e362"
                [90m# (11 unchanged attributes hidden)[0m[0m
            },
        ] [90m-> null[0m[0m
      [31m-[0m[0m tags             = {
          [31m-[0m[0m "Name" = "pa-lab-s12061717-public"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all         = {
          [31m-[0m[0m "Name"    = "pa-lab-s12061717-public"
          [31m-[0m[0m "project" = "pa-lab"
          [31m-[0m[0m "session" = "s12061717"
        } [90m-> null[0m[0m
      [31m-[0m[0m vpc_id           = "vpc-0280bcbfc1d542378" [90m-> null[0m[0m
    }

[1m  # aws_route_table_association.private[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_route_table_association" "private" {
      [31m-[0m[0m id             = "rtbassoc-0f29108adce9dc53b" [90m-> null[0m[0m
      [31m-[0m[0m route_table_id = "rtb-086dc4778eb9c5d09" [90m-> null[0m[0m
      [31m-[0m[0m subnet_id      = "subnet-0cccf78810ce57ff1" [90m-> null[0m[0m
        [90m# (1 unchanged attribute hidden)[0m[0m
    }

[1m  # aws_route_table_association.public[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_route_table_association" "public" {
      [31m-[0m[0m id             = "rtbassoc-09af7c0b835ac14ed" [90m-> null[0m[0m
      [31m-[0m[0m route_table_id = "rtb-0808edcc9f2bb5541" [90m-> null[0m[0m
      [31m-[0m[0m subnet_id      = "subnet-089f9b49dd641c2b3" [90m-> null[0m[0m
        [90m# (1 unchanged attribute hidden)[0m[0m
    }

[1m  # aws_s3_bucket.lab[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_s3_bucket" "lab" {
      [31m-[0m[0m arn                         = "arn:aws:s3:::pa-lab-s12061717-i1vw2l" [90m-> null[0m[0m
      [31m-[0m[0m bucket                      = "pa-lab-s12061717-i1vw2l" [90m-> null[0m[0m
      [31m-[0m[0m bucket_domain_name          = "pa-lab-s12061717-i1vw2l.s3.amazonaws.com" [90m-> null[0m[0m
      [31m-[0m[0m bucket_regional_domain_name = "pa-lab-s12061717-i1vw2l.s3.us-east-1.amazonaws.com" [90m-> null[0m[0m
      [31m-[0m[0m force_destroy               = true [90m-> null[0m[0m
      [31m-[0m[0m hosted_zone_id              = "Z3AQBSTGFYJSTF" [90m-> null[0m[0m
      [31m-[0m[0m id                          = "pa-lab-s12061717-i1vw2l" [90m-> null[0m[0m
      [31m-[0m[0m object_lock_enabled         = false [90m-> null[0m[0m
      [31m-[0m[0m region                      = "us-east-1" [90m-> null[0m[0m
      [31m-[0m[0m request_payer               = "BucketOwner" [90m-> null[0m[0m
      [31m-[0m[0m tags                        = {} [90m-> null[0m[0m
      [31m-[0m[0m tags_all                    = {
          [31m-[0m[0m "project" = "pa-lab"
          [31m-[0m[0m "session" = "s12061717"
        } [90m-> null[0m[0m
        [90m# (3 unchanged attributes hidden)[0m[0m

      [31m-[0m[0m grant {
          [31m-[0m[0m id          = "805efbd57669af3427e049187ba4bfd542886aa8a07309df77bb89f185eee534" [90m-> null[0m[0m
          [31m-[0m[0m permissions = [
              [31m-[0m[0m "FULL_CONTROL",
            ] [90m-> null[0m[0m
          [31m-[0m[0m type        = "CanonicalUser" [90m-> null[0m[0m
            [90m# (1 unchanged attribute hidden)[0m[0m
        }

      [31m-[0m[0m server_side_encryption_configuration {
          [31m-[0m[0m rule {
              [31m-[0m[0m bucket_key_enabled = false [90m-> null[0m[0m

              [31m-[0m[0m apply_server_side_encryption_by_default {
                  [31m-[0m[0m sse_algorithm     = "AES256" [90m-> null[0m[0m
                    [90m# (1 unchanged attribute hidden)[0m[0m
                }
            }
        }

      [31m-[0m[0m versioning {
          [31m-[0m[0m enabled    = false [90m-> null[0m[0m
          [31m-[0m[0m mfa_delete = false [90m-> null[0m[0m
        }
    }

[1m  # aws_s3_bucket_public_access_block.lab[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_s3_bucket_public_access_block" "lab" {
      [31m-[0m[0m block_public_acls       = true [90m-> null[0m[0m
      [31m-[0m[0m block_public_policy     = true [90m-> null[0m[0m
      [31m-[0m[0m bucket                  = "pa-lab-s12061717-i1vw2l" [90m-> null[0m[0m
      [31m-[0m[0m id                      = "pa-lab-s12061717-i1vw2l" [90m-> null[0m[0m
      [31m-[0m[0m ignore_public_acls      = true [90m-> null[0m[0m
      [31m-[0m[0m restrict_public_buckets = true [90m-> null[0m[0m
    }

[1m  # aws_s3_object.allowed[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_s3_object" "allowed" {
      [31m-[0m[0m arn                           = "arn:aws:s3:::pa-lab-s12061717-i1vw2l/allowed/hello.txt" [90m-> null[0m[0m
      [31m-[0m[0m bucket                        = "pa-lab-s12061717-i1vw2l" [90m-> null[0m[0m
      [31m-[0m[0m bucket_key_enabled            = false [90m-> null[0m[0m
      [31m-[0m[0m content                       = "private-access-lab" [90m-> null[0m[0m
      [31m-[0m[0m content_type                  = "text/plain" [90m-> null[0m[0m
      [31m-[0m[0m etag                          = "81ebcb18e8ad902167a19ae0b915ca01" [90m-> null[0m[0m
      [31m-[0m[0m force_destroy                 = false [90m-> null[0m[0m
      [31m-[0m[0m id                            = "allowed/hello.txt" [90m-> null[0m[0m
      [31m-[0m[0m key                           = "allowed/hello.txt" [90m-> null[0m[0m
      [31m-[0m[0m metadata                      = {} [90m-> null[0m[0m
      [31m-[0m[0m server_side_encryption        = "AES256" [90m-> null[0m[0m
      [31m-[0m[0m storage_class                 = "STANDARD" [90m-> null[0m[0m
      [31m-[0m[0m tags                          = {} [90m-> null[0m[0m
      [31m-[0m[0m tags_all                      = {
          [31m-[0m[0m "project" = "pa-lab"
          [31m-[0m[0m "session" = "s12061717"
        } [90m-> null[0m[0m
        [90m# (14 unchanged attributes hidden)[0m[0m
    }

[1m  # aws_s3_object.secret[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_s3_object" "secret" {
      [31m-[0m[0m arn                           = "arn:aws:s3:::pa-lab-s12061717-i1vw2l/secret/hello.txt" [90m-> null[0m[0m
      [31m-[0m[0m bucket                        = "pa-lab-s12061717-i1vw2l" [90m-> null[0m[0m
      [31m-[0m[0m bucket_key_enabled            = false [90m-> null[0m[0m
      [31m-[0m[0m content                       = "not-for-the-client" [90m-> null[0m[0m
      [31m-[0m[0m content_type                  = "text/plain" [90m-> null[0m[0m
      [31m-[0m[0m etag                          = "49ff807501201a932f579944a2fe4e51" [90m-> null[0m[0m
      [31m-[0m[0m force_destroy                 = false [90m-> null[0m[0m
      [31m-[0m[0m id                            = "secret/hello.txt" [90m-> null[0m[0m
      [31m-[0m[0m key                           = "secret/hello.txt" [90m-> null[0m[0m
      [31m-[0m[0m metadata                      = {} [90m-> null[0m[0m
      [31m-[0m[0m server_side_encryption        = "AES256" [90m-> null[0m[0m
      [31m-[0m[0m storage_class                 = "STANDARD" [90m-> null[0m[0m
      [31m-[0m[0m tags                          = {} [90m-> null[0m[0m
      [31m-[0m[0m tags_all                      = {
          [31m-[0m[0m "project" = "pa-lab"
          [31m-[0m[0m "session" = "s12061717"
        } [90m-> null[0m[0m
        [90m# (14 unchanged attributes hidden)[0m[0m
    }

[1m  # aws_security_group.client[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_security_group" "client" {
      [31m-[0m[0m arn                    = "arn:aws:ec2:us-east-1:563364225515:security-group/sg-0179ded41679192e4" [90m-> null[0m[0m
      [31m-[0m[0m description            = "SSH from the jump host only" [90m-> null[0m[0m
      [31m-[0m[0m egress                 = [
          [31m-[0m[0m {
              [31m-[0m[0m cidr_blocks      = [
                  [31m-[0m[0m "0.0.0.0/0",
                ]
              [31m-[0m[0m description      = "Outbound (there is no route to the internet, only to the endpoints)"
              [31m-[0m[0m from_port        = 0
              [31m-[0m[0m ipv6_cidr_blocks = []
              [31m-[0m[0m prefix_list_ids  = []
              [31m-[0m[0m protocol         = "-1"
              [31m-[0m[0m security_groups  = []
              [31m-[0m[0m self             = false
              [31m-[0m[0m to_port          = 0
            },
        ] [90m-> null[0m[0m
      [31m-[0m[0m id                     = "sg-0179ded41679192e4" [90m-> null[0m[0m
      [31m-[0m[0m ingress                = [
          [31m-[0m[0m {
              [31m-[0m[0m cidr_blocks      = []
              [31m-[0m[0m description      = "SSH from the jump host"
              [31m-[0m[0m from_port        = 22
              [31m-[0m[0m ipv6_cidr_blocks = []
              [31m-[0m[0m prefix_list_ids  = []
              [31m-[0m[0m protocol         = "tcp"
              [31m-[0m[0m security_groups  = [
                  [31m-[0m[0m "sg-0399d8ede2c0fcc54",
                ]
              [31m-[0m[0m self             = false
              [31m-[0m[0m to_port          = 22
            },
        ] [90m-> null[0m[0m
      [31m-[0m[0m name                   = "pa-lab-s12061717-client" [90m-> null[0m[0m
      [31m-[0m[0m owner_id               = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m revoke_rules_on_delete = false [90m-> null[0m[0m
      [31m-[0m[0m tags                   = {
          [31m-[0m[0m "Name" = "pa-lab-s12061717-client"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all               = {
          [31m-[0m[0m "Name"    = "pa-lab-s12061717-client"
          [31m-[0m[0m "project" = "pa-lab"
          [31m-[0m[0m "session" = "s12061717"
        } [90m-> null[0m[0m
      [31m-[0m[0m vpc_id                 = "vpc-0280bcbfc1d542378" [90m-> null[0m[0m
        [90m# (1 unchanged attribute hidden)[0m[0m
    }

[1m  # aws_security_group.endpoint[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_security_group" "endpoint" {
      [31m-[0m[0m arn                    = "arn:aws:ec2:us-east-1:563364225515:security-group/sg-02c3406bc68aa4733" [90m-> null[0m[0m
      [31m-[0m[0m description            = "HTTPS to the interface endpoint from inside the VPC" [90m-> null[0m[0m
      [31m-[0m[0m egress                 = [] [90m-> null[0m[0m
      [31m-[0m[0m id                     = "sg-02c3406bc68aa4733" [90m-> null[0m[0m
      [31m-[0m[0m ingress                = [
          [31m-[0m[0m {
              [31m-[0m[0m cidr_blocks      = [
                  [31m-[0m[0m "10.50.0.0/16",
                ]
              [31m-[0m[0m from_port        = 443
              [31m-[0m[0m ipv6_cidr_blocks = []
              [31m-[0m[0m prefix_list_ids  = []
              [31m-[0m[0m protocol         = "tcp"
              [31m-[0m[0m security_groups  = []
              [31m-[0m[0m self             = false
              [31m-[0m[0m to_port          = 443
                [90m# (1 unchanged attribute hidden)[0m[0m
            },
        ] [90m-> null[0m[0m
      [31m-[0m[0m name                   = "pa-lab-s12061717-endpoint" [90m-> null[0m[0m
      [31m-[0m[0m owner_id               = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m revoke_rules_on_delete = false [90m-> null[0m[0m
      [31m-[0m[0m tags                   = {
          [31m-[0m[0m "Name" = "pa-lab-s12061717-endpoint"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all               = {
          [31m-[0m[0m "Name"    = "pa-lab-s12061717-endpoint"
          [31m-[0m[0m "project" = "pa-lab"
          [31m-[0m[0m "session" = "s12061717"
        } [90m-> null[0m[0m
      [31m-[0m[0m vpc_id                 = "vpc-0280bcbfc1d542378" [90m-> null[0m[0m
        [90m# (1 unchanged attribute hidden)[0m[0m
    }

[1m  # aws_security_group.jump[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_security_group" "jump" {
      [31m-[0m[0m arn                    = "arn:aws:ec2:us-east-1:563364225515:security-group/sg-0399d8ede2c0fcc54" [90m-> null[0m[0m
      [31m-[0m[0m description            = "SSH from the tester only" [90m-> null[0m[0m
      [31m-[0m[0m egress                 = [
          [31m-[0m[0m {
              [31m-[0m[0m cidr_blocks      = [
                  [31m-[0m[0m "0.0.0.0/0",
                ]
              [31m-[0m[0m description      = "Outbound"
              [31m-[0m[0m from_port        = 0
              [31m-[0m[0m ipv6_cidr_blocks = []
              [31m-[0m[0m prefix_list_ids  = []
              [31m-[0m[0m protocol         = "-1"
              [31m-[0m[0m security_groups  = []
              [31m-[0m[0m self             = false
              [31m-[0m[0m to_port          = 0
            },
        ] [90m-> null[0m[0m
      [31m-[0m[0m id                     = "sg-0399d8ede2c0fcc54" [90m-> null[0m[0m
      [31m-[0m[0m ingress                = [
          [31m-[0m[0m {
              [31m-[0m[0m cidr_blocks      = [
                  [31m-[0m[0m "187.3.149.145/32",
                ]
              [31m-[0m[0m description      = "SSH from the tester"
              [31m-[0m[0m from_port        = 22
              [31m-[0m[0m ipv6_cidr_blocks = []
              [31m-[0m[0m prefix_list_ids  = []
              [31m-[0m[0m protocol         = "tcp"
              [31m-[0m[0m security_groups  = []
              [31m-[0m[0m self             = false
              [31m-[0m[0m to_port          = 22
            },
        ] [90m-> null[0m[0m
      [31m-[0m[0m name                   = "pa-lab-s12061717-jump" [90m-> null[0m[0m
      [31m-[0m[0m owner_id               = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m revoke_rules_on_delete = false [90m-> null[0m[0m
      [31m-[0m[0m tags                   = {
          [31m-[0m[0m "Name" = "pa-lab-s12061717-jump"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all               = {
          [31m-[0m[0m "Name"    = "pa-lab-s12061717-jump"
          [31m-[0m[0m "project" = "pa-lab"
          [31m-[0m[0m "session" = "s12061717"
        } [90m-> null[0m[0m
      [31m-[0m[0m vpc_id                 = "vpc-0280bcbfc1d542378" [90m-> null[0m[0m
        [90m# (1 unchanged attribute hidden)[0m[0m
    }

[1m  # aws_subnet.private[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_subnet" "private" {
      [31m-[0m[0m arn                                            = "arn:aws:ec2:us-east-1:563364225515:subnet/subnet-0cccf78810ce57ff1" [90m-> null[0m[0m
      [31m-[0m[0m assign_ipv6_address_on_creation                = false [90m-> null[0m[0m
      [31m-[0m[0m availability_zone                              = "us-east-1a" [90m-> null[0m[0m
      [31m-[0m[0m availability_zone_id                           = "use1-az1" [90m-> null[0m[0m
      [31m-[0m[0m cidr_block                                     = "10.50.1.0/24" [90m-> null[0m[0m
      [31m-[0m[0m enable_dns64                                   = false [90m-> null[0m[0m
      [31m-[0m[0m enable_lni_at_device_index                     = 0 [90m-> null[0m[0m
      [31m-[0m[0m enable_resource_name_dns_a_record_on_launch    = false [90m-> null[0m[0m
      [31m-[0m[0m enable_resource_name_dns_aaaa_record_on_launch = false [90m-> null[0m[0m
      [31m-[0m[0m id                                             = "subnet-0cccf78810ce57ff1" [90m-> null[0m[0m
      [31m-[0m[0m ipv6_native                                    = false [90m-> null[0m[0m
      [31m-[0m[0m map_customer_owned_ip_on_launch                = false [90m-> null[0m[0m
      [31m-[0m[0m map_public_ip_on_launch                        = false [90m-> null[0m[0m
      [31m-[0m[0m owner_id                                       = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m private_dns_hostname_type_on_launch            = "ip-name" [90m-> null[0m[0m
      [31m-[0m[0m tags                                           = {
          [31m-[0m[0m "Name" = "pa-lab-s12061717-private"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all                                       = {
          [31m-[0m[0m "Name"    = "pa-lab-s12061717-private"
          [31m-[0m[0m "project" = "pa-lab"
          [31m-[0m[0m "session" = "s12061717"
        } [90m-> null[0m[0m
      [31m-[0m[0m vpc_id                                         = "vpc-0280bcbfc1d542378" [90m-> null[0m[0m
        [90m# (4 unchanged attributes hidden)[0m[0m
    }

[1m  # aws_subnet.public[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_subnet" "public" {
      [31m-[0m[0m arn                                            = "arn:aws:ec2:us-east-1:563364225515:subnet/subnet-089f9b49dd641c2b3" [90m-> null[0m[0m
      [31m-[0m[0m assign_ipv6_address_on_creation                = false [90m-> null[0m[0m
      [31m-[0m[0m availability_zone                              = "us-east-1a" [90m-> null[0m[0m
      [31m-[0m[0m availability_zone_id                           = "use1-az1" [90m-> null[0m[0m
      [31m-[0m[0m cidr_block                                     = "10.50.0.0/24" [90m-> null[0m[0m
      [31m-[0m[0m enable_dns64                                   = false [90m-> null[0m[0m
      [31m-[0m[0m enable_lni_at_device_index                     = 0 [90m-> null[0m[0m
      [31m-[0m[0m enable_resource_name_dns_a_record_on_launch    = false [90m-> null[0m[0m
      [31m-[0m[0m enable_resource_name_dns_aaaa_record_on_launch = false [90m-> null[0m[0m
      [31m-[0m[0m id                                             = "subnet-089f9b49dd641c2b3" [90m-> null[0m[0m
      [31m-[0m[0m ipv6_native                                    = false [90m-> null[0m[0m
      [31m-[0m[0m map_customer_owned_ip_on_launch                = false [90m-> null[0m[0m
      [31m-[0m[0m map_public_ip_on_launch                        = true [90m-> null[0m[0m
      [31m-[0m[0m owner_id                                       = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m private_dns_hostname_type_on_launch            = "ip-name" [90m-> null[0m[0m
      [31m-[0m[0m tags                                           = {
          [31m-[0m[0m "Name" = "pa-lab-s12061717-public"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all                                       = {
          [31m-[0m[0m "Name"    = "pa-lab-s12061717-public"
          [31m-[0m[0m "project" = "pa-lab"
          [31m-[0m[0m "session" = "s12061717"
        } [90m-> null[0m[0m
      [31m-[0m[0m vpc_id                                         = "vpc-0280bcbfc1d542378" [90m-> null[0m[0m
        [90m# (4 unchanged attributes hidden)[0m[0m
    }

[1m  # aws_vpc.lab[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_vpc" "lab" {
      [31m-[0m[0m arn                                  = "arn:aws:ec2:us-east-1:563364225515:vpc/vpc-0280bcbfc1d542378" [90m-> null[0m[0m
      [31m-[0m[0m assign_generated_ipv6_cidr_block     = false [90m-> null[0m[0m
      [31m-[0m[0m cidr_block                           = "10.50.0.0/16" [90m-> null[0m[0m
      [31m-[0m[0m default_network_acl_id               = "acl-0a714b42e9b06474e" [90m-> null[0m[0m
      [31m-[0m[0m default_route_table_id               = "rtb-00b7c3b74f816e917" [90m-> null[0m[0m
      [31m-[0m[0m default_security_group_id            = "sg-024191e6a45bca914" [90m-> null[0m[0m
      [31m-[0m[0m dhcp_options_id                      = "dopt-03f5f029e397be7d9" [90m-> null[0m[0m
      [31m-[0m[0m enable_dns_hostnames                 = true [90m-> null[0m[0m
      [31m-[0m[0m enable_dns_support                   = true [90m-> null[0m[0m
      [31m-[0m[0m enable_network_address_usage_metrics = false [90m-> null[0m[0m
      [31m-[0m[0m id                                   = "vpc-0280bcbfc1d542378" [90m-> null[0m[0m
      [31m-[0m[0m instance_tenancy                     = "default" [90m-> null[0m[0m
      [31m-[0m[0m ipv6_netmask_length                  = 0 [90m-> null[0m[0m
      [31m-[0m[0m main_route_table_id                  = "rtb-00b7c3b74f816e917" [90m-> null[0m[0m
      [31m-[0m[0m owner_id                             = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m tags                                 = {
          [31m-[0m[0m "Name" = "pa-lab-s12061717"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all                             = {
          [31m-[0m[0m "Name"    = "pa-lab-s12061717"
          [31m-[0m[0m "project" = "pa-lab"
          [31m-[0m[0m "session" = "s12061717"
        } [90m-> null[0m[0m
        [90m# (4 unchanged attributes hidden)[0m[0m
    }

[1m  # aws_vpc_endpoint.s3[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_vpc_endpoint" "s3" {
      [31m-[0m[0m arn                        = "arn:aws:ec2:us-east-1:563364225515:vpc-endpoint/vpce-058c079c7c21bf859" [90m-> null[0m[0m
      [31m-[0m[0m cidr_blocks                = [
          [31m-[0m[0m "16.182.0.0/16",
          [31m-[0m[0m "54.231.0.0/16",
          [31m-[0m[0m "3.5.0.0/19",
          [31m-[0m[0m "52.216.0.0/15",
          [31m-[0m[0m "16.15.156.0/22",
          [31m-[0m[0m "16.15.96.0/20",
          [31m-[0m[0m "16.15.160.0/19",
          [31m-[0m[0m "18.34.0.0/19",
          [31m-[0m[0m "16.15.64.0/19",
          [31m-[0m[0m "3.2.103.0/24",
          [31m-[0m[0m "18.34.232.0/21",
          [31m-[0m[0m "16.15.192.0/18",
          [31m-[0m[0m "16.15.112.0/21",
          [31m-[0m[0m "16.15.120.0/22",
        ] [90m-> null[0m[0m
      [31m-[0m[0m dns_entry                  = [] [90m-> null[0m[0m
      [31m-[0m[0m id                         = "vpce-058c079c7c21bf859" [90m-> null[0m[0m
      [31m-[0m[0m ip_address_type            = "ipv4" [90m-> null[0m[0m
      [31m-[0m[0m network_interface_ids      = [] [90m-> null[0m[0m
      [31m-[0m[0m owner_id                   = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m policy                     = jsonencode(
            {
              [31m-[0m[0m Statement = [
                  [31m-[0m[0m {
                      [31m-[0m[0m Action    = "*"
                      [31m-[0m[0m Effect    = "Allow"
                      [31m-[0m[0m Principal = "*"
                      [31m-[0m[0m Resource  = "*"
                    },
                ]
              [31m-[0m[0m Version   = "2008-10-17"
            }
        ) [90m-> null[0m[0m
      [31m-[0m[0m prefix_list_id             = "pl-63a5400a" [90m-> null[0m[0m
      [31m-[0m[0m private_dns_enabled        = false [90m-> null[0m[0m
      [31m-[0m[0m requester_managed          = false [90m-> null[0m[0m
      [31m-[0m[0m route_table_ids            = [
          [31m-[0m[0m "rtb-086dc4778eb9c5d09",
        ] [90m-> null[0m[0m
      [31m-[0m[0m security_group_ids         = [] [90m-> null[0m[0m
      [31m-[0m[0m service_name               = "com.amazonaws.us-east-1.s3" [90m-> null[0m[0m
      [31m-[0m[0m service_region             = "us-east-1" [90m-> null[0m[0m
      [31m-[0m[0m state                      = "available" [90m-> null[0m[0m
      [31m-[0m[0m subnet_ids                 = [] [90m-> null[0m[0m
      [31m-[0m[0m tags                       = {
          [31m-[0m[0m "Name" = "pa-lab-s12061717-s3"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all                   = {
          [31m-[0m[0m "Name"    = "pa-lab-s12061717-s3"
          [31m-[0m[0m "project" = "pa-lab"
          [31m-[0m[0m "session" = "s12061717"
        } [90m-> null[0m[0m
      [31m-[0m[0m vpc_endpoint_type          = "Gateway" [90m-> null[0m[0m
      [31m-[0m[0m vpc_id                     = "vpc-0280bcbfc1d542378" [90m-> null[0m[0m
        [90m# (2 unchanged attributes hidden)[0m[0m

      [31m-[0m[0m dns_options {
          [31m-[0m[0m dns_record_ip_type                             = "service-defined" [90m-> null[0m[0m
          [31m-[0m[0m private_dns_only_for_inbound_resolver_endpoint = false [90m-> null[0m[0m
        }
    }

[1m  # aws_vpc_endpoint.sts[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_vpc_endpoint" "sts" {
      [31m-[0m[0m arn                        = "arn:aws:ec2:us-east-1:563364225515:vpc-endpoint/vpce-0ab3a60b30af20cf6" [90m-> null[0m[0m
      [31m-[0m[0m cidr_blocks                = [] [90m-> null[0m[0m
      [31m-[0m[0m dns_entry                  = [
          [31m-[0m[0m {
              [31m-[0m[0m dns_name       = "vpce-0ab3a60b30af20cf6-4ttc9a9z.sts.us-east-1.vpce.amazonaws.com"
              [31m-[0m[0m hosted_zone_id = "Z7HUB22UULQXV"
            },
          [31m-[0m[0m {
              [31m-[0m[0m dns_name       = "vpce-0ab3a60b30af20cf6-4ttc9a9z-us-east-1a.sts.us-east-1.vpce.amazonaws.com"
              [31m-[0m[0m hosted_zone_id = "Z7HUB22UULQXV"
            },
          [31m-[0m[0m {
              [31m-[0m[0m dns_name       = "sts.us-east-1.amazonaws.com"
              [31m-[0m[0m hosted_zone_id = "Z10066452148NL5BXMJ6Q"
            },
          [31m-[0m[0m {
              [31m-[0m[0m dns_name       = "sts.us-east-1.api.aws"
              [31m-[0m[0m hosted_zone_id = "Z1003139DGKX342Q5AH5"
            },
        ] [90m-> null[0m[0m
      [31m-[0m[0m id                         = "vpce-0ab3a60b30af20cf6" [90m-> null[0m[0m
      [31m-[0m[0m ip_address_type            = "ipv4" [90m-> null[0m[0m
      [31m-[0m[0m network_interface_ids      = [
          [31m-[0m[0m "eni-0b2338013224549f3",
        ] [90m-> null[0m[0m
      [31m-[0m[0m owner_id                   = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m policy                     = jsonencode(
            {
              [31m-[0m[0m Statement = [
                  [31m-[0m[0m {
                      [31m-[0m[0m Action    = "*"
                      [31m-[0m[0m Effect    = "Allow"
                      [31m-[0m[0m Principal = "*"
                      [31m-[0m[0m Resource  = "*"
                    },
                ]
            }
        ) [90m-> null[0m[0m
      [31m-[0m[0m private_dns_enabled        = true [90m-> null[0m[0m
      [31m-[0m[0m requester_managed          = false [90m-> null[0m[0m
      [31m-[0m[0m route_table_ids            = [] [90m-> null[0m[0m
      [31m-[0m[0m security_group_ids         = [
          [31m-[0m[0m "sg-02c3406bc68aa4733",
        ] [90m-> null[0m[0m
      [31m-[0m[0m service_name               = "com.amazonaws.us-east-1.sts" [90m-> null[0m[0m
      [31m-[0m[0m service_region             = "us-east-1" [90m-> null[0m[0m
      [31m-[0m[0m state                      = "available" [90m-> null[0m[0m
      [31m-[0m[0m subnet_ids                 = [
          [31m-[0m[0m "subnet-0cccf78810ce57ff1",
        ] [90m-> null[0m[0m
      [31m-[0m[0m tags                       = {
          [31m-[0m[0m "Name" = "pa-lab-s12061717-sts"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all                   = {
          [31m-[0m[0m "Name"    = "pa-lab-s12061717-sts"
          [31m-[0m[0m "project" = "pa-lab"
          [31m-[0m[0m "session" = "s12061717"
        } [90m-> null[0m[0m
      [31m-[0m[0m vpc_endpoint_type          = "Interface" [90m-> null[0m[0m
      [31m-[0m[0m vpc_id                     = "vpc-0280bcbfc1d542378" [90m-> null[0m[0m
        [90m# (2 unchanged attributes hidden)[0m[0m

      [31m-[0m[0m dns_options {
          [31m-[0m[0m dns_record_ip_type                             = "ipv4" [90m-> null[0m[0m
          [31m-[0m[0m private_dns_only_for_inbound_resolver_endpoint = false [90m-> null[0m[0m
        }

      [31m-[0m[0m subnet_configuration {
          [31m-[0m[0m ipv4      = "10.50.1.39" [90m-> null[0m[0m
          [31m-[0m[0m subnet_id = "subnet-0cccf78810ce57ff1" [90m-> null[0m[0m
            [90m# (1 unchanged attribute hidden)[0m[0m
        }
    }

[1m  # random_string.suffix[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "random_string" "suffix" {
      [31m-[0m[0m id          = "i1vw2l" [90m-> null[0m[0m
      [31m-[0m[0m length      = 6 [90m-> null[0m[0m
      [31m-[0m[0m lower       = true [90m-> null[0m[0m
      [31m-[0m[0m min_lower   = 0 [90m-> null[0m[0m
      [31m-[0m[0m min_numeric = 0 [90m-> null[0m[0m
      [31m-[0m[0m min_special = 0 [90m-> null[0m[0m
      [31m-[0m[0m min_upper   = 0 [90m-> null[0m[0m
      [31m-[0m[0m number      = true [90m-> null[0m[0m
      [31m-[0m[0m numeric     = true [90m-> null[0m[0m
      [31m-[0m[0m result      = "i1vw2l" [90m-> null[0m[0m
      [31m-[0m[0m special     = false [90m-> null[0m[0m
      [31m-[0m[0m upper       = false [90m-> null[0m[0m
    }

[1mPlan:[0m [0m0 to add, 0 to change, 24 to destroy.

Changes to Outputs:
  [31m-[0m[0m bucket                     = "pa-lab-s12061717-i1vw2l" [90m-> null[0m[0m
  [31m-[0m[0m client_private_ip          = "10.50.1.87" [90m-> null[0m[0m
  [31m-[0m[0m endpoint_rule_id           = "sgr-05e843b1022512077" [90m-> null[0m[0m
  [31m-[0m[0m endpoint_security_group_id = "sg-02c3406bc68aa4733" [90m-> null[0m[0m
  [31m-[0m[0m jump_public_ip             = "98.92.88.63" [90m-> null[0m[0m
  [31m-[0m[0m private_route_table_id     = "rtb-086dc4778eb9c5d09" [90m-> null[0m[0m
  [31m-[0m[0m private_subnet_cidr        = "10.50.1.0/24" [90m-> null[0m[0m
  [31m-[0m[0m region                     = "us-east-1" [90m-> null[0m[0m
  [31m-[0m[0m s3_endpoint_id             = "vpce-058c079c7c21bf859" [90m-> null[0m[0m
  [31m-[0m[0m ssh_user                   = "ec2-user" [90m-> null[0m[0m
  [31m-[0m[0m sts_endpoint_id            = "vpce-0ab3a60b30af20cf6" [90m-> null[0m[0m
  [31m-[0m[0m vpc_cidr                   = "10.50.0.0/16" [90m-> null[0m[0m
[0m[1maws_route_table_association.public: Destroying... [id=rtbassoc-09af7c0b835ac14ed][0m[0m
[0m[1maws_iam_role_policy.client: Destroying... [id=pa-lab-s12061717-client:allowed-prefix-only][0m[0m
[0m[1maws_route_table_association.private: Destroying... [id=rtbassoc-0f29108adce9dc53b][0m[0m
[0m[1maws_s3_bucket_public_access_block.lab: Destroying... [id=pa-lab-s12061717-i1vw2l][0m[0m
[0m[1maws_s3_object.secret: Destroying... [id=secret/hello.txt][0m[0m
[0m[1maws_s3_object.allowed: Destroying... [id=allowed/hello.txt][0m[0m
[0m[1maws_instance.jump: Destroying... [id=i-02cafae65c96107be][0m[0m
[0m[1maws_instance.client: Destroying... [id=i-017a0b270964cd513][0m[0m
[0m[1maws_s3_object.secret: Destruction complete after 1s[0m
[0m[1maws_s3_object.allowed: Destruction complete after 1s[0m
[0m[1maws_iam_role_policy.client: Destruction complete after 1s[0m
[0m[1maws_s3_bucket_public_access_block.lab: Destruction complete after 1s[0m
[0m[1maws_s3_bucket.lab: Destroying... [id=pa-lab-s12061717-i1vw2l][0m[0m
[0m[1maws_route_table_association.private: Destruction complete after 1s[0m
[0m[1maws_route_table_association.public: Destruction complete after 1s[0m
[0m[1maws_route_table.public: Destroying... [id=rtb-0808edcc9f2bb5541][0m[0m
[0m[1maws_s3_bucket.lab: Destruction complete after 0s[0m
[0m[1mrandom_string.suffix: Destroying... [id=i1vw2l][0m[0m
[0m[1mrandom_string.suffix: Destruction complete after 0s[0m
[0m[1maws_route_table.public: Destruction complete after 1s[0m
[0m[1maws_internet_gateway.lab: Destroying... [id=igw-0bbf120726552e362][0m[0m
[0m[1maws_instance.jump: Still destroying... [id=i-02cafae65c96107be, 00m10s elapsed][0m[0m
[0m[1maws_instance.client: Still destroying... [id=i-017a0b270964cd513, 00m10s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-0bbf120726552e362, 00m10s elapsed][0m[0m
[0m[1maws_instance.jump: Still destroying... [id=i-02cafae65c96107be, 00m20s elapsed][0m[0m
[0m[1maws_instance.client: Still destroying... [id=i-017a0b270964cd513, 00m20s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Destruction complete after 19s[0m
[0m[1maws_instance.jump: Destruction complete after 22s[0m
[0m[1maws_subnet.public: Destroying... [id=subnet-089f9b49dd641c2b3][0m[0m
[0m[1maws_instance.client: Destruction complete after 22s[0m
[0m[1maws_key_pair.lab: Destroying... [id=pa-lab-s12061717][0m[0m
[0m[1maws_iam_instance_profile.client: Destroying... [id=pa-lab-s12061717-client][0m[0m
[0m[1maws_vpc_endpoint.s3: Destroying... [id=vpce-058c079c7c21bf859][0m[0m
[0m[1maws_security_group.client: Destroying... [id=sg-0179ded41679192e4][0m[0m
[0m[1maws_vpc_endpoint.sts: Destroying... [id=vpce-0ab3a60b30af20cf6][0m[0m
[0m[1maws_iam_instance_profile.client: Destruction complete after 0s[0m
[0m[1maws_iam_role.client: Destroying... [id=pa-lab-s12061717-client][0m[0m
[0m[1maws_key_pair.lab: Destruction complete after 0s[0m
[0m[1maws_iam_role.client: Destruction complete after 1s[0m
[0m[1maws_subnet.public: Destruction complete after 1s[0m
[0m[1maws_security_group.client: Destruction complete after 1s[0m
[0m[1maws_security_group.jump: Destroying... [id=sg-0399d8ede2c0fcc54][0m[0m
[0m[1maws_security_group.jump: Destruction complete after 1s[0m
[0m[1maws_vpc_endpoint.s3: Destruction complete after 6s[0m
[0m[1maws_route_table.private: Destroying... [id=rtb-086dc4778eb9c5d09][0m[0m
[0m[1maws_route_table.private: Destruction complete after 1s[0m
[0m[1maws_vpc_endpoint.sts: Still destroying... [id=vpce-0ab3a60b30af20cf6, 00m10s elapsed][0m[0m
[0m[1maws_vpc_endpoint.sts: Still destroying... [id=vpce-0ab3a60b30af20cf6, 00m20s elapsed][0m[0m
[0m[1maws_vpc_endpoint.sts: Still destroying... [id=vpce-0ab3a60b30af20cf6, 00m30s elapsed][0m[0m
[0m[1maws_vpc_endpoint.sts: Still destroying... [id=vpce-0ab3a60b30af20cf6, 00m40s elapsed][0m[0m
[0m[1maws_vpc_endpoint.sts: Still destroying... [id=vpce-0ab3a60b30af20cf6, 00m50s elapsed][0m[0m
[0m[1maws_vpc_endpoint.sts: Still destroying... [id=vpce-0ab3a60b30af20cf6, 01m00s elapsed][0m[0m
[0m[1maws_vpc_endpoint.sts: Still destroying... [id=vpce-0ab3a60b30af20cf6, 01m10s elapsed][0m[0m
[0m[1maws_vpc_endpoint.sts: Still destroying... [id=vpce-0ab3a60b30af20cf6, 01m20s elapsed][0m[0m
[0m[1maws_vpc_endpoint.sts: Still destroying... [id=vpce-0ab3a60b30af20cf6, 01m30s elapsed][0m[0m
[0m[1maws_vpc_endpoint.sts: Still destroying... [id=vpce-0ab3a60b30af20cf6, 01m40s elapsed][0m[0m
[0m[1maws_vpc_endpoint.sts: Still destroying... [id=vpce-0ab3a60b30af20cf6, 01m50s elapsed][0m[0m
[0m[1maws_vpc_endpoint.sts: Still destroying... [id=vpce-0ab3a60b30af20cf6, 02m00s elapsed][0m[0m
[0m[1maws_vpc_endpoint.sts: Still destroying... [id=vpce-0ab3a60b30af20cf6, 02m10s elapsed][0m[0m
[0m[1maws_vpc_endpoint.sts: Still destroying... [id=vpce-0ab3a60b30af20cf6, 02m20s elapsed][0m[0m
[0m[1maws_vpc_endpoint.sts: Still destroying... [id=vpce-0ab3a60b30af20cf6, 02m30s elapsed][0m[0m
[0m[1maws_vpc_endpoint.sts: Destruction complete after 2m33s[0m
[0m[1maws_subnet.private: Destroying... [id=subnet-0cccf78810ce57ff1][0m[0m
[0m[1maws_security_group.endpoint: Destroying... [id=sg-02c3406bc68aa4733][0m[0m
[0m[1maws_subnet.private: Destruction complete after 1s[0m
[0m[1maws_security_group.endpoint: Destruction complete after 2s[0m
[0m[1maws_vpc.lab: Destroying... [id=vpc-0280bcbfc1d542378][0m[0m
[0m[1maws_vpc.lab: Destruction complete after 0s[0m
[0m[1m[32m
Destroy complete! Resources: 24 destroyed.[0m
20:40:21 Audit clean: nothing tagged project=pa-lab remains.

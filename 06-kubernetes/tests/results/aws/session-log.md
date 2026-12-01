22:32:22 Cloud: aws   Region: us-east-1   Kubernetes: 1.37   Nodes: t3.medium x 2
22:32:23 Estimated cost: about $0.25 to $0.30 per hour (EKS control plane $0.10, two t3.medium nodes, one load balancer, public IPv4 addresses). Unverified.
22:32:23 Hard time limit: 90 minutes. A forgotten cluster costs roughly $150 to $200 a month.
22:43:50 cluster created in 667s
namespace/lab created
deployment.apps/echo created
poddisruptionbudget.policy/echo created
service/echo created
deployment "echo" successfully rolled out
22:44:15 applied v1
01-cluster-ready             pass   17s
02-first-rollout             pass    7s
03-load-balancer             pass   13s
04-traffic-from-outside      pass   43s
05-cluster-dns               pass   19s
06-rolling-update            pass   29s
07-bad-release               pass   44s
08-rollback                  pass   15s
09-node-drain                pass   42s
10-insecure-pod-rejected     pass    4s
0 case(s) failed
22:48:21 test cases failed: 0
22:48:38 Session finished. Teardown and the leftover audit run now.
22:48:39 Tearing down
22:48:42 Deleting the workload namespace (this removes the cloud load balancer)
namespace "lab" deleted
[0m[1mdata.aws_availability_zones.available: Reading...[0m[0m
[0m[1mdata.aws_iam_policy_document.eks_assume: Reading...[0m[0m
[0m[1mdata.aws_iam_policy_document.node_assume: Reading...[0m[0m
[0m[1maws_vpc.lab: Refreshing state... [id=vpc-05e1bbf6116563fdd][0m
[0m[1mdata.aws_iam_policy_document.eks_assume: Read complete after 0s [id=3552664922][0m
[0m[1mdata.aws_iam_policy_document.node_assume: Read complete after 0s [id=2851119427][0m
[0m[1maws_iam_role.cluster: Refreshing state... [id=k8s-lab-s11271932-cluster][0m
[0m[1maws_iam_role.node: Refreshing state... [id=k8s-lab-s11271932-node][0m
[0m[1mdata.aws_availability_zones.available: Read complete after 0s [id=us-east-1][0m
[0m[1maws_iam_role_policy_attachment.cluster: Refreshing state... [id=k8s-lab-s11271932-cluster-20261127223247717000000003][0m
[0m[1maws_iam_role_policy_attachment.node["arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"]: Refreshing state... [id=k8s-lab-s11271932-node-20261127223247717600000004][0m
[0m[1maws_iam_role_policy_attachment.node["arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"]: Refreshing state... [id=k8s-lab-s11271932-node-20261127223247487000000001][0m
[0m[1maws_iam_role_policy_attachment.node["arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"]: Refreshing state... [id=k8s-lab-s11271932-node-20261127223247501900000002][0m
[0m[1maws_internet_gateway.lab: Refreshing state... [id=igw-01b42a1dd01b74748][0m
[0m[1maws_subnet.public[1]: Refreshing state... [id=subnet-00a46e49ae0188354][0m
[0m[1maws_subnet.public[0]: Refreshing state... [id=subnet-0dead223c2ff472fa][0m
[0m[1maws_route_table.public: Refreshing state... [id=rtb-0a2835a0292ba2de8][0m
[0m[1maws_eks_cluster.lab: Refreshing state... [id=k8s-lab-s11271932][0m
[0m[1maws_route_table_association.public[0]: Refreshing state... [id=rtbassoc-0b20020fa6505a271][0m
[0m[1maws_route_table_association.public[1]: Refreshing state... [id=rtbassoc-08ac6577dc678c96c][0m
[0m[1maws_eks_node_group.lab: Refreshing state... [id=k8s-lab-s11271932:workers][0m

Terraform used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
  [31m-[0m destroy[0m

Terraform will perform the following actions:

[1m  # aws_eks_cluster.lab[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_eks_cluster" "lab" {
      [31m-[0m[0m arn                           = "arn:aws:eks:us-east-1:563364225515:cluster/k8s-lab-s11271932" [90m-> null[0m[0m
      [31m-[0m[0m bootstrap_self_managed_addons = true [90m-> null[0m[0m
      [31m-[0m[0m certificate_authority         = [
          [31m-[0m[0m {
              [31m-[0m[0m data = "LS0tLS1CRUdJTiBDRVJUSUZJQ0FURS0tLS0tCk1JSURNakNDQWhxZ0F3SUJBZ0lSQUl5WFc2bnRsQm0rVHgrVHE1TnZoMWt3RFFZSktvWklodmNOQVFFTEJRQXcKSnpFUU1BNEdBMVVFQ2hNSFFWZFRJRVZMVXpFVE1CRUdBMVVFQXhNS2EzVmlaWEp1WlhSbGN6QWVGdzB5TmpFeApNamN5TWpNek16aGFGdzB6TVRFeE1qWXlNak16TXpoYU1DY3hFREFPQmdOVkJBb1RCMEZYVXlCRlMxTXhFekFSCkJnTlZCQU1UQ210MVltVnlibVYwWlhNd2dnRWlNQTBHQ1NxR1NJYjNEUUVCQVFVQUE0SUJEd0F3Z2dFS0FvSUIKQVFEbmZjTU93UGl6TDBlamw2V2NETUV1VTgxaHF6TG1xVWVJdWRvTzRQdzBicEhDMndRVGhiZlZZS1NneHdVUgpibWl1TXR0c0JVcWx6NEt5VjlNZ2VSdnJZa3dlSDlWaWc4bkpkRFBaOFppcFM1MHpDckZDam51bGtaWXVUMkFjCnpGd3VZNlNpSytlVU1wRXlpVURlaUZjQy92bTdEYUsvWENTZnZadkJOOTJrb2p3Yk9ISUg1RDFGb0tVL2xrQnEKZTRpT2Q3ZWllWWIrS09KQjFhL1RCQWJVVVlsWU9heU5wSWFLdEdsenNZRmRsQ2VMYW9Tc1dMUHV2Wkw1b0VqVApHZytnVGlsUDlQeTg3U0lhRDY3SjdnNzhYaGxKOVBhbm1BaXdvdEJoV1YveFVHYWhyOWVvNWczQ2VpaFY1UEhRClVWSk03aXZHL0QvVU1xa1pPWkZicExLNUFnTUJBQUdqV1RCWE1BNEdBMVVkRHdFQi93UUVBd0lDcERBUEJnTlYKSFJNQkFmOEVCVEFEQVFIL01CMEdBMVVkRGdRV0JCUjlDU3JieU1vbE9RRElqck1OQzA0WWlMY1RRekFWQmdOVgpIUkVFRGpBTWdncHJkV0psY201bGRHVnpNQTBHQ1NxR1NJYjNEUUVCQ3dVQUE0SUJBUUFNd0UrMGsxa0JCd3VoCkp4YXdGSjltMnBVa1hHTUx4N3poUUZZNklveFJwcC80d1l3R1FSc25Nd3VDWHc2NndhbEVITlNDZHZJR3AxKzYKSVpxVHR2QUxEbXNNUDdNZWtRS1dORXZTc3Bnb1ZrblFoQjFWb29JZGtWRUFWRUVsQlBTWnhiMEQ4WG5yOFdTMApjUFZ4K0lDMVBYQ2piTkN6MXd6ODVVVEZ1eTRRT01nSXY1cWQ5N2ZCZ0sralRaTVBleUNTQVc4L2xlU21DanRTClQyMlFuT1lNYm9ZcDYvZDl5VTlsSUNHdWFwbHIvT2hreGNua08zT3lMb2pJUWhROXcwb0I2aGNLV0dnV1BVTTgKK2dvc0ZSWlFndldrUjQwZnZHdENGYVp1U1NMMHcrZTFYaUkrN1Y2SHdkQlY1THpIUzN2Yzh2RnMrd3ZQcTRTUApBbkROdjg3LwotLS0tLUVORCBDRVJUSUZJQ0FURS0tLS0tCg=="
            },
        ] [90m-> null[0m[0m
      [31m-[0m[0m created_at                    = "2026-11-27T22:33:13Z" [90m-> null[0m[0m
      [31m-[0m[0m enabled_cluster_log_types     = [] [90m-> null[0m[0m
      [31m-[0m[0m endpoint                      = "https://B9EBAC581AB990A8239685E8447E9A2A.gr7.us-east-1.eks.amazonaws.com" [90m-> null[0m[0m
      [31m-[0m[0m id                            = "k8s-lab-s11271932" [90m-> null[0m[0m
      [31m-[0m[0m identity                      = [
          [31m-[0m[0m {
              [31m-[0m[0m oidc = [
                  [31m-[0m[0m {
                      [31m-[0m[0m issuer = "https://oidc.eks.us-east-1.amazonaws.com/id/B9EBAC581AB990A8239685E8447E9A2A"
                    },
                ]
            },
        ] [90m-> null[0m[0m
      [31m-[0m[0m name                          = "k8s-lab-s11271932" [90m-> null[0m[0m
      [31m-[0m[0m platform_version              = "eks.9" [90m-> null[0m[0m
      [31m-[0m[0m role_arn                      = "arn:aws:iam::563364225515:role/k8s-lab-s11271932-cluster" [90m-> null[0m[0m
      [31m-[0m[0m status                        = "ACTIVE" [90m-> null[0m[0m
      [31m-[0m[0m tags                          = {} [90m-> null[0m[0m
      [31m-[0m[0m tags_all                      = {
          [31m-[0m[0m "project" = "k8s-lab"
          [31m-[0m[0m "session" = "s11271932"
        } [90m-> null[0m[0m
      [31m-[0m[0m version                       = "1.37" [90m-> null[0m[0m

      [31m-[0m[0m access_config {
          [31m-[0m[0m authentication_mode                         = "API" [90m-> null[0m[0m
          [31m-[0m[0m bootstrap_cluster_creator_admin_permissions = true [90m-> null[0m[0m
        }

      [31m-[0m[0m kubernetes_network_config {
          [31m-[0m[0m ip_family         = "ipv4" [90m-> null[0m[0m
          [31m-[0m[0m service_ipv4_cidr = "172.20.0.0/16" [90m-> null[0m[0m
            [90m# (1 unchanged attribute hidden)[0m[0m

          [31m-[0m[0m elastic_load_balancing {
              [31m-[0m[0m enabled = false [90m-> null[0m[0m
            }
        }

      [31m-[0m[0m upgrade_policy {
          [31m-[0m[0m support_type = "STANDARD" [90m-> null[0m[0m
        }

      [31m-[0m[0m vpc_config {
          [31m-[0m[0m cluster_security_group_id = "sg-047d8e515e3c24c94" [90m-> null[0m[0m
          [31m-[0m[0m endpoint_private_access   = true [90m-> null[0m[0m
          [31m-[0m[0m endpoint_public_access    = true [90m-> null[0m[0m
          [31m-[0m[0m public_access_cidrs       = [
              [31m-[0m[0m "187.3.149.145/32",
            ] [90m-> null[0m[0m
          [31m-[0m[0m security_group_ids        = [] [90m-> null[0m[0m
          [31m-[0m[0m subnet_ids                = [
              [31m-[0m[0m "subnet-00a46e49ae0188354",
              [31m-[0m[0m "subnet-0dead223c2ff472fa",
            ] [90m-> null[0m[0m
          [31m-[0m[0m vpc_id                    = "vpc-05e1bbf6116563fdd" [90m-> null[0m[0m
        }
    }

[1m  # aws_eks_node_group.lab[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_eks_node_group" "lab" {
      [31m-[0m[0m ami_type               = "AL2023_x86_64_STANDARD" [90m-> null[0m[0m
      [31m-[0m[0m arn                    = "arn:aws:eks:us-east-1:563364225515:nodegroup/k8s-lab-s11271932/workers/40d10f96-445e-c29e-de85-b59b9667ef5e" [90m-> null[0m[0m
      [31m-[0m[0m capacity_type          = "ON_DEMAND" [90m-> null[0m[0m
      [31m-[0m[0m cluster_name           = "k8s-lab-s11271932" [90m-> null[0m[0m
      [31m-[0m[0m disk_size              = 20 [90m-> null[0m[0m
      [31m-[0m[0m id                     = "k8s-lab-s11271932:workers" [90m-> null[0m[0m
      [31m-[0m[0m instance_types         = [
          [31m-[0m[0m "t3.medium",
        ] [90m-> null[0m[0m
      [31m-[0m[0m labels                 = {} [90m-> null[0m[0m
      [31m-[0m[0m node_group_name        = "workers" [90m-> null[0m[0m
      [31m-[0m[0m node_role_arn          = "arn:aws:iam::563364225515:role/k8s-lab-s11271932-node" [90m-> null[0m[0m
      [31m-[0m[0m release_version        = "1.37.1-20261119" [90m-> null[0m[0m
      [31m-[0m[0m resources              = [
          [31m-[0m[0m {
              [31m-[0m[0m autoscaling_groups              = [
                  [31m-[0m[0m {
                      [31m-[0m[0m name = "eks-workers-40d10f96-445e-c29e-de85-b59b9667ef5e"
                    },
                ]
                [90m# (1 unchanged attribute hidden)[0m[0m
            },
        ] [90m-> null[0m[0m
      [31m-[0m[0m status                 = "ACTIVE" [90m-> null[0m[0m
      [31m-[0m[0m subnet_ids             = [
          [31m-[0m[0m "subnet-00a46e49ae0188354",
          [31m-[0m[0m "subnet-0dead223c2ff472fa",
        ] [90m-> null[0m[0m
      [31m-[0m[0m tags                   = {} [90m-> null[0m[0m
      [31m-[0m[0m tags_all               = {
          [31m-[0m[0m "project" = "k8s-lab"
          [31m-[0m[0m "session" = "s11271932"
        } [90m-> null[0m[0m
      [31m-[0m[0m version                = "1.37" [90m-> null[0m[0m
        [90m# (1 unchanged attribute hidden)[0m[0m

      [31m-[0m[0m scaling_config {
          [31m-[0m[0m desired_size = 2 [90m-> null[0m[0m
          [31m-[0m[0m max_size     = 2 [90m-> null[0m[0m
          [31m-[0m[0m min_size     = 2 [90m-> null[0m[0m
        }

      [31m-[0m[0m update_config {
          [31m-[0m[0m max_unavailable            = 1 [90m-> null[0m[0m
          [31m-[0m[0m max_unavailable_percentage = 0 [90m-> null[0m[0m
        }
    }

[1m  # aws_iam_role.cluster[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_iam_role" "cluster" {
      [31m-[0m[0m arn                   = "arn:aws:iam::563364225515:role/k8s-lab-s11271932-cluster" [90m-> null[0m[0m
      [31m-[0m[0m assume_role_policy    = jsonencode(
            {
              [31m-[0m[0m Statement = [
                  [31m-[0m[0m {
                      [31m-[0m[0m Action    = "sts:AssumeRole"
                      [31m-[0m[0m Effect    = "Allow"
                      [31m-[0m[0m Principal = {
                          [31m-[0m[0m Service = "eks.amazonaws.com"
                        }
                    },
                ]
              [31m-[0m[0m Version   = "2012-10-17"
            }
        ) [90m-> null[0m[0m
      [31m-[0m[0m create_date           = "2026-11-27T22:32:45Z" [90m-> null[0m[0m
      [31m-[0m[0m force_detach_policies = false [90m-> null[0m[0m
      [31m-[0m[0m id                    = "k8s-lab-s11271932-cluster" [90m-> null[0m[0m
      [31m-[0m[0m managed_policy_arns   = [
          [31m-[0m[0m "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy",
        ] [90m-> null[0m[0m
      [31m-[0m[0m max_session_duration  = 3600 [90m-> null[0m[0m
      [31m-[0m[0m name                  = "k8s-lab-s11271932-cluster" [90m-> null[0m[0m
      [31m-[0m[0m path                  = "/" [90m-> null[0m[0m
      [31m-[0m[0m tags                  = {} [90m-> null[0m[0m
      [31m-[0m[0m tags_all              = {
          [31m-[0m[0m "project" = "k8s-lab"
          [31m-[0m[0m "session" = "s11271932"
        } [90m-> null[0m[0m
      [31m-[0m[0m unique_id             = "AROAYGKY74HVQV7FBSYLN" [90m-> null[0m[0m
        [90m# (3 unchanged attributes hidden)[0m[0m
    }

[1m  # aws_iam_role.node[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_iam_role" "node" {
      [31m-[0m[0m arn                   = "arn:aws:iam::563364225515:role/k8s-lab-s11271932-node" [90m-> null[0m[0m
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
      [31m-[0m[0m create_date           = "2026-11-27T22:32:45Z" [90m-> null[0m[0m
      [31m-[0m[0m force_detach_policies = false [90m-> null[0m[0m
      [31m-[0m[0m id                    = "k8s-lab-s11271932-node" [90m-> null[0m[0m
      [31m-[0m[0m managed_policy_arns   = [
          [31m-[0m[0m "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly",
          [31m-[0m[0m "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy",
          [31m-[0m[0m "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy",
        ] [90m-> null[0m[0m
      [31m-[0m[0m max_session_duration  = 3600 [90m-> null[0m[0m
      [31m-[0m[0m name                  = "k8s-lab-s11271932-node" [90m-> null[0m[0m
      [31m-[0m[0m path                  = "/" [90m-> null[0m[0m
      [31m-[0m[0m tags                  = {} [90m-> null[0m[0m
      [31m-[0m[0m tags_all              = {
          [31m-[0m[0m "project" = "k8s-lab"
          [31m-[0m[0m "session" = "s11271932"
        } [90m-> null[0m[0m
      [31m-[0m[0m unique_id             = "AROAYGKY74HVSAWGYURCP" [90m-> null[0m[0m
        [90m# (3 unchanged attributes hidden)[0m[0m
    }

[1m  # aws_iam_role_policy_attachment.cluster[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_iam_role_policy_attachment" "cluster" {
      [31m-[0m[0m id         = "k8s-lab-s11271932-cluster-20261127223247717000000003" [90m-> null[0m[0m
      [31m-[0m[0m policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy" [90m-> null[0m[0m
      [31m-[0m[0m role       = "k8s-lab-s11271932-cluster" [90m-> null[0m[0m
    }

[1m  # aws_iam_role_policy_attachment.node["arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"][0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_iam_role_policy_attachment" "node" {
      [31m-[0m[0m id         = "k8s-lab-s11271932-node-20261127223247501900000002" [90m-> null[0m[0m
      [31m-[0m[0m policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly" [90m-> null[0m[0m
      [31m-[0m[0m role       = "k8s-lab-s11271932-node" [90m-> null[0m[0m
    }

[1m  # aws_iam_role_policy_attachment.node["arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"][0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_iam_role_policy_attachment" "node" {
      [31m-[0m[0m id         = "k8s-lab-s11271932-node-20261127223247717600000004" [90m-> null[0m[0m
      [31m-[0m[0m policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy" [90m-> null[0m[0m
      [31m-[0m[0m role       = "k8s-lab-s11271932-node" [90m-> null[0m[0m
    }

[1m  # aws_iam_role_policy_attachment.node["arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"][0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_iam_role_policy_attachment" "node" {
      [31m-[0m[0m id         = "k8s-lab-s11271932-node-20261127223247487000000001" [90m-> null[0m[0m
      [31m-[0m[0m policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy" [90m-> null[0m[0m
      [31m-[0m[0m role       = "k8s-lab-s11271932-node" [90m-> null[0m[0m
    }

[1m  # aws_internet_gateway.lab[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_internet_gateway" "lab" {
      [31m-[0m[0m arn      = "arn:aws:ec2:us-east-1:563364225515:internet-gateway/igw-01b42a1dd01b74748" [90m-> null[0m[0m
      [31m-[0m[0m id       = "igw-01b42a1dd01b74748" [90m-> null[0m[0m
      [31m-[0m[0m owner_id = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m tags     = {
          [31m-[0m[0m "Name" = "k8s-lab-s11271932"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all = {
          [31m-[0m[0m "Name"    = "k8s-lab-s11271932"
          [31m-[0m[0m "project" = "k8s-lab"
          [31m-[0m[0m "session" = "s11271932"
        } [90m-> null[0m[0m
      [31m-[0m[0m vpc_id   = "vpc-05e1bbf6116563fdd" [90m-> null[0m[0m
    }

[1m  # aws_route_table.public[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_route_table" "public" {
      [31m-[0m[0m arn              = "arn:aws:ec2:us-east-1:563364225515:route-table/rtb-0a2835a0292ba2de8" [90m-> null[0m[0m
      [31m-[0m[0m id               = "rtb-0a2835a0292ba2de8" [90m-> null[0m[0m
      [31m-[0m[0m owner_id         = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m propagating_vgws = [] [90m-> null[0m[0m
      [31m-[0m[0m route            = [
          [31m-[0m[0m {
              [31m-[0m[0m cidr_block                 = "0.0.0.0/0"
              [31m-[0m[0m gateway_id                 = "igw-01b42a1dd01b74748"
                [90m# (11 unchanged attributes hidden)[0m[0m
            },
        ] [90m-> null[0m[0m
      [31m-[0m[0m tags             = {
          [31m-[0m[0m "Name" = "k8s-lab-s11271932-public"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all         = {
          [31m-[0m[0m "Name"    = "k8s-lab-s11271932-public"
          [31m-[0m[0m "project" = "k8s-lab"
          [31m-[0m[0m "session" = "s11271932"
        } [90m-> null[0m[0m
      [31m-[0m[0m vpc_id           = "vpc-05e1bbf6116563fdd" [90m-> null[0m[0m
    }

[1m  # aws_route_table_association.public[0][0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_route_table_association" "public" {
      [31m-[0m[0m id             = "rtbassoc-0b20020fa6505a271" [90m-> null[0m[0m
      [31m-[0m[0m route_table_id = "rtb-0a2835a0292ba2de8" [90m-> null[0m[0m
      [31m-[0m[0m subnet_id      = "subnet-0dead223c2ff472fa" [90m-> null[0m[0m
        [90m# (1 unchanged attribute hidden)[0m[0m
    }

[1m  # aws_route_table_association.public[1][0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_route_table_association" "public" {
      [31m-[0m[0m id             = "rtbassoc-08ac6577dc678c96c" [90m-> null[0m[0m
      [31m-[0m[0m route_table_id = "rtb-0a2835a0292ba2de8" [90m-> null[0m[0m
      [31m-[0m[0m subnet_id      = "subnet-00a46e49ae0188354" [90m-> null[0m[0m
        [90m# (1 unchanged attribute hidden)[0m[0m
    }

[1m  # aws_subnet.public[0][0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_subnet" "public" {
      [31m-[0m[0m arn                                            = "arn:aws:ec2:us-east-1:563364225515:subnet/subnet-0dead223c2ff472fa" [90m-> null[0m[0m
      [31m-[0m[0m assign_ipv6_address_on_creation                = false [90m-> null[0m[0m
      [31m-[0m[0m availability_zone                              = "us-east-1a" [90m-> null[0m[0m
      [31m-[0m[0m availability_zone_id                           = "use1-az1" [90m-> null[0m[0m
      [31m-[0m[0m cidr_block                                     = "10.78.0.0/24" [90m-> null[0m[0m
      [31m-[0m[0m enable_dns64                                   = false [90m-> null[0m[0m
      [31m-[0m[0m enable_lni_at_device_index                     = 0 [90m-> null[0m[0m
      [31m-[0m[0m enable_resource_name_dns_a_record_on_launch    = false [90m-> null[0m[0m
      [31m-[0m[0m enable_resource_name_dns_aaaa_record_on_launch = false [90m-> null[0m[0m
      [31m-[0m[0m id                                             = "subnet-0dead223c2ff472fa" [90m-> null[0m[0m
      [31m-[0m[0m ipv6_native                                    = false [90m-> null[0m[0m
      [31m-[0m[0m map_customer_owned_ip_on_launch                = false [90m-> null[0m[0m
      [31m-[0m[0m map_public_ip_on_launch                        = true [90m-> null[0m[0m
      [31m-[0m[0m owner_id                                       = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m private_dns_hostname_type_on_launch            = "ip-name" [90m-> null[0m[0m
      [31m-[0m[0m tags                                           = {
          [31m-[0m[0m "Name"                                    = "k8s-lab-s11271932-public-0"
          [31m-[0m[0m "kubernetes.io/cluster/k8s-lab-s11271932" = "shared"
          [31m-[0m[0m "kubernetes.io/role/elb"                  = "1"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all                                       = {
          [31m-[0m[0m "Name"                                    = "k8s-lab-s11271932-public-0"
          [31m-[0m[0m "kubernetes.io/cluster/k8s-lab-s11271932" = "shared"
          [31m-[0m[0m "kubernetes.io/role/elb"                  = "1"
          [31m-[0m[0m "project"                                 = "k8s-lab"
          [31m-[0m[0m "session"                                 = "s11271932"
        } [90m-> null[0m[0m
      [31m-[0m[0m vpc_id                                         = "vpc-05e1bbf6116563fdd" [90m-> null[0m[0m
        [90m# (4 unchanged attributes hidden)[0m[0m
    }

[1m  # aws_subnet.public[1][0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_subnet" "public" {
      [31m-[0m[0m arn                                            = "arn:aws:ec2:us-east-1:563364225515:subnet/subnet-00a46e49ae0188354" [90m-> null[0m[0m
      [31m-[0m[0m assign_ipv6_address_on_creation                = false [90m-> null[0m[0m
      [31m-[0m[0m availability_zone                              = "us-east-1b" [90m-> null[0m[0m
      [31m-[0m[0m availability_zone_id                           = "use1-az2" [90m-> null[0m[0m
      [31m-[0m[0m cidr_block                                     = "10.78.1.0/24" [90m-> null[0m[0m
      [31m-[0m[0m enable_dns64                                   = false [90m-> null[0m[0m
      [31m-[0m[0m enable_lni_at_device_index                     = 0 [90m-> null[0m[0m
      [31m-[0m[0m enable_resource_name_dns_a_record_on_launch    = false [90m-> null[0m[0m
      [31m-[0m[0m enable_resource_name_dns_aaaa_record_on_launch = false [90m-> null[0m[0m
      [31m-[0m[0m id                                             = "subnet-00a46e49ae0188354" [90m-> null[0m[0m
      [31m-[0m[0m ipv6_native                                    = false [90m-> null[0m[0m
      [31m-[0m[0m map_customer_owned_ip_on_launch                = false [90m-> null[0m[0m
      [31m-[0m[0m map_public_ip_on_launch                        = true [90m-> null[0m[0m
      [31m-[0m[0m owner_id                                       = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m private_dns_hostname_type_on_launch            = "ip-name" [90m-> null[0m[0m
      [31m-[0m[0m tags                                           = {
          [31m-[0m[0m "Name"                                    = "k8s-lab-s11271932-public-1"
          [31m-[0m[0m "kubernetes.io/cluster/k8s-lab-s11271932" = "shared"
          [31m-[0m[0m "kubernetes.io/role/elb"                  = "1"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all                                       = {
          [31m-[0m[0m "Name"                                    = "k8s-lab-s11271932-public-1"
          [31m-[0m[0m "kubernetes.io/cluster/k8s-lab-s11271932" = "shared"
          [31m-[0m[0m "kubernetes.io/role/elb"                  = "1"
          [31m-[0m[0m "project"                                 = "k8s-lab"
          [31m-[0m[0m "session"                                 = "s11271932"
        } [90m-> null[0m[0m
      [31m-[0m[0m vpc_id                                         = "vpc-05e1bbf6116563fdd" [90m-> null[0m[0m
        [90m# (4 unchanged attributes hidden)[0m[0m
    }

[1m  # aws_vpc.lab[0m will be [1m[31mdestroyed[0m
[0m  [31m-[0m[0m resource "aws_vpc" "lab" {
      [31m-[0m[0m arn                                  = "arn:aws:ec2:us-east-1:563364225515:vpc/vpc-05e1bbf6116563fdd" [90m-> null[0m[0m
      [31m-[0m[0m assign_generated_ipv6_cidr_block     = false [90m-> null[0m[0m
      [31m-[0m[0m cidr_block                           = "10.78.0.0/16" [90m-> null[0m[0m
      [31m-[0m[0m default_network_acl_id               = "acl-0039560808faf49c0" [90m-> null[0m[0m
      [31m-[0m[0m default_route_table_id               = "rtb-0a77bd87eb32b1075" [90m-> null[0m[0m
      [31m-[0m[0m default_security_group_id            = "sg-01c914cf150a8f3df" [90m-> null[0m[0m
      [31m-[0m[0m dhcp_options_id                      = "dopt-03f5f029e397be7d9" [90m-> null[0m[0m
      [31m-[0m[0m enable_dns_hostnames                 = true [90m-> null[0m[0m
      [31m-[0m[0m enable_dns_support                   = true [90m-> null[0m[0m
      [31m-[0m[0m enable_network_address_usage_metrics = false [90m-> null[0m[0m
      [31m-[0m[0m id                                   = "vpc-05e1bbf6116563fdd" [90m-> null[0m[0m
      [31m-[0m[0m instance_tenancy                     = "default" [90m-> null[0m[0m
      [31m-[0m[0m ipv6_netmask_length                  = 0 [90m-> null[0m[0m
      [31m-[0m[0m main_route_table_id                  = "rtb-0a77bd87eb32b1075" [90m-> null[0m[0m
      [31m-[0m[0m owner_id                             = "563364225515" [90m-> null[0m[0m
      [31m-[0m[0m tags                                 = {
          [31m-[0m[0m "Name" = "k8s-lab-s11271932"
        } [90m-> null[0m[0m
      [31m-[0m[0m tags_all                             = {
          [31m-[0m[0m "Name"    = "k8s-lab-s11271932"
          [31m-[0m[0m "project" = "k8s-lab"
          [31m-[0m[0m "session" = "s11271932"
        } [90m-> null[0m[0m
        [90m# (4 unchanged attributes hidden)[0m[0m
    }

[1mPlan:[0m [0m0 to add, 0 to change, 15 to destroy.

Changes to Outputs:
  [31m-[0m[0m cluster_name       = "k8s-lab-s11271932" [90m-> null[0m[0m
  [31m-[0m[0m kubernetes_version = "1.37" [90m-> null[0m[0m
  [31m-[0m[0m region             = "us-east-1" [90m-> null[0m[0m
[0m[1maws_route_table_association.public[0]: Destroying... [id=rtbassoc-0b20020fa6505a271][0m[0m
[0m[1maws_route_table_association.public[1]: Destroying... [id=rtbassoc-08ac6577dc678c96c][0m[0m
[0m[1maws_eks_node_group.lab: Destroying... [id=k8s-lab-s11271932:workers][0m[0m
[0m[1maws_route_table_association.public[1]: Destruction complete after 1s[0m
[0m[1maws_route_table_association.public[0]: Destruction complete after 1s[0m
[0m[1maws_route_table.public: Destroying... [id=rtb-0a2835a0292ba2de8][0m[0m
[0m[1maws_route_table.public: Destruction complete after 1s[0m
[0m[1maws_internet_gateway.lab: Destroying... [id=igw-01b42a1dd01b74748][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 00m10s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 00m10s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 00m20s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 00m20s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 00m30s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 00m30s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 00m40s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 00m40s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 00m50s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 00m50s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 01m00s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 01m00s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 01m10s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 01m10s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 01m20s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 01m20s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 01m30s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 01m30s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 01m40s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 01m40s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 01m50s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 01m50s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 02m00s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 02m00s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 02m10s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 02m10s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 02m20s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 02m20s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 02m30s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 02m30s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 02m40s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 02m40s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 02m50s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 02m50s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 03m00s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 03m00s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 03m10s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 03m10s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 03m20s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 03m20s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 03m30s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 03m30s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 03m40s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 03m40s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 03m50s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 03m50s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 04m00s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 04m00s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 04m10s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 04m10s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 04m20s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 04m20s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 04m30s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 04m30s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 04m40s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 04m40s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 04m50s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 04m50s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 05m00s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 05m00s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 05m10s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 05m10s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 05m20s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 05m20s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 05m30s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 05m30s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 05m40s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 05m40s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 05m50s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 05m50s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 06m00s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 06m00s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 06m10s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 06m10s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 06m20s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 06m20s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 06m30s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Still destroying... [id=igw-01b42a1dd01b74748, 06m30s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 06m40s elapsed][0m[0m
[0m[1maws_internet_gateway.lab: Destruction complete after 6m40s[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 06m50s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 07m00s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 07m10s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 07m20s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 07m30s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 07m40s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 07m50s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 08m00s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Still destroying... [id=k8s-lab-s11271932:workers, 08m10s elapsed][0m[0m
[0m[1maws_eks_node_group.lab: Destruction complete after 8m17s[0m
[0m[1maws_iam_role_policy_attachment.node["arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"]: Destroying... [id=k8s-lab-s11271932-node-20261127223247717600000004][0m[0m
[0m[1maws_iam_role_policy_attachment.node["arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"]: Destroying... [id=k8s-lab-s11271932-node-20261127223247487000000001][0m[0m
[0m[1maws_iam_role_policy_attachment.node["arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"]: Destroying... [id=k8s-lab-s11271932-node-20261127223247501900000002][0m[0m
[0m[1maws_eks_cluster.lab: Destroying... [id=k8s-lab-s11271932][0m[0m
[0m[1maws_iam_role_policy_attachment.node["arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"]: Destruction complete after 1s[0m
[0m[1maws_iam_role_policy_attachment.node["arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"]: Destruction complete after 1s[0m
[0m[1maws_iam_role_policy_attachment.node["arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"]: Destruction complete after 1s[0m
[0m[1maws_iam_role.node: Destroying... [id=k8s-lab-s11271932-node][0m[0m
[0m[1maws_iam_role.node: Destruction complete after 1s[0m
[0m[1maws_eks_cluster.lab: Still destroying... [id=k8s-lab-s11271932, 00m10s elapsed][0m[0m
[0m[1maws_eks_cluster.lab: Still destroying... [id=k8s-lab-s11271932, 00m20s elapsed][0m[0m
[0m[1maws_eks_cluster.lab: Still destroying... [id=k8s-lab-s11271932, 00m30s elapsed][0m[0m
[0m[1maws_eks_cluster.lab: Still destroying... [id=k8s-lab-s11271932, 00m40s elapsed][0m[0m
[0m[1maws_eks_cluster.lab: Still destroying... [id=k8s-lab-s11271932, 00m50s elapsed][0m[0m
[0m[1maws_eks_cluster.lab: Still destroying... [id=k8s-lab-s11271932, 01m00s elapsed][0m[0m
[0m[1maws_eks_cluster.lab: Still destroying... [id=k8s-lab-s11271932, 01m10s elapsed][0m[0m
[0m[1maws_eks_cluster.lab: Still destroying... [id=k8s-lab-s11271932, 01m20s elapsed][0m[0m
[0m[1maws_eks_cluster.lab: Still destroying... [id=k8s-lab-s11271932, 01m30s elapsed][0m[0m
[0m[1maws_eks_cluster.lab: Still destroying... [id=k8s-lab-s11271932, 01m40s elapsed][0m[0m
[0m[1maws_eks_cluster.lab: Still destroying... [id=k8s-lab-s11271932, 01m50s elapsed][0m[0m
[0m[1maws_eks_cluster.lab: Still destroying... [id=k8s-lab-s11271932, 02m00s elapsed][0m[0m
[0m[1maws_eks_cluster.lab: Still destroying... [id=k8s-lab-s11271932, 02m10s elapsed][0m[0m
[0m[1maws_eks_cluster.lab: Still destroying... [id=k8s-lab-s11271932, 02m20s elapsed][0m[0m
[0m[1maws_eks_cluster.lab: Still destroying... [id=k8s-lab-s11271932, 02m30s elapsed][0m[0m
[0m[1maws_eks_cluster.lab: Still destroying... [id=k8s-lab-s11271932, 02m40s elapsed][0m[0m
[0m[1maws_eks_cluster.lab: Still destroying... [id=k8s-lab-s11271932, 02m50s elapsed][0m[0m
[0m[1maws_eks_cluster.lab: Still destroying... [id=k8s-lab-s11271932, 03m00s elapsed][0m[0m
[0m[1maws_eks_cluster.lab: Still destroying... [id=k8s-lab-s11271932, 03m10s elapsed][0m[0m
[0m[1maws_eks_cluster.lab: Still destroying... [id=k8s-lab-s11271932, 03m20s elapsed][0m[0m
[0m[1maws_eks_cluster.lab: Still destroying... [id=k8s-lab-s11271932, 03m30s elapsed][0m[0m
[0m[1maws_eks_cluster.lab: Still destroying... [id=k8s-lab-s11271932, 03m40s elapsed][0m[0m
[0m[1maws_eks_cluster.lab: Destruction complete after 3m42s[0m
[0m[1maws_iam_role_policy_attachment.cluster: Destroying... [id=k8s-lab-s11271932-cluster-20261127223247717000000003][0m[0m
[0m[1maws_subnet.public[0]: Destroying... [id=subnet-0dead223c2ff472fa][0m[0m
[0m[1maws_subnet.public[1]: Destroying... [id=subnet-00a46e49ae0188354][0m[0m
[0m[1maws_iam_role_policy_attachment.cluster: Destruction complete after 0s[0m
[0m[1maws_iam_role.cluster: Destroying... [id=k8s-lab-s11271932-cluster][0m[0m
[0m[1maws_iam_role.cluster: Destruction complete after 0s[0m
[0m[1maws_subnet.public[0]: Destruction complete after 1s[0m
[0m[1maws_subnet.public[1]: Destruction complete after 1s[0m
[0m[1maws_vpc.lab: Destroying... [id=vpc-05e1bbf6116563fdd][0m[0m
[0m[1maws_vpc.lab: Destruction complete after 1s[0m
[0m[1m[32m
Destroy complete! Resources: 15 destroyed.[0m
23:02:15 Audit clean: nothing from the k8s-lab project remains.

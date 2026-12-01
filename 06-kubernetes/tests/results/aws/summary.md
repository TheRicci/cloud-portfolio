# aws session summary

- Region: `us-east-1`
- Requested Kubernetes version: `1.37` (actual: `1.37`)
- Nodes: `t3.medium x 2`
- Cluster create: `667s`
- Kubeconfig + API ready: `10s`
- Deploy v1: `14s`
- Failed test cases: `0`

| Case | Status | Seconds | Key observations |
| --- | --- | ---: | --- |
| `01-cluster-ready` | pass | 17 | cloud=aws, kubernetes_version=v1.37.1-eks-91f89a9, nodes_ready_seconds=3, node_type=t3.medium, node_os_image=Amazon Linux 2023.12.20261118, system_pods_ready_seconds=4, system_pod_count=6 |
| `02-first-rollout` | pass | 7 | rollout_seconds=2, pods_on_distinct_nodes=2 |
| `03-load-balancer` | pass | 13 | address_seconds=2, address_kind=dns-name, address=a08921d3b28c947cba7408cb12a2d7a3-2045048481.us-east-1.elb.amazonaws.com, load_balancer_type=classic, service_ports=80->http, service_node_port=31660 |
| `04-traffic-from-outside` | pass | 43 | seconds_to_first_answer=11, requests_sent=20, requests_wrong=0 |
| `05-cluster-dns` | pass | 19 | answer_inside_cluster=v1 |
| `06-rolling-update` | pass | 29 | update_seconds=4, requests_during_update=21, requests_failed=0 |
| `07-bad-release` | pass | 44 | ready_replicas_during_bad_release=2, requests_during_bad_release=36, requests_failed=0 |
| `08-rollback` | pass | 15 | rollback_seconds=4, revision_after_rollback=4 |
| `09-node-drain` | pass | 42 | drain_seconds=15, ready_replicas_while_drained=1, pending_pods_while_drained=1, recovery_seconds=3, requests_during_drain=34, requests_failed=0 |
| `10-insecure-pod-rejected` | pass | 4 | refusal_message=Error from server (Forbidden): error when creating "C:/Users/Ricci/Documents/GitHub/cloud-portfolio/06-kubernetes/tests/cases/../fixtures/privileged-pod.yaml": pods "should-be-refused" is forbidden: violates PodSecurity "restricted:latest": privileged (container "bad" must not set securityContext.pr |

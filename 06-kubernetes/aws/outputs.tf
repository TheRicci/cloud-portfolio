output "cluster_name" {
  value = aws_eks_cluster.lab.name
}

output "region" {
  value = var.region
}

output "kubernetes_version" {
  value = aws_eks_cluster.lab.version
}

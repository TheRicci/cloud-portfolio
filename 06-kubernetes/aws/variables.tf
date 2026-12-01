variable "region" {
  description = "AWS region. Use the same region every session."
  type        = string
}

variable "session_id" {
  description = "Short ID for this session. Used in names and tags."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes minor version, for example 1.34. Pick one that is in standard support today (verify on the EKS version page) and use the same minor on both clouds."
  type        = string

  validation {
    condition     = can(regex("^1\\.[0-9]+$", var.kubernetes_version))
    error_message = "kubernetes_version must look like 1.34."
  }
}

variable "node_instance_type" {
  description = "Worker node type. Two nodes are created."
  type        = string
  default     = "t3.medium"
}

variable "api_allowed_cidr" {
  description = "Your public IP as a /32. Only this address can reach the cluster API endpoint."
  type        = string

  validation {
    condition     = can(cidrhost(var.api_allowed_cidr, 0)) && endswith(var.api_allowed_cidr, "/32")
    error_message = "api_allowed_cidr must be a single address in /32 form, for example 203.0.113.7/32."
  }
}

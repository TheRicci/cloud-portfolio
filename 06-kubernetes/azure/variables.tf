variable "location" {
  description = "Azure region. Use the same region every session."
  type        = string
}

variable "session_id" {
  description = "Short ID for this session. Used in names and tags."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes minor version, for example 1.34, or null to let AKS pick its default. Prefer the same minor as on AWS, and one that is in standard support today (verify)."
  type        = string
  default     = null
}

variable "node_vm_size" {
  description = "Worker node size. Two nodes are created. Verify the price and the AKS system node pool rules before the first apply: small burstable B-series sizes may be refused for the system pool."
  type        = string
  default     = "Standard_D2s_v5"
}

variable "api_allowed_cidr" {
  description = "Your public IP as a /32. Only this address can reach the cluster API endpoint."
  type        = string

  validation {
    condition     = can(cidrhost(var.api_allowed_cidr, 0)) && endswith(var.api_allowed_cidr, "/32")
    error_message = "api_allowed_cidr must be a single address in /32 form, for example 203.0.113.7/32."
  }
}

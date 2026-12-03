variable "location" {
  description = "Azure region. Use the same region every session."
  type        = string
}

variable "session_id" {
  description = "Short ID for this session. Used in names and tags."
  type        = string
}

variable "allowed_cidr" {
  description = "Your public IP as a /32. Only this address can reach ports 22 and 80 on the web host."
  type        = string

  validation {
    condition     = can(cidrhost(var.allowed_cidr, 0)) && endswith(var.allowed_cidr, "/32")
    error_message = "allowed_cidr must be a single address in /32 form, for example 203.0.113.7/32."
  }
}

variable "ssh_public_key" {
  description = "Contents of your SSH public key. Never put a private key here."
  type        = string
}

variable "vm_size" {
  description = "Size of the three hosts. Verify it is offered in your region."
  type        = string
  default     = "Standard_B2ats_v2"
}

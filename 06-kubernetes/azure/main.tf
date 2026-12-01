locals {
  name = "k8s-lab-${var.session_id}"
  tags = {
    project = "k8s-lab"
    session = var.session_id
  }
}

resource "azurerm_resource_group" "lab" {
  name     = "rg-${local.name}"
  location = var.location
  tags     = local.tags
}

# AKS builds the virtual network, load balancer, public IPs and disks in a second resource
# group that it owns. It is named here so the teardown audit can find it by name.
resource "azurerm_kubernetes_cluster" "lab" {
  name                = "aks-${local.name}"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  dns_prefix          = local.name
  kubernetes_version  = var.kubernetes_version
  node_resource_group = "rg-${local.name}-nodes"
  tags                = local.tags

  # Free tier: no charge for the control plane, no uptime guarantee. Fine for minutes of testing.
  sku_tier = "Free"

  default_node_pool {
    name            = "default"
    node_count      = 2
    vm_size         = var.node_vm_size
    os_disk_size_gb = 64
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin    = "azure"
    network_policy    = "azure"
    load_balancer_sku = "standard"
  }

  api_server_access_profile {
    authorized_ip_ranges = [var.api_allowed_cidr]
  }
}

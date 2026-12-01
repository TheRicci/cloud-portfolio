terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source = "hashicorp/aws"
      # 5.60 or later: the cluster upgrade policy argument used below needs a recent 5.x.
      version = ">= 5.60, < 6.0"
    }
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      project = "k8s-lab"
      session = var.session_id
    }
  }
}

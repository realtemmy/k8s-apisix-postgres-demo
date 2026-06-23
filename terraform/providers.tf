terraform {
  required_version = ">=1.5.0"

  required_providers {
    kubernetes = {
        source = "hashicorp/kubernetes",
        version = "~> 2.31"
    }

    helm = {
        source = "hashicorp/helm",
        version = "~> 2.14"
    }

    kubectl = {
        source = "gavinbunney/kubectl",
        version = "~> 1.14"
    }
  }
}

provider "kubernetes" {
  config_path = "~/.kube/config"
}

provider "helm" {
  kubernetes {
    config_path = "~/.kube/config"
  }
}

provider "kubectl" {
  config_path = "~/.kube/config"
  load_config_file= true
}

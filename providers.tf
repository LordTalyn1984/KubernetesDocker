terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.0.0"
    }
  }
}

# We assume your kubeconfig is standard (~/.kube/config)
# This uses the current context (Docker Desktop)
provider "kubernetes" {
  config_path    = "~/.kube/config" 
  config_context = "docker-desktop" # Verify this context name via 'kubectl config get-contexts'
}
# Configure providers - update with your cluster details
provider "kubernetes" {
  config_path    = "~/.kube/config"
  config_context = var.kube_context != "" ? var.kube_context : null
}

provider "helm" {
  kubernetes = {
    config_path    = "~/.kube/config"
    config_context = var.kube_context != "" ? var.kube_context : null
  }
}

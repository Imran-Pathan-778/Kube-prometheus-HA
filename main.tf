terraform {
  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = ">= 2.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.0"
    }
    external = {
      source  = "hashicorp/external"
      version = ">= 2.0"
    }
  }
}

# Get current kubectl context
data "external" "kubectl_context" {
  program = ["sh", "-c", "echo '{\"context\":\"'$(kubectl config current-context)'\"}'"]
}

locals {
  kube_context = var.kube_context != "" ? var.kube_context : data.external.kubectl_context.result.context
}

# Create namespace
resource "kubernetes_namespace_v1" "observability" {
  count = var.create_namespace ? 1 : 0
  metadata {
    name = var.namespace
  }
}

# Storage Classes
resource "kubernetes_storage_class_v1" "prometheus" {
  metadata {
    name = var.prometheus_storage_class
  }
  storage_provisioner = "ebs.csi.aws.com"
  parameters = {
    type   = "gp3"
    fsType = "xfs"
  }
  reclaim_policy         = "Retain"
  allow_volume_expansion = true
  lifecycle {
    ignore_changes = [parameters]
  }
}

resource "kubernetes_storage_class_v1" "alertmanager" {
  metadata {
    name = var.alertmanager_storage_class
  }
  storage_provisioner = "ebs.csi.aws.com"
  parameters = {
    type   = "gp3"
    fsType = "xfs"
  }
  reclaim_policy         = "Retain"
  allow_volume_expansion = true
  lifecycle {
    ignore_changes = [parameters]
  }
}

resource "kubernetes_storage_class_v1" "grafana" {
  metadata {
    name = var.grafana_storage_class
  }
  storage_provisioner = "ebs.csi.aws.com"
  parameters = {
    type   = "gp3"
    fsType = "xfs"
  }
  reclaim_policy         = "Retain"
  allow_volume_expansion = true
  lifecycle {
    ignore_changes = [parameters]
  }
}

# Helm release for kube-prometheus-stack
resource "helm_release" "kube_prometheus_stack" {
  name             = "kube-prometheus-stack"
  repository       = "https://prometheus-community.github.io/helm-charts"
  chart            = "kube-prometheus-stack"
  version          = var.chart_version
  namespace        = var.namespace
  create_namespace = false  # Using kubernetes_namespace_v1 resource instead
  timeout          = 600

  values = [
    templatefile("${path.module}/values.yaml.tpl", {
      node_selector_key         = var.node_selector_key
      node_selector_value       = var.node_selector_value
      prometheus_storage        = var.prometheus_storage
      alertmanager_storage      = var.alertmanager_storage
      grafana_storage           = var.grafana_storage
      prometheus_storage_class  = var.prometheus_storage_class
      alertmanager_storage_class = var.alertmanager_storage_class
      grafana_storage_class     = var.grafana_storage_class
      namespace                 = var.namespace
    })
  ]

  depends_on = [
    kubernetes_storage_class_v1.prometheus,
    kubernetes_storage_class_v1.alertmanager,
    kubernetes_storage_class_v1.grafana,
    kubernetes_namespace_v1.observability
  ]
}

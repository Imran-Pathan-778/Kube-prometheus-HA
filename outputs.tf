output "namespace" {
  description = "Namespace where kube-prometheus-stack is deployed"
  value       = var.namespace
}

output "kube_context" {
  description = "Kubernetes context used for deployment"
  value       = local.kube_context
}

output "grafana_service" {
  description = "Grafana service name"
  value       = "${helm_release.kube_prometheus_stack.name}-grafana"
}

output "prometheus_service" {
  description = "Prometheus service name"
  value       = "${helm_release.kube_prometheus_stack.name}-prometheus"
}

output "alertmanager_service" {
  description = "Alertmanager service name"
  value       = "${helm_release.kube_prometheus_stack.name}-alertmanager"
}

output "helm_release_status" {
  description = "Helm release status"
  value       = helm_release.kube_prometheus_stack.status
}

output "node_selector" {
  description = "Node selector used for scheduling monitoring components"
  value       = {
    key   = var.node_selector_key
    value = var.node_selector_value
  }
}

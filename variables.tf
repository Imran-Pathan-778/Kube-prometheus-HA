variable "namespace" {
  description = "Kubernetes namespace for kube-prometheus-stack"
  type        = string
  default     = "observability-ns"
}

variable "kube_context" {
  description = "Kubernetes context to use (from kubectl config get-contexts)"
  type        = string
  default     = ""  # Empty = use current context
}

variable "chart_version" {
  description = "Helm chart version for kube-prometheus-stack"
  type        = string
  default     = "81.6.2"
}

variable "node_selector_key" {
  description = "Node selector label key"
  type        = string
  default     = "data-monitoring"
}

variable "node_selector_value" {
  description = "Node selector label value"
  type        = string
  default     = "true"
}

variable "prometheus_storage" {
  description = "Storage size for Prometheus"
  type        = string
  default     = "50Gi"
}

variable "alertmanager_storage" {
  description = "Storage size for Alertmanager"
  type        = string
  default     = "10Gi"
}

variable "grafana_storage" {
  description = "Storage size for Grafana"
  type        = string
  default     = "10Gi"
}

variable "prometheus_storage_class" {
  description = "Storage class name for Prometheus"
  type        = string
  default     = "obs-kube-prometheus"
}

variable "alertmanager_storage_class" {
  description = "Storage class name for Alertmanager"
  type        = string
  default     = "obs-kube-alertmanager"
}

variable "grafana_storage_class" {
  description = "Storage class name for Grafana"
  type        = string
  default     = "obs-kube-grafana"
}

variable "create_namespace" {
  description = "Create namespace (set false if already exists)"
  type        = bool
  default     = true
}

variable "create_storage_classes" {
  description = "Create storage classes (set false if already exist)"
  type        = bool
  default     = true
}

# Disable default alerting rules
defaultRules:
  create: false

# Prometheus configuration
prometheus:
  enabled: true
  prometheusSpec:
    nodeSelector:
      ${node_selector_key}: "${node_selector_value}"
    affinity:
      podAntiAffinity:
        requiredDuringSchedulingIgnoredDuringExecution:
          - labelSelector:
              matchLabels:
                app.kubernetes.io/name: alertmanager
            topologyKey: kubernetes.io/hostname
    storageSpec:
      volumeClaimTemplate:
        spec:
          storageClassName: ${prometheus_storage_class}
          accessModes:
            - ReadWriteOnce
          resources:
            requests:
              storage: ${prometheus_storage}

# Alertmanager configuration
alertmanager:
  enabled: true
  alertmanagerSpec:
    nodeSelector:
      ${node_selector_key}: "${node_selector_value}"
    affinity:
      podAntiAffinity:
        requiredDuringSchedulingIgnoredDuringExecution:
          - labelSelector:
              matchLabels:
                app.kubernetes.io/name: prometheus
            topologyKey: kubernetes.io/hostname
    storage:
      volumeClaimTemplate:
        spec:
          storageClassName: ${alertmanager_storage_class}
          accessModes:
            - ReadWriteOnce
          resources:
            requests:
              storage: ${alertmanager_storage}

# Grafana configuration
grafana:
  enabled: true
  nodeSelector:
    ${node_selector_key}: "${node_selector_value}"
  affinity:
    podAntiAffinity:
      requiredDuringSchedulingIgnoredDuringExecution:
        - labelSelector:
            matchLabels:
              app.kubernetes.io/name: prometheus
          topologyKey: kubernetes.io/hostname
        - labelSelector:
            matchLabels:
              app.kubernetes.io/name: alertmanager
          topologyKey: kubernetes.io/hostname
  persistence:
    enabled: true
    storageClassName: ${grafana_storage_class}
    accessModes:
      - ReadWriteOnce
    size: ${grafana_storage}
  # Keep all default dashboards in one folder
  sidecar:
    dashboards:
      enabled: true
      label: grafana_dashboard
      labelValue: "1"
      searchNamespace: ALL
      provider:
        name: default
        folder: "Default Dashboards"
        folderUid: "default-dashboards"
        disableDelete: false
        allowUiUpdates: true

# Prometheus Operator configuration
prometheusOperator:
  enabled: true
  nodeSelector:
    ${node_selector_key}: "${node_selector_value}"
  watchNamespaces:
    - ${namespace}
  admissionWebhooks:
    patch:
      # Let admission webhook jobs run on any node (short-lived cert creation jobs)
      nodeSelector: {}

# Kube-state-metrics
kube-state-metrics:
  nodeSelector:
    ${node_selector_key}: "${node_selector_value}"

# Node exporter - runs on all nodes, no nodeSelector restriction
prometheus-node-exporter:
  nodeSelector:
    kubernetes.io/os: linux
  tolerations:
    - effect: NoSchedule
      operator: Exists

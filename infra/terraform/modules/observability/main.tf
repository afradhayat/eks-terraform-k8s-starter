resource "kubernetes_namespace" "monitoring" {
  metadata { name = var.namespace }
}

resource "random_password" "grafana_admin" {
  length  = 16
  special = false
}

# kube-prometheus-stack
resource "helm_release" "kps" {
  name       = "kube-prometheus-stack"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "kube-prometheus-stack"
  namespace  = kubernetes_namespace.monitoring.metadata[0].name
  create_namespace = false

  set {
    name  = "grafana.adminPassword"
    value = random_password.grafana_admin.result
  }
}

# Loki
resource "helm_release" "loki" {
  name       = "loki"
  repository = "https://grafana.github.io/helm-charts"
  chart      = "loki"
  namespace  = kubernetes_namespace.monitoring.metadata[0].name
  create_namespace = false
}

# Promtail
resource "helm_release" "promtail" {
  name       = "promtail"
  repository = "https://grafana.github.io/helm-charts"
  chart      = "promtail"
  namespace  = kubernetes_namespace.monitoring.metadata[0].name
  create_namespace = false
  set {
    name  = "config.clients[0].url"
    value = "http://loki:3100/loki/api/v1/push"
  }
}

# Tempo
resource "helm_release" "tempo" {
  name       = "tempo"
  repository = "https://grafana.github.io/helm-charts"
  chart      = "tempo"
  namespace  = kubernetes_namespace.monitoring.metadata[0].name
  create_namespace = false
}

# OpenTelemetry Collector (gateway mode)
resource "helm_release" "otelcol" {
  name       = "otelcol"
  repository = "https://open-telemetry.github.io/opentelemetry-helm-charts"
  chart      = "opentelemetry-collector"
  namespace  = kubernetes_namespace.monitoring.metadata[0].name
  create_namespace = false

  set { name = "mode"; value = "deployment" }
  set { name = "config.exporters.otlp.endpoint"; value = "tempo:4317" }
  set { name = "config.service.pipelines.traces.exporters[0]"; value = "otlp" }
}

output "grafana_admin_password" {
  value     = random_password.grafana_admin.result
  sensitive = true
}

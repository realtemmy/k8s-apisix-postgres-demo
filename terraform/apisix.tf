resource "helm_release" "apisix" {
  name             = "apisix"
  repository       = "https://charts.apiseven.com"
  chart            = "apisix"
  version          = "2.15.0"
  namespace        = kubernetes_namespace.demo.metadata[0].name
  create_namespace = false
  timeout          = 600

  set {
    name  = "ingress-controller.enabled"
    value = "true"
  }

  set {
    name  = "ingress-controller.config.apisix.serviceNamespace"
    value = kubernetes_namespace.demo.metadata[0].name
  }

  set {
    name  = "service.type"
    value = "NodePort"
  }

  set {
    name  = "gateway.type"
    value = "NodePort"
  }
  
  set {
    name  = "etcd.replicaCount"
    value = "1"
  }

  depends_on = [kubernetes_namespace.demo]
}

# To create an ApisixRoute Object
resource "kubectl_manifest" "backend_route" {
  yaml_body = <<-YAML
    apiVersion: apisix.apache.org/v2
    kind: ApisixRoute
    metadata:
      name: backend-api-route
      namespace: ${kubernetes_namespace.demo.metadata[0].name}
    spec:
      http:
        - name: backend-api
          match:
            hosts:
              - "demo.local"
            paths:
              - "/*"
          backends:
            - serviceName: ${kubernetes_service.backend.metadata[0].name}
              servicePort: 80
  YAML

  depends_on = [helm_release.apisix, kubernetes_service.backend]
}

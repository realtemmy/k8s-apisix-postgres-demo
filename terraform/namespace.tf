resource "kubernetes_namespace" "demo" {
  metadata {
    name = var.namespace
    labels = {
        managed-by = "terraform"
        purpose = "k8s-apisix-postgres-demo"
    }
  }
}

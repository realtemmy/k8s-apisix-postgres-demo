resource "kubernetes_deployment" "backend" {
    metadata {
        name = "backend-api"
        namespace = kubernetes_namespace.demo.metadata[0].name
        labels = { app = "backend-api" }
    }

    spec {
        replicas = 1

        selector {
          match_labels = { app = "backend-api" }
        }

        template {
           metadata {
            labels = { app = "backend-api" }
           }

           spec {
            container {
                name = "backend-api"
                image = var.backend_image
                image_pull_policy = "Never"

                port {
                  container_port = 3000
                }

                env {
                  name = "PGHOST"
                  value = kubernetes_service.postgres.metadata[0].name
                }

                env {
                    name = "PGPORT"
                    value = "5432"
                }

                env {
                    name = "PGUSER"
                    value_from {
                      secret_key_ref {
                        name = kubernetes_secret.postgres.metadata[0].name
                        key = "POSTGRES_USER"
                      }
                    }
                }

                env {
                    name = "PGPASSWORD"
                    value_from {
                      secret_key_ref {
                        name = kubernetes_secret.postgres.metadata[0].name
                        key = "POSTGRES_PASSWORD"
                      }
                    }
                }

                env {
                    name = "PGDATABASE"
                    value_from {
                      secret_key_ref {
                        name = kubernetes_secret.postgres.metadata[0].name
                        key = "POSTGRES_DB"
                      }
                    }
                }

                readiness_probe {
                  http_get {
                    path = "/readyz"
                    port = 3000
                  }
                  initial_delay_seconds = 5
                  period_seconds = 5
                }

                liveness_probe {
                  http_get {
                    path = "/healthz"
                    port = 3000
                  }
                  initial_delay_seconds = 10
                  period_seconds = 10
                }

                resources {
                  requests = {
                    cpu = "100m"
                    memory = "128Mi"
                  }
                  limits = {
                    cpu = "300m"
                    memory = "256Mi"
                  }
                }
            }

           }
        }
    }

    depends_on = [ kubernetes_service.postgres ]
}

resource "kubernetes_service" "backend" {
    metadata {
      name = "backend-api"
      namespace = kubernetes_namespace.demo.metadata[0].name
    }

    spec {
        selector = { app = "backend-api" }

        port {
            port = 80
            target_port = 3000 // Backend listens on 3000, but service is exposed on 80..apisix will talk directly to backend-api:80
        }

        type = "ClusterIP"
    }
}

variable "namespace" {
    description = "Kubernetes namespace for thw whole demo stack"
    type = string
    default = "demo"
}

variable "postgres_db" {
    type = string
    default = "demo_db"
}

variable "postgres_user" {
    type = string
    default = "demo_user"
}

variable "postgres_password" {
    description = "Postgres Password"
    type = string
    sensitive = true
    default = "demo_pass"
}

variable "backend_image" {
    description = "Backend image loaded into minikube"
    type = string
    default = "k8s-api-demo:latest"
}

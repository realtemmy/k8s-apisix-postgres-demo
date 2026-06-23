output "namespace" {
    value = kubernetes_namespace.demo.metadata[0].name
}

output "next_steps" {
  value = <<-EOT
    1. kubectl get pods -n ${kubernetes_namespace.demo.metadata[0].name}
    2. kubectl get svc -n ${kubernetes_namespace.demo.metadata[0].name}
    3. minikube service apisix-gateway -n ${kubernetes_namespace.demo.metadata[0].name} --url
    4. curl <that-url>/
    5. Run scripts/03-tunnel.sh for public access
  EOT
}

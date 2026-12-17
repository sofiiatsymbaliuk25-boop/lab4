output "url" {
  description = "Answers from proxy"
  value       = "http://${var.bind_ip}:${var.port}/"
}
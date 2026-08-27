output "n8n_url" {
  description = "URL para acceder a n8n"
  value       = "http://localhost:${var.n8n_port}"
}

output "n8n_user" {
  description = "Usuario de acceso"
  value       = var.n8n_user
}

output "n8n_password" {
  description = "Contraseña de acceso"
  value       = var.n8n_password
  sensitive   = true
}

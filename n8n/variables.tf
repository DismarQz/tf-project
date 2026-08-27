variable "n8n_port" {
  description = "Puerto local donde estará disponible n8n"
  type        = number
  default     = 5678
}

variable "n8n_user" {
  description = "Usuario para acceder a n8n"
  type        = string
  default     = "admin"
}

variable "n8n_password" {
  description = "Contraseña para acceder a n8n"
  type        = string
  sensitive   = true
  default     = "changeme123"
}

variable "postgres_password" {
  description = "Contraseña de PostgreSQL"
  type        = string
  sensitive   = true
  default     = "n8n_postgres_pass"
}

variable "n8n_version" {
  description = "Versión de n8n a usar"
  type        = string
  default     = "latest"
}

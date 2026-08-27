# ── Red interna para comunicación entre contenedores ──────────────────────────
resource "docker_network" "n8n_net" {
  name = "n8n_network"
}

# ── Volúmenes persistentes ─────────────────────────────────────────────────────
resource "docker_volume" "postgres_data" {
  name = "n8n_postgres_data"
}

resource "docker_volume" "n8n_data" {
  name = "n8n_data"
}

# ── Imágenes ───────────────────────────────────────────────────────────────────
resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "n8n" {
  name         = "n8nio/n8n:${var.n8n_version}"
  keep_locally = true
}

# ── PostgreSQL ─────────────────────────────────────────────────────────────────
resource "docker_container" "postgres" {
  name    = "n8n_postgres"
  image   = docker_image.postgres.image_id
  restart = "unless-stopped"

  networks_advanced {
    name = docker_network.n8n_net.name
  }

  env = [
    "POSTGRES_USER=n8n",
    "POSTGRES_PASSWORD=${var.postgres_password}",
    "POSTGRES_DB=n8n",
  ]

  volumes {
    volume_name    = docker_volume.postgres_data.name
    container_path = "/var/lib/postgresql/data"
  }

  healthcheck {
    test         = ["CMD-SHELL", "pg_isready -U n8n"]
    interval     = "10s"
    timeout      = "5s"
    retries      = 5
    start_period = "10s"
  }
}

# ── n8n ────────────────────────────────────────────────────────────────────────
resource "docker_container" "n8n" {
  name    = "n8n"
  image   = docker_image.n8n.image_id
  restart = "unless-stopped"

  networks_advanced {
    name = docker_network.n8n_net.name
  }

  ports {
    internal = 5678
    external = var.n8n_port
  }

  env = [
    # Base de datos
    "DB_TYPE=postgresdb",
    "DB_POSTGRESDB_HOST=${docker_container.postgres.name}",
    "DB_POSTGRESDB_PORT=5432",
    "DB_POSTGRESDB_DATABASE=n8n",
    "DB_POSTGRESDB_USER=n8n",
    "DB_POSTGRESDB_PASSWORD=${var.postgres_password}",

    # Autenticación básica
    "N8N_BASIC_AUTH_ACTIVE=true",
    "N8N_BASIC_AUTH_USER=${var.n8n_user}",
    "N8N_BASIC_AUTH_PASSWORD=${var.n8n_password}",

    # Configuración general
    "N8N_HOST=localhost",
    "N8N_PORT=5678",
    "N8N_PROTOCOL=http",
    "WEBHOOK_URL=http://localhost:${var.n8n_port}/",
    "GENERIC_TIMEZONE=America/Santiago",
    "TZ=America/Santiago",
  ]

  volumes {
    volume_name    = docker_volume.n8n_data.name
    container_path = "/home/node/.n8n"
  }

  depends_on = [docker_container.postgres]
}

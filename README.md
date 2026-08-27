# tf-project

Proyecto de infraestructura local usando **Terraform + Docker**. Permite levantar y destruir stacks de herramientas de forma controlada, reproducible y versionada.

## Estructura

```
tf-project/
├── .env.example        # Plantilla de variables de entorno (copiar como .env)
├── .gitignore          # Excluye .env, tfstate y caché de Terraform
├── Makefile            # Comandos del día a día
└── n8n/                # Stack de automatización n8n + PostgreSQL
    ├── main.tf         # Red, volúmenes y contenedores Docker
    ├── variables.tf    # Declaración de variables
    ├── outputs.tf      # Outputs: URL, usuario
    └── versions.tf     # Provider kreuzwerker/docker ~> 3.0
```

## Stacks disponibles

### `n8n/`
Stack de automatización de workflows con persistencia en PostgreSQL.

| Servicio | Imagen | Puerto |
|----------|--------|--------|
| n8n | `n8nio/n8n:latest` | `5678` |
| PostgreSQL | `postgres:16-alpine` | interno |

Recursos que crea Terraform:
- Red Docker interna (`n8n_network`)
- Volumen para datos de n8n (`n8n_data`)
- Volumen para datos de PostgreSQL (`n8n_postgres_data`)
- Contenedor `n8n_postgres`
- Contenedor `n8n`

## Requisitos

- [Terraform](https://www.terraform.io/) >= 1.5.0
- [Docker Desktop](https://www.docker.com/products/docker-desktop/)

## Configuración inicial

```bash
# 1. Clona el repositorio
git clone https://github.com/DismarQz/tf-project.git
cd tf-project

# 2. Crea tu archivo de variables
cp .env.example .env

# 3. Edita .env con tus credenciales
nano .env
```

El archivo `.env` usa el prefijo `TF_VAR_` para que Terraform lea las variables automáticamente:

```bash
export TF_VAR_n8n_port=5678
export TF_VAR_n8n_user=admin
export TF_VAR_n8n_password=tu_password_seguro
export TF_VAR_postgres_password=tu_postgres_password
export TF_VAR_n8n_version=latest
```

## Uso

Todos los comandos se ejecutan desde la raíz del proyecto con `.env` cargado.

```bash
source .env

make init    # Inicializa Terraform (solo la primera vez)
make plan    # Previsualiza los cambios antes de aplicar
make up      # Levanta el stack
make down    # Destruye el stack (los volúmenes persisten)
```

Una vez levantado, accede a n8n en:
```
http://localhost:5678
```

## Seguridad

- El archivo `.env` está en `.gitignore` — **nunca se sube al repositorio**
- El `terraform.tfstate` también está excluido — contiene información sensible
- Usar `.env.example` como referencia para onboarding sin exponer credenciales

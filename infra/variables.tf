# Variables = perillas del diseño (como argumentos de un script).

variable "aws_region" {
  description = "Region AWS del diseño (ej. us-east-1). No implica gasto hasta un apply."
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Nombre de ambiente lógico (lab, dev)."
  type        = string
  default     = "lab"
}

variable "project_name" {
  description = "Prefijo de nombres de recursos."
  type        = string
  default     = "nodo-ruta"
}

variable "container_port" {
  description = "Puerto HTTP dentro del contenedor (igual que app.py / EXPOSE 8080)."
  type        = number
  default     = 8080
}

variable "desired_count" {
  description = "Cantidad de tareas Fargate (= app1 + app2 en local)."
  type        = number
  default     = 2
}

variable "health_check_path" {
  description = "Ruta del health check activo del ALB (equivalente a /health local)."
  type        = string
  default     = "/health"
}

variable "github_org_or_user" {
  description = "Dueño del repo en GitHub para OIDC (sin llaves de acceso largas)."
  type        = string
  default     = "jfgarci2"
}

variable "github_repo" {
  description = "Nombre del repositorio GitHub."
  type        = string
  default     = "nodo-ruta-reto2"
}

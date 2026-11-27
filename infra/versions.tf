# Versiones: qué "herramientas" usa este diseño.
# NUNCA ejecutes terraform apply en este reto (costo $0).

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Sin backend remoto a propósito: solo validamos en local/CI.
}

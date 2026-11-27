# Provider = el "conector" a AWS.
# region se elige por variable; no hardcodear secretos aquí.

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "nodo-ruta"
      Environment = var.environment
      ManagedBy   = "terraform"
      Purpose     = "lab-design-only-no-apply"
    }
  }
}

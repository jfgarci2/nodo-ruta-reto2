# HTTPS (ACM) + OIDC GitHub (sin Access Keys largas en el repo).
# Nota: un certificado ACM real necesita un dominio validado.
# Aquí documentamos el patrón; el listener HTTPS se activaría con un cert válido.

# --- OIDC: GitHub Actions asume un rol IAM sin guardar secretos AWS en el repo ---

resource "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"

  client_id_list = ["sts.amazonaws.com"]

  # Thumbprint documentado por AWS/GitHub para este IdP (diseño de lab).
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1"]
}

data "aws_caller_identity" "current" {}

resource "aws_iam_role" "github_actions" {
  name = "${var.project_name}-${var.environment}-gha"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Federated = aws_iam_openid_connect_provider.github.arn
      }
      Action = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
        }
        StringLike = {
          "token.actions.githubusercontent.com:sub" = "repo:${var.github_org_or_user}/${var.github_repo}:*"
        }
      }
    }]
  })
}

# Política mínima de ejemplo: subir imagen a ECR (ampliar solo lo necesario).
resource "aws_iam_role_policy" "github_actions_ecr" {
  name = "${var.project_name}-gha-ecr"
  role = aws_iam_role.github_actions.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ecr:GetAuthorizationToken"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:CompleteLayerUpload",
          "ecr:InitiateLayerUpload",
          "ecr:PutImage",
          "ecr:UploadLayerPart",
          "ecr:BatchGetImage",
          "ecr:GetDownloadUrlForLayer"
        ]
        Resource = aws_ecr_repository.app.arn
      }
    ]
  })
}

# Placeholder didáctico HTTPS:
# En un apply real: aws_acm_certificate + validation DNS + listener 443.
# Sin dominio del curso NO creamos el certificado aquí para evitar recursos huérfanos.
# Equivalencia: tráfico cifrado hasta el ALB (en local NGINX iba en HTTP a 8090).

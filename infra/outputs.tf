# Outputs = lo que "devolvería" el diseño tras un apply (aquí solo documentan el mapa).

output "mapa_local_vs_aws" {
  description = "Equivalencias didácticas local → nube"
  value = {
    nginx_local    = "aws_lb (ALB)"
    app1_app2      = "aws_ecs_service desired_count=2 en 2 AZ"
    data_pedidos   = "aws_s3_bucket versionado"
    respaldos      = "versionado S3 (o AWS Backup en un diseño mayor)"
    compose_logs   = "CloudWatch Logs"
    docker_image   = "ECR"
    github_no_keys = "OIDC IAM role"
  }
}

output "alb_dns_name" {
  description = "DNS público del ALB (existiría tras apply)."
  value       = aws_lb.main.dns_name
}

output "s3_data_bucket" {
  description = "Bucket de datos/versionado."
  value       = aws_s3_bucket.data.id
}

output "ecr_repository_url" {
  description = "URL del repositorio de imágenes."
  value       = aws_ecr_repository.app.repository_url
}

output "ecs_cluster_name" {
  value = aws_ecs_cluster.main.name
}

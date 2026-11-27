# infra/ — Diseño AWS con Terraform (SIN apply)

## Estructura (como en Platzi)

| Archivo | Rol |
|---|---|
| `versions.tf` | Versión de Terraform y providers |
| `providers.tf` | Conector AWS + tags |
| `variables.tf` | Perillas de entrada |
| `main.tf` | Recursos (VPC, ALB, ECS, S3, ECR, OIDC) |
| `outputs.tf` | Salidas / mapa local→AWS |

Antes lo partí en varios `.tf` por tema (válido también). Terraform **junta todos** los `.tf` de la carpeta; Platzi suele poner todo el cuerpo en `main.tf`.

## Regla de oro

```text
OK:   terraform fmt
OK:   terraform init -backend=false
OK:   terraform validate
NO:   terraform apply   ← genera costo / recursos reales
```

## Mapa local → AWS

| Local | Este diseño |
|---|---|
| NGINX | ALB + target group + health `/health` |
| app1, app2 | ECS Fargate `desired_count=2` en 2 AZ |
| `data/pedidos.json` | S3 con versionado |
| `respaldos/` | Versionado S3 |
| `docker compose logs` | CloudWatch Logs |
| Imagen Docker | ECR |
| GitHub sin llaves | OIDC → rol IAM |

## Validar (Ubuntu/WSL o PowerShell si tienes Terraform)

```bash
cd infra
terraform fmt
terraform init -backend=false
terraform validate
```

## Costos (solo factores; no inventar precios)

- Horas de ALB
- vCPU / memoria / horas de tareas Fargate
- Almacenamiento y peticiones S3
- Transferencia de datos
- Ingesta/retención de logs CloudWatch

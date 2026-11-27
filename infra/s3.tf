# S3 versionado = data/pedidos.json + respaldos/ del lab.
# Analogía: caja fuerte con historial de versiones (no un USB en el PC).

resource "aws_s3_bucket" "data" {
  bucket_prefix = "${var.project_name}-${var.environment}-data-"
  tags          = { Name = "${var.project_name}-data" }
}

resource "aws_s3_bucket_versioning" "data" {
  bucket = aws_s3_bucket.data.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "data" {
  bucket = aws_s3_bucket.data.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "data" {
  bucket                  = aws_s3_bucket.data.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

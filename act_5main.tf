terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.16"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# 1. Crear el Bucket S3
resource "aws_s3_bucket" "mi_web_estatica" {
  bucket = "diego-act5-web-completo" 
}

# 2. Configurar el Bucket como Servidor Web Estático
resource "aws_s3_bucket_website_configuration" "config_web" {
  bucket = aws_s3_bucket.mi_web_estatica.id

  index_document {
    suffix = "index.html"
  }
}

# 3. Desactivar por completo el Bloqueo de Acceso Público
resource "aws_s3_bucket_public_access_block" "desbloquear_publico" {
  bucket = aws_s3_bucket.mi_web_estatica.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# 4. Política de AWS para hacer que todo sea público automáticamente
resource "aws_s3_bucket_policy" "permitir_acceso_publico" {
  depends_on = [aws_s3_bucket_public_access_block.desbloquear_publico]

  bucket = aws_s3_bucket.mi_web_estatica.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.mi_web_estatica.arn}/*"
      }
    ]
  })
}
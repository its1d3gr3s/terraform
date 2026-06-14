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

# 1. Creación del Bucket S3
resource "aws_s3_bucket" "mi_bucket_publico" {
 
  bucket = "diego-act4-s3-navegador" 

  tags = {
    Name = "Bucket-Actividad4"
  }
}

# 2. Desactivar el bloqueo de acceso público de AWS 
resource "aws_s3_bucket_public_access_block" "desbloquear_publico" {
  bucket = aws_s3_bucket.mi_bucket_publico.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# 3. Configurar los controles de propiedad
resource "aws_s3_bucket_ownership_controls" "propietario_s3" {
  bucket = aws_s3_bucket.mi_bucket_publico.id
  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

# 4. Dar permiso de lectura pública
resource "aws_s3_bucket_acl" "acl_publica" {
  depends_on = [
    aws_s3_bucket_public_access_block.desbloquear_publico,
    aws_s3_bucket_ownership_controls.propietario_s3,
  ]

  bucket = aws_s3_bucket.mi_bucket_publico.id
  acl    = "public-read"
}
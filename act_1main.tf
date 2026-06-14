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

resource "aws_instance" "mi_servidor" {
  ami           = "ami-0b75f821522bcff85"
  instance_type = "t2.micro"

  tags = {
    Name = "Instancia-Actividad1"
  }
}
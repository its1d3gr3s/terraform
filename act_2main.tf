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

# Crear el Security Group para abrir el puerto 22 (SSH)
resource "aws_security_group" "permitir_ssh_debian" {
  name        = "permitir_ssh_debian"
  description = "Permitir entrada por el puerto 22"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Permite entrar desde cualquier sitio
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1" # Permite salida total a internet
    cidr_blocks = ["0.0.0.0/0"]
  }
}


resource "aws_instance" "mi_servidor_ssh" {
  ami                    = "ami-0b75f821522bcff85" 
  instance_type          = "t2.micro"
  key_name               = "claveterra"          
  vpc_security_group_ids = [aws_security_group.permitir_ssh_debian.id]

  tags = {
    Name = "Instancia-Actividad2"
  }
}
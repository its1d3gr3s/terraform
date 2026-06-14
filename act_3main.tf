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


# 1. INFRAESTRUCTURA DE RED (VPC)


# red principal
resource "aws_vpc" "mi_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true

  tags = { Name = "VPC-Actividad3" }
}

# subred
resource "aws_subnet" "mi_subred" {
  vpc_id                  = aws_vpc.mi_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true # Para que la máquina tenga IP pública automática

  tags = { Name = "Subred-Actividad3" }
}

# Internet Gateway 
resource "aws_internet_gateway" "mi_igw" {
  vpc_id = aws_vpc.mi_vpc.id

  tags = { Name = "IGW-Actividad3" }
}

# Tabla de rutas para desviar el tráfico hacia el Internet Gateway
resource "aws_route_table" "mi_tabla_rutas" {
  vpc_id = aws_vpc.mi_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.mi_igw.id
  }

  tags = { Name = "Rutas-Actividad3" }
}

# Asociar la tabla de rutas con nuestra subred
resource "aws_route_table_association" "asociacion_rutas" {
  subnet_id      = aws_subnet.mi_subred.id
  route_table_id = aws_route_table.mi_tabla_rutas.id
}



# 2. SEGURIDAD (Security Group)


resource "aws_security_group" "seguridad_web" {
  name        = "seguridad_web"
  description = "Permitir SSH y HTTP"
  vpc_id      = aws_vpc.mi_vpc.id # Enlazado a nuestra nueva VPC

  # Puerto 22 para entrar por SSH
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Puerto 80 para cuando instales el servidor web a mano
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }


  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}




resource "aws_instance" "servidor_web" {
  ami                    = "ami-0b75f821522bcff85" 
  instance_type          = "t2.micro"
  key_name               = "claveterra"            
  
  # Conectamos la máquina a nuestra subred y nuestro cortafuegos
  subnet_id              = aws_subnet.mi_subred.id
  vpc_security_group_ids = [aws_security_group.seguridad_web.id]

  tags = { Name = "Servidor-Web-Actividad3" }
}
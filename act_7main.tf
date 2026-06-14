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

# variable
variable "nombre_proyecto" {
  description = "El nombre del proyecto que usaremos como prefijo"
  type        = string
  default     = "projecte-camisetes" 
}

# 1. INFRAESTRUCTURA DE RED (VPC)

resource "aws_vpc" "mi_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true

  tags = { Name = "${var.nombre_proyecto}-vpc" } 
}

resource "aws_subnet" "mi_subred" {
  vpc_id                  = aws_vpc.mi_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true

  tags = { Name = "${var.nombre_proyecto}-subnet" }
}

resource "aws_internet_gateway" "mi_igw" {
  vpc_id = aws_vpc.mi_vpc.id

  tags = { Name = "${var.nombre_proyecto}-igw" }
}

resource "aws_route_table" "mi_tabla_rutas" {
  vpc_id = aws_vpc.mi_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.mi_igw.id
  }

  tags = { Name = "${var.nombre_proyecto}-route-table" }
}

resource "aws_route_table_association" "asociacion_rutas" {
  subnet_id      = aws_subnet.mi_subred.id
  route_table_id = aws_route_table.mi_tabla_rutas.id
}



# 2. SEGURIDAD (Security Group)


resource "aws_security_group" "seguridad_web" {
  name        = "${var.nombre_proyecto}-security-group"
  description = "Permitir SSH y HTTP"
  vpc_id      = aws_vpc.mi_vpc.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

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


# 3. INSTANCIA DEBIAN 13


resource "aws_instance" "servidor_web" {
  ami                    = "ami-0b75f821522bcff85" 
  instance_type          = "t2.micro"
  key_name               = "claveterra"            
  
  subnet_id              = aws_subnet.mi_subred.id
  vpc_security_group_ids = [aws_security_group.seguridad_web.id]

  tags = { Name = "${var.nombre_proyecto}-servidor" }
}
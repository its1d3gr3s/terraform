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

variable "nombre_proyecto" {
  type    = string
  default = "projecte-llibres"
}


# 1. INFRAESTRUCTURA DE RED (VPC Y SUBREDES)


resource "aws_vpc" "mi_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  tags                 = { Name = "${var.nombre_proyecto}-vpc" }
}

# Subred Pública 
resource "aws_subnet" "subred_publica" {
  vpc_id                  = aws_vpc.mi_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  tags                 = { Name = "${var.nombre_proyecto}-subnet-publica" }
}

# Subred Privada 
resource "aws_subnet" "subred_privada" {
  vpc_id                  = aws_vpc.mi_vpc.id
  cidr_block              = "10.0.2.0/24"
  map_public_ip_on_launch = false
  tags                 = { Name = "${var.nombre_proyecto}-subnet-privada" }
}

# Internet Gateway 
resource "aws_internet_gateway" "mi_igw" {
  vpc_id = aws_vpc.mi_vpc.id
  tags   = { Name = "${var.nombre_proyecto}-igw" }
}


# CONFIGURACIÓN DEL NAT

resource "aws_eip" "nat_eip" {
  depends_on = [aws_internet_gateway.mi_igw]
  tags       = { Name = "${var.nombre_proyecto}-nat-eip" }
}

resource "aws_nat_gateway" "mi_nat" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.subred_publica.id
  tags          = { Name = "${var.nombre_proyecto}-nat-gateway" }
  depends_on    = [aws_internet_gateway.mi_igw]
}

# TABLA PÚBLICA 
resource "aws_route_table" "tabla_publica" {
  vpc_id = aws_vpc.mi_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.mi_igw.id
  }
  tags = { Name = "${var.nombre_proyecto}-route-table-publica" }
}

resource "aws_route_table_association" "asociacion_publica" {
  subnet_id      = aws_subnet.subred_publica.id
  route_table_id = aws_route_table.tabla_publica.id
}

# TABLA PRIVADA 
resource "aws_route_table" "tabla_privada_nat" {
  vpc_id = aws_vpc.mi_vpc.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.mi_nat.id
  }
  tags = { Name = "${var.nombre_proyecto}-route-table-privada-nat" }
}

resource "aws_route_table_association" "asociacion_privada_nat" {
  subnet_id      = aws_subnet.subred_privada.id
  route_table_id = aws_route_table.tabla_privada_nat.id
}



# 2. GRUPOS DE SEGURIDAD (Security Groups)

resource "aws_security_group" "sg_web" {
  name   = "${var.nombre_proyecto}-sg-web"
  vpc_id = aws_vpc.mi_vpc.id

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

resource "aws_security_group" "sg_bdd" {
  name   = "${var.nombre_proyecto}-sg-bdd"
  vpc_id = aws_vpc.mi_vpc.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.0.1.0/24"]
  }

  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["10.0.1.0/24"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}



# 3. INSTANCIAS EC2 (MÁQUINAS)

# Servidor Web (Público)
resource "aws_instance" "servidor_web" {
  ami                    = "ami-0b75f821522bcff85"
  instance_type          = "t2.micro"
  key_name               = "claveterra"
  subnet_id              = aws_subnet.subred_publica.id
  vpc_security_group_ids = [aws_security_group.sg_web.id]
  tags                   = { Name = "${var.nombre_proyecto}-web-servidor" }
}

# Servidor de Base de Datos (Privado)
resource "aws_instance" "servidor_bdd" {
  ami                    = "ami-0b75f821522bcff85"
  instance_type          = "t2.micro"
  key_name               = "claveterra"
  subnet_id              = aws_subnet.subred_privada.id
  vpc_security_group_ids = [aws_security_group.sg_bdd.id]
  tags                   = { Name = "${var.nombre_proyecto}-bdd-servidor" }
}
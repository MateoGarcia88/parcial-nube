# VPC por defecto de la cuenta (no se crea, solo se lee)
data "aws_vpc" "default" {
  default = true
}

# Subnets públicas de la VPC por defecto.
# Se excluye us-east-1e porque Fargate no está disponible ahí.
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }

  filter {
    name   = "availability-zone"
    values = ["${var.region}a", "${var.region}b", "${var.region}c"]
  }
}

# SG del ALB: recibe HTTP desde internet
resource "aws_security_group" "alb" {
  name        = "${var.project_name}-alb-sg"
  description = "HTTP desde internet hacia el ALB"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "HTTP"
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

# SG de las tareas: solo acepta tráfico que viene del ALB
resource "aws_security_group" "tasks" {
  name        = "${var.project_name}-tasks-sg"
  description = "Puerto 80 solo desde el ALB"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description     = "HTTP desde el ALB"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  # Salida libre: necesaria para descargar la imagen y enviar logs
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

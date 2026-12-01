variable "project_name" {
  description = "Prefijo para nombrar todos los recursos"
  type        = string
  default     = "nube-parcial"
}

variable "region" {
  description = "Región de AWS"
  type        = string
  default     = "us-east-1"
}

variable "container_name" {
  description = "Nombre del contenedor en la task definition (debe coincidir con imagedefinitions.json)"
  type        = string
  default     = "app"
}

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

variable "github_repo" {
  description = "Repositorio de GitHub (usuario/repo) que dispara el pipeline"
  type        = string
  default     = "MateoGarcia88/parcial-nube"
}

variable "github_branch" {
  description = "Rama que dispara el pipeline"
  type        = string
  default     = "main"
}

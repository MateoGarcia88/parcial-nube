# Repositorio donde CodeBuild sube la imagen de la app
resource "aws_ecr_repository" "app" {
  name                 = var.project_name
  image_tag_mutability = "MUTABLE"

  # Permite borrar el repo con terraform destroy aunque tenga imágenes
  force_delete = true
}

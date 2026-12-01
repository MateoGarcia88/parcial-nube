output "alb_dns_name" {
  description = "DNS del ALB (destino del CNAME en spaceship)"
  value       = aws_lb.main.dns_name
}

output "ecr_repository_url" {
  description = "URL del repositorio ECR"
  value       = aws_ecr_repository.app.repository_url
}

output "cluster_name" {
  value = aws_ecs_cluster.main.name
}

output "service_name" {
  value = aws_ecs_service.app.name
}

output "codeconnection_arn" {
  description = "Conexión GitHub: autorizarla en la consola tras el apply"
  value       = aws_codestarconnections_connection.github.arn
}

output "pipeline_name" {
  value = aws_codepipeline.main.name
}

# Parcial Computación en la Nube — ECS + ALB + Auto Scaling + CodePipeline

## Contexto

- Proyecto académico en grupo. En la sustentación se crea TODO con `terraform apply` desde cero, en vivo.
- Todos los integrantes deben poder explicar cada recurso. Prioriza código simple y legible.
- Cuenta AWS propia. Región: us-east-1 (cambiar si usamos otra).
- Repo GitHub: MateoGarcia88, rama `main`.
- Estructura: `app/` (index.html, Dockerfile, entrypoint.sh) · `buildspec.yml` en la raíz · `infra/` (Terraform).

## Requisitos

- ECS Fargate (256 CPU / 512 MB), servicio con 2 tareas. Logs en CloudWatch.
- Auto scaling: mín 2 / deseado 2 / máx 4, target tracking por CPU.
- ALB público, target group tipo IP, health check en `/`. Las tareas solo aceptan tráfico desde el SG del ALB.
- La página muestra: nombres, curso/grupo, ID de la tarea ECS y zona de disponibilidad.
  Se leen de `$ECS_CONTAINER_METADATA_URI_V4/task` al arrancar el contenedor (TaskARN → ID, AvailabilityZone).
  Fuera de ECS mostrar "local" en vez de fallar.
- Imagen en ECR.
- Pipeline: Source (GitHub vía CodeConnections, se dispara con push a main)
  → Build (CodeBuild, tag único = hash corto del commit, genera imagedefinitions.json)
  → Manual Approval → Deploy (acción ECS estándar, rolling: min healthy 100%, max 200%).
- Dominio externo: CNAME de un subdominio al DNS del ALB. Proveedor DNS: spaceship.

## Reglas de trabajo

- Una fase a la vez, cambios pequeños. No toques archivos fuera de lo que pido.
- Al terminar: lista de archivos cambiados + 1 línea por recurso explicando para qué sirve. Sin resúmenes largos.
- Simple antes que "best practice": VPC por defecto con data sources, subnets públicas, IP pública en tareas, sin NAT, sin módulos externos, sin HTTPS salvo que lo pida.
- `terraform fmt`, `validate` y `plan` sí. `apply` y `destroy` NUNCA sin que yo lo confirme.
- Nunca subir tfstate, .terraform/ ni credenciales.

## Trampas conocidas

- ECR arranca vacío y el servicio necesita una imagen para arrancar. Decisión: Opción A, la task definition arranca con public.ecr.aws/docker/library/httpd:latest y el pipeline la reemplaza. (ver fase 2).
- El pipeline cambia la task definition → en el servicio: `lifecycle { ignore_changes = [task_definition, desired_count] }`.
- La conexión de GitHub queda PENDING tras el apply → se autoriza a mano en la consola.
- CodeBuild necesita `privileged_mode = true` para Docker.
- En CodeBuild usar imágenes base de `public.ecr.aws/docker/library/...`, no Docker Hub (límite de descargas).
- El nombre del contenedor en imagedefinitions.json debe ser igual al de la task definition.
- El DNS del ALB cambia en cada apply desde cero → actualizar el CNAME. Exponerlo como output.

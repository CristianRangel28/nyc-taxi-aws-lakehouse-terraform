variable "aws_region" {
  description = "us-east-1"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Nombre base del proyecto para nombrar recursos"
  type        = string
  default     = "nyc_taxi_aws_lakehouse"
}

variable "environment" {
    description = "Entorno de despliegue (dev, staging, prod)"
    type        = string
    default     = "dev"

    validation{
        condition = contains(["dev", "staging", "prod"], var.environment)
        error_message = "El entorno debe ser uno de: dev, staging, o prod. "
    }
}
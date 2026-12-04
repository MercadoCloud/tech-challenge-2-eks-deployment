output "cluster_name" {
  description = "EKS cluster name"
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "EKS Kubernetes API endpoint"
  value       = module.eks.cluster_endpoint
}

output "region" {
  description = "AWS deployment region"
  value       = var.aws_region
}

output "ecr_image" {
  description = "Application image in ECR"
  value       = var.app_image
}

output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

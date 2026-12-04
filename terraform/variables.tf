variable "aws_region" {
  description = "AWS region for the project"
  type        = string
  default     = "us-east-2"
}

variable "project_name" {
  description = "Name of the Tech Challenge project"
  type        = string
  default     = "tech-challenge-2"
}

variable "cluster_name" {
  description = "Name of the Amazon EKS cluster"
  type        = string
  default     = "tech-challenge-2-eks"
}

variable "node_instance_type" {
  description = "EC2 instance type for EKS worker nodes"
  type        = string
  default     = "t3.small"
}

variable "node_min_size" {
  description = "Minimum number of worker nodes"
  type        = number
  default     = 1
}

variable "node_desired_size" {
  description = "Initial desired number of worker nodes"
  type        = number
  default     = 1
}

variable "node_max_size" {
  description = "Maximum number of worker nodes"
  type        = number
  default     = 4
}

variable "app_image" {
  description = "Application image stored in Amazon ECR"
  type        = string
  default     = "457106204213.dkr.ecr.us-east-2.amazonaws.com/tech-challenge-2-app:v1"
}

variable "app_port" {
  description = "Port used by the Flask application"
  type        = number
  default     = 5000
}

variable "max_app_replicas" {
  description = "Maximum application replicas across the cluster"
  type        = number
  default     = 12
}

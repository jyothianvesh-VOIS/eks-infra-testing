variable "aws_region" {
  description = "AWS region where the EKS cluster will be created."
  type        = string
  default     = "us-east-1"
}

variable "cluster_name" {
  description = "Name of the EKS cluster."
  type        = string
  default     = "demo-eks"
}

variable "kubernetes_version" {
  description = "Kubernetes version for the EKS cluster and managed node group."
  type        = string
  default     = "1.37"
}

variable "node_instance_type" {
  description = "EC2 instance type used by the managed node group."
  type        = string
  default     = "t3.large"
}

variable "node_count" {
  description = "Fixed number of worker nodes in the managed node group."
  type        = number
  default     = 3

  validation {
    condition     = var.node_count >= 1
    error_message = "node_count must be at least 1."
  }
}

variable "cluster_endpoint_public_access_cidrs" {
  description = "Optional CIDR blocks allowed to reach the public Kubernetes API endpoint. When null, the Terraform runner's public IP is detected automatically."
  type        = list(string)
  default     = null

  validation {
    condition = var.cluster_endpoint_public_access_cidrs == null || (
      length(var.cluster_endpoint_public_access_cidrs) > 0 &&
      alltrue([
        for cidr in var.cluster_endpoint_public_access_cidrs :
        can(cidrhost(cidr, 0))
      ])
    )
    error_message = "Provide at least one valid CIDR, ideally your public IP as a /32."
  }
}



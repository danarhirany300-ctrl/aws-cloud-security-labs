variable "vpc_name" {
  type        = string
  description = "Name tag for the VPC and its resources"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC"
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for public subnets (one per AZ)"
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for private subnets (one per AZ)"
  default     = ["10.0.10.0/24", "10.0.11.0/24"]
}

variable "availability_zones" {
  type        = list(string)
  description = "AZs to use (must match the number of subnet CIDRs)"
  default     = ["us-east-2a", "us-east-2b"]
}

variable "enable_nat_gateway" {
  type        = bool
  description = "Create a NAT gateway so private subnets can reach the internet (costs ~$32/month on real AWS)"
  default     = false
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to all resources"
  default     = {}
}

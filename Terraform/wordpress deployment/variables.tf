variable "instance_type" {
  description = "instance type"
  type        = string
  default     = "t3.micro"
}

variable "aws_region" {
  description = "aws region"
  type        = string
  default     = "eu-west-2"
}

variable "instance_name" {
  description = "instance name"
  type        = string
  default     = "wp-server"
}
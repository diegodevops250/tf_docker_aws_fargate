# environments/dev/variables.tf
variable "project" {
  type    = string
  default = "TransPerfect"
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "cidr" {
  type    = string
  default = "10.2.0.0/16"
}

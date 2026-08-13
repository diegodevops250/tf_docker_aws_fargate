# modules/vpc/variables.tf
variable "project" {
  type = string
}

variable "env" {
  type = string
}

variable "cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "public_subnet_count" {
  type    = number
  default = 2
}

variable "private_subnet_count" {
  type    = number
  default = 2
}

variable "enable_nat" {
  type    = bool
  default = true
}

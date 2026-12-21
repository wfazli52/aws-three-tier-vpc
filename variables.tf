variable "region" {
  type    = string
  default = "us-east-1"
}

variable "name" {
  type    = string
  default = "portfolio"
}

variable "cidr" {
  type    = string
  default = "10.20.0.0/16"
}

variable "azs" {
  description = "Two or more zones, so losing one data center does not take the app down."
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]

  validation {
    condition     = length(distinct(var.azs)) >= 2
    error_message = "Use at least two different availability zones."
  }
}

variable "high_availability" {
  description = "true = one NAT gateway per zone (survives a zone failure, costs more). false = one shared."
  type        = bool
  default     = false
}

terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "environment" {
  type = string
}

resource "local_file" "assignment_output" {
  filename = "${path.module}/created-${var.environment}.txt"
  content  = "Terraform local run completed for ${var.environment}\n"
}
# version
terraform {
  required_version = ">=1.10"
  required_providers {
    aws = {
        source = "hashicorp/aws"
        version = "~>6.0"
    }
  }
}


# 공급자
provider "aws" {
    region = var.region
}
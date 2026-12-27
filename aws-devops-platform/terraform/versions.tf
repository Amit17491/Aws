terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  # Remote state (create the bucket and table once, then uncomment):
  # backend "s3" {
  #   bucket         = "<your-tfstate-bucket>"
  #   key            = "aws-devops-platform/terraform.tfstate"
  #   region         = "ap-south-1"
  #   dynamodb_table = "<your-lock-table>"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.region
}

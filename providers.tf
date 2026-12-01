terraform {
  backend "s3" {
    bucket       = "tfstate-760460643507-lab"
    key          = "waf-lab/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
  default_tags {
    tags = { Project = "tf-waf-lab" }
  }
}

data "aws_caller_identity" "me" {}

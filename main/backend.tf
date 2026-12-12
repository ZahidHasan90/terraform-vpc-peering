terraform {
  backend "s3" {
    bucket         = "vpc-peering-tfstate-250237943338-ap-southeast-1"
    key            = "iac/vpc-peering/terraform.tfstate"
    region         = "ap-southeast-1"
    dynamodb_table = "vpc-peering-tf-lock"
    encrypt        = true
  }
}

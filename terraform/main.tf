terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.16.0"
    }
  }
  backend "s3" {
    bucket = "rithika-bucket11"
    key    = "terraform-buc.tfstate"
    region = "us-east-1"
  }
}

provider "aws" {
  # Configuration options
  
  region     = "us-east-1"
}

provider "azurerm" {

}

resource "local_file" "example" {
  content         = local.content
  filename        = "${path.module}/hello.txt"
  file_permission = "0644"
}

resource"aws_s3_bucket" "demo2"{
  bucket = "rithika-devops-bucket-2"
  tags={
    Name        = "Terraform Demo Bucket"
    Environment = "Dev"
  }
  lifecycle{
    prevent_destroy=true
  }
}
resource "aws_s3_bucket" "existing" {
  bucket = "rithika-devops-bucket-2"

}
locals{
content    = "devopsclass"
region     = "us-east-1"
}
resource "aws_instance" "rithika-ins"{
  instance_type="t3.micro"
}



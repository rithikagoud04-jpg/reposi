provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "my_bucket" {
  bucket = "rithika-bucket-20261221"

  tags = {
    Name = "Rithika Bucket"
    Environment = "Dev"
  }
}

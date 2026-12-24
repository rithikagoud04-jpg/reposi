provider "aws" {
  region = "us-east-1"
}
data "aws_ssm_parameter" "my-ec2-ami" {
  name = "/aws/service/ami-windows-latest/Windows_Server-2022-English-Full-Base"
}
resource "aws_instance" "my-ec2" {
  ami = data.aws_ssm_parameter.my-ec2-ami.value
  instance_type = "t3.micro"
  tags={
    Name = "my-windows-ec2"
  }
}

 
# 1. Key Pair (Harsh)
resource "tls_private_key" "pk" {
  algorithm = "RSA"
  rsa_bits  = 4096
}
 
resource "aws_key_pair" "kp" {
  key_name   = "Rithika"
  public_key = tls_private_key.pk.public_key_openssh
}
 
resource "local_file" "pem" {
  filename = "${path.module}/Rithika.pem"
  content  = tls_private_key.pk.private_key_pem
}
 
# 2. RDP Security Group
resource "aws_security_group" "rdp" {
  name = "Rithika-RDP"
  ingress {
    from_port   = 3389
    to_port     = 3389
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
 
# 3. IAM Role & Instance Profile
resource "aws_iam_role" "role" {
  name = "Rithika-EC2-Role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = join(".", ["ec2", "amazonaws", "com"]) }
    }]
  })
}
 
resource "aws_iam_instance_profile" "profile" {
  name = "Rithika-EC2-Profile"
  role = aws_iam_role.role.name
}
 
# 4. Windows EC2 Instance
resource "aws_instance" "windows" {
  ami                    = "ami-0800008c5fef0f4e7"
  instance_type          = "t3.micro"
  key_name               = aws_key_pair.kp.key_name
  vpc_security_group_ids = [aws_security_group.rdp.id]
  iam_instance_profile   = aws_iam_instance_profile.profile.name
 
  tags = {
    Name = "Rithika-Windows"
  }
}
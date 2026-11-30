provider "aws" {
  region = "us-east-2"
}

resource "aws_instance" "test_a0" {
  ami ="ami-05eef85572d3ab80d"
  instance_type ="t2.medium"
}

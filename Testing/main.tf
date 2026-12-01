provider "aws" {
  region = "us-east-2"
}

resource "aws_instance" "example" {
  ami           = "ami-0fb653ca2d3203ac1"
  instance_type = "t3.micro"
  vpc_security_group_ids = [aws_security_group.instance.id]

  user_data=<<-EOF
    #!/bin/bash
    echo "Hello, World" > index.html
    nohup busybox httpd -f -p ${var.http_port} &
    EOF

  user_data_replace_on_change=true

  tags={
    Name="terraform-example"
  }
}

resource "aws_security_group" "instance"{
  name="terraform-example-instance"

  ingress{
    from_port=var.http_port
    to_port=var.http_port
    protocol="tcp"
    cidr_blocks=["0.0.0.0/0"]
  }
}

variable "http_port" {
  type = number
  description = "http port"
  default = 8080
}

output "public_ip" {
  description = "the public ip of the AWS instance"
  value = aws_instance.example.public_ip
}

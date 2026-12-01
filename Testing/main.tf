provider "aws" {
  region = "us-east-2"
}

variable "http_port" {
  type = number
  description = "http port"
  default = 8080
}

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default"{
  filter{
    name= "vpc-id"
    values=[data.aws_vpc.default.id]
  }
}

resource "aws_launch_template" "example" {
  image_id      = "ami-0fb653ca2d3203ac1"
  instance_type = "t3.micro"

  user_data = base64encode(<<-EOF
    #!/bin/bash
    echo "Hello, World" > index.html
    nohup busybox httpd -f -p ${var.http_port} &
  EOF
  )

  network_interfaces {
    associate_public_ip_address = true
    security_groups=[aws_security_group.instance.id]
  }

  lifecycle{
    create_before_destroy=true
  }
}

resource "aws_autoscaling_group" "example" {
  min_size= 2
  max_size= 10
  vpc_zone_identifier= data.aws_subnets.default.ids

  launch_template {
    id      = aws_launch_template.example.id
    version = "$Latest"
  }

  tag {
    key="Name"
    value="terraform_asg_example"
    propagate_at_launch=true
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

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default"{
  filter{
    name= "vpc-id"
    values=[data.aws_vpc.default.id]
  }
}
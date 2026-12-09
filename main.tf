terraform {
    
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  required_version = ">= 1.5.0"
}

provider "aws" {
  region = var.region
}


resource "aws_key_pair" "my_key" {
  key_name   = var.key_name
  public_key = file("C:\\Users\\sidha\\.ssh\\id_rsa.pub")
  # Make sure you have an SSH key! If not, run:
  # ssh-keygen -t rsa -b 4096
}


resource "aws_instance" "ecommerce_server" {
  ami           = var.ami_id
  instance_type = var.instance_type
  key_name      = aws_key_pair.my_key.key_name
 
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.web_sg.id]
  associate_public_ip_address = true

  user_data = <<-EOF
        #!/bin/bash
        sudo apt-get update -y
        sudo apt-get install -y git
        sudo apt-get install -y docker.io
        sudo apt-get install -y docker-compose-v2
        sudo systemctl start docker
        sudo systemctl enable docker
        cd /home/ubuntu
        git clone https://github.com/zid5/ecommerce-docker-nginx.git
        cd ecommerce-docker-nginx
        sudo touch .env
        sudo echo "MONGODB_URI=mongodb+srv://sidharthstackup_db_user:6sBAhkOWKnC8W1Qe@cluster47.bt5x3is.mongodb.net/ecommerce" >> .env
        sudo echo "SESSION_SECRET= asdfghjkydrfyugyugyugasdfghjuklertyuio" >> .env
        sudo docker compose up -d --build
    EOF
  tags = {
    Name        = "My-Terraform-Server"
    Environment = "Learning"
  }
}
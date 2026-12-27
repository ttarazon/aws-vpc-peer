#This script will use existing VPCs and create an Amazon Linux AMI t3.micro (x2), assign a security group, and create a key pair for ssh access
provider "aws" {
    region = "us-east-1"
}

#variables for security_group ingress | egress
variable "ingress" {
    type = list(number)
    default = [22,80,443]
}

variable "egress" {
    type = list(number)
    default = [22,80,443]
}
#security_group for vpc1
resource "aws_security_group" "vpc1_2280443_tf_sg" {
    name = "Allow HTTPS, HTTP, SSH for VPC1"
    vpc_id = "vpc-0da28cb3a9ead62cf"
    
    dynamic "ingress" {
        iterator = port
        for_each = var.ingress
        content {
            from_port = port.value
            to_port = port.value
            protocol = "TCP"
            cidr_blocks = ["0.0.0.0/0"]
        }
    }

    dynamic "egress" {
        iterator = port
        for_each = var.egress
        content {
            from_port = port.value
            to_port = port.value
            protocol = "TCP"
            cidr_blocks = ["0.0.0.0/0"]
        }
    }

}
#security_group for vpc2
resource "aws_security_group" "vpc2_2280443_tf_sg" {
    name = "Allow HTTPS, HTTP, SSH for VPC2"
    vpc_id = "vpc-0d68ce1409a7bffb3"
    
    dynamic "ingress" {
        iterator = port
        for_each = var.ingress
        content {
            from_port = port.value
            to_port = port.value
            protocol = "TCP"
            cidr_blocks = ["0.0.0.0/0"]
        }
    }

    dynamic "egress" {
        iterator = port
        for_each = var.egress
        content {
            from_port = port.value
            to_port = port.value
            protocol = "TCP"
            cidr_blocks = ["0.0.0.0/0"]
        }
    }

}
#section to create key pair for public key exchange enabling ssh
#there is an accompanying bash command to generate the private and public key
resource "aws_key_pair" "deployer" {
    key_name = "deployer-key"
    public_key = file("/.ssh/vpc-peer-key.pub")
}

#instance creation, the vpc_id, subnet_id and private_ip were created prior (if you want to do all here use a variables).
resource "aws_instance" "vpc1-peer-ec2" {
    ami = "ami-000d209a4fc9822c4"
    instance_type = "t3.micro"
    vpc_security_group_ids = [aws_security_group.vpc1_2280443_tf_sg.id]
    key_name = aws_key_pair.deployer.key_name
    subnet_id = "subnet-0298cdfbf0054ff73"
    associate_public_ip_address = true
    private_ip = "192.168.35.250"
    tags = {
        Name = "VPC1 Peer built with Terraform"
        vpc_id = "vpc-0da28cb3a9ead62cf"
    }
}
resource "aws_instance" "vpc2-peer-ec2" {
    ami = "ami-000d209a4fc9822c4"
    instance_type = "t3.micro"
    vpc_security_group_ids = [aws_security_group.vpc2_2280443_tf_sg.id]
    key_name = aws_key_pair.deployer.key_name
    subnet_id = "subnet-0ef522ed11874c2c2"
    associate_public_ip_address = true
    private_ip = "10.200.67.250"
    tags = {
        Name = "VPC2 Peer built with Terraform"
        vpc_id = "vpc-0d68ce1409a7bffb3"
    }
}


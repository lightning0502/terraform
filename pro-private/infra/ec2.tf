# 반복문 정의
locals {
    array_server = {
        web = {
            subnet = aws_subnet.public_subnet.id
            security_group = aws_security_group.suncurity["web"].id
        }

        was = {
            subnet = aws_subnet.private_subnet.id
            security_group = aws_security_group.suncurity["was"].id
        }

        db = {
            subnet = aws_subnet.private_subnet.id
            security_group = aws_security_group.suncurity["db"].id
        }
    }
}

# AMI 조회
data "aws_ami" "default_AMI" {
    most_recent = true # 최신 설정
    owners = [ "amazon" ] # 소유자 조회
    filter { # 이름으로 조회
        name = "name"
        values = [ "al2023-ami-*" ]
    }
    filter { # 구조로 추가 조회
        name = "architecture"
        values = [ "x86_64" ]
    }
}

# EC2 Instance 반복 생성
resource "aws_instance" "server" {
    tags = { Name = "${var.pem_key_name}-EC2-instance-server" }
    for_each = local.array_server
    ami = data.aws_ami.default_AMI.id
    instance_type = local.ec2.t2.micro
    subnet_id = each.value.subnet
    key_name = var.pem_key_name
    vpc_security_group_ids = [ each.value.security_group ]

    # AMI별로 이미 세팅된 것들도 존재함 (ubuntu, centos 등)
    user_data = <<-EOF
        #!/bin/bash
        dnf install -y ec2-instance-connect
    EOF
}

# Elastic IP는 생략 가능
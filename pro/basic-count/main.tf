# EC2 구성에 대한 모든 설정
# 명령어 : 뜻
# data "정보" "변수 이름" : 조회
# resource ~ : 리소스 생성

# VPC 구성 (기존 정보 사용 ver, 리전당 단 한 개 존재)
data "aws_vpc" "default_vpc" {
    default = true # 현존하는 목록 중에 default VPC 정보를 조회하라!
}

# subnet 설정
data "aws_subnets" "default_subnet" {
    # 암묵적으로 VPC를 먼저 구성해야 참조 가능하다!
    filter {
        name = "vpc-id"
        values = [data.aws_vpc.default_vpc.id] # n개의 서브넷 정보를 리스트에 할당
    }
}

# 보안 그룹
# resource "aws_security_group" "police" { # var name
#     # display name
#     name = "ai-cp2-12-police"

#     description = "AI-CP2-12 POLICE"

#     # 보안 그룹이 속한 VPC 지정
#     vpc_id = data.aws_vpc.default_vpc.id

#     # inbound (외부 트래픽 진입 중 PASS할 포트만 등록하기)
#     ingress {
#         protocol = "tcp"
#         description = "SSH"
#         from_port = var.port_ssh // 시작 번호
#         to_port = var.port_ssh // 끝 번호

#         # CIDI block (Classless Inter-Domain Routing, IP 주소 및 네트워크 범위를 표현)
#         # cidr_blocks = [ "222.108.125.33/32" ]
#         cidr_blocks = [ "0.0.0.0/0" ]
#     }

#     ingress {
#         protocol = "tcp"
#         description = "HTTP"
#         from_port = var.port_http
#         to_port = var.port_http
#         cidr_blocks = [ "0.0.0.0/0" ]
#     }

#     # Dynamic 예제
#     ingress {
#         protocol = "tcp"
#         description = "HTTPS"
#         from_port = var.port_https
#         to_port = var.port_https
#         cidr_blocks = [ "0.0.0.0/0" ]
#     }

#     # outbound (내부 트래픽이 외부로 나가는 규칙 구성)
#     egress {
#         protocol = "-1" # 모든 프로토콜 개방
#         from_port = 0 # 모든 포트 개방
#         to_port = 0
#         cidr_blocks = [ "0.0.0.0/0" ]
#     }
# }

# 상수 선언
locals {
    array_port = [var.port_ssh, var.port_http, var.port_https]
}
resource "aws_security_group" "police" { # var name
    # display name
    name = "ai-cp2-12-police"

    description = "AI-CP2-12 POLICE"

    # 보안 그룹이 속한 VPC 지정
    vpc_id = data.aws_vpc.default_vpc.id

    # Dynamic inbound (외부 트래픽 진입 중 PASS할 포트만 등록하기)
    dynamic "ingress" { # ingress 타입으로 선언해서 그런가.. 이름이 고정임! 변경하면 error
        for_each = local.array_port

        content {
            protocol = "tcp" # 고정
            
            # dynamic
            from_port = ingress.value
            to_port = ingress.value

            cidr_blocks = [ "0.0.0.0/0" ]
        }
    }

    # outbound (내부 트래픽이 외부로 나가는 규칙 구성)
    egress {
        protocol = "-1" # 모든 프로토콜 개방
        from_port = 0 # 모든 포트 개방
        to_port = 0
        cidr_blocks = [ "0.0.0.0/0" ]
    }
}


# EC2 AMI(amazon machine image) 조회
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

# 해당 AMI로 EC2 생성
resource "aws_instance" "aws_instance" {
    # depends_on : aws_instance가 생성되려면 aws_security_group.police가 생성돼야 한다는 명시적 선언
    depends_on = [ aws_security_group.police ]

    tags = {
        Name = "Instance-ai-cp2-12"
    }

    ami = data.aws_ami.default_AMI.id
    instance_type = var.instance_type # CPU 성능
    key_name = var.key_name

    # EC2는 IP 대역에 들어오니 서브넷 지정이 필요
    subnet_id = data.aws_subnets.default_subnet.ids[0]
    
    vpc_security_group_ids = [ aws_security_group.police.id ]

    # 스토리지 생략
    # 고급설정 생략
    # 비탄력적 IP -> 임시 할당 됨

    # 스펙이 같은 경우를 count=n개 구성할 때 쓰는 것
    count = 3
}


# Elastic IP 적용!
# resource "aws_eip" "eip" {
#     instance = aws_instance.aws_instance.id
#     domain = "vpc"
# }


# workspace state값 사용
locals {
    instance_type = {
        default = "t2.nano"
        DEV = "t2.nano"
        STG = "t3.micro"
        PRD = "t3.medium"
    }
}
resource "aws_instance" "web_instance" {
    ami = data.aws_ami.default_AMI.id
    instance_type = local.instance_type[ terraform.workspace ]
    tags = {
      Name = "web-${ terraform.workspace }"
    }
}
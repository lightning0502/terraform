# EC2 구성에 대한 모든 설정
# 명령어 : 뜻
# data "정보" "변수 이름" : 조회
# resource ~ : 리소스 생성

# 보안 그룹
resource "aws_security_group" "police" { # var name
    name = "${local.readonly_name}-police"
    description = "${local.readonly_name}-POLICE"

    # 보안 그룹이 속한 VPC 지정 (custom)
    vpc_id = aws_vpc.sun_vpc.id

    # inbound (외부 트래픽 진입 중 PASS할 포트만 등록하기)
    ingress {
        protocol = "tcp"
        description = "SSH"
        from_port = local.port_ssh_22 // 시작 번호
        to_port = local.port_ssh_22 // 끝 번호

        # CIDI block (Classless Inter-Domain Routing, IP 주소 및 네트워크 범위를 표현)
        cidr_blocks = [ "222.108.125.33/32" ]
    }

    ingress {
        protocol = "tcp"
        description = "HTTP"
        from_port = local.port_http_80
        to_port = local.port_http_80
        cidr_blocks = [ "0.0.0.0/0" ]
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
resource "aws_instance" "instance" {
    tags = { Name = "${local.readonly_name}-instance" }

    ami = data.aws_ami.default_AMI.id
    instance_type = local.ec2.t3.nano # CPU 성능 결정
    key_name = var.pem_key_name

    # EC2는 IP 대역에 들어오니 서브넷 지정이 필요
    subnet_id = aws_subnet.subnet_public.id
    
    vpc_security_group_ids = [ aws_security_group.police.id ]

    # EC2 생성 후 초기 수행 스크립트, Amazon linux + redhat 계열이므로 dnf(패키지 관리자) + bash shell 사용
    # <<-EOF ... EOF는 여러줄의 문자열을 파일로 전달
    # ec2-instance-connect : 브라우저에서 EC2 접속 시 필요한 패키지임
    user_data = <<-EOF
        #!/bin/bash
        dnf install -y ec2-instance-connect
    EOF

    # 스토리지 생략
    # 고급설정 생략
    # 비탄력적 IP -> 임시 할당 됨
}


# Elastic IP 적용!
resource "aws_eip" "eip" {
    instance = aws_instance.instance.id
    domain = "vpc"
}

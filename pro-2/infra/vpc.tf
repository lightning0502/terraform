# VPC 생성
resource "aws_vpc" "sun_vpc" {
    tags = { Name = "${local.readonly_name}-vpc" }

    # IPv4 CIDR block
    cidr_block = "10.0.0.0/16"

    # 추가 구성 설정
    enable_dns_hostnames = true
    enable_dns_support = true
    # enable_network_address_usage_metrics = true
}

# subnet 생성
resource "aws_subnet" "subnet_public" {
    tags = { Name = "${local.readonly_name}-subnet_public" }

    # 암묵적 의존성 on -> 서브넷은 반드시 VPC 소속이여야함
    vpc_id = aws_vpc.sun_vpc.id

    # IPv4 CIDR block
    cidr_block = "10.0.1.0/24"

    # AZ(가용 영역) 지정, 각 region에 존재하는 subnet(a, b, c, d)을 꼭 지정해줘야함!
    availability_zone = "${local.default_seoul_region}b"

    # public IP 할당 (map type으로 관리 true)
    map_public_ip_on_launch = true
}


# # Internet Gateway 생성
resource "aws_internet_gateway" "igw_public" {
    tags = { Name = "${local.readonly_name}-igw_public" }
    vpc_id = aws_vpc.sun_vpc.id # 소속
}


# # Route table 생성
resource "aws_route_table" "route_table_public" {
    tags = { Name = "${local.readonly_name}-route_table_public" }
    vpc_id = aws_vpc.sun_vpc.id # 소속

    # route table <--> internet gateway 연결부
    route {
        cidr_block = "${local.all_cidr_ipv4}"
        gateway_id = aws_internet_gateway.igw_public.id
    }
}


# # 연결부 생성
resource "aws_route_table_association" "route_association_public" {
    subnet_id = aws_subnet.subnet_public.id
    route_table_id = aws_route_table.route_table_public.id
}
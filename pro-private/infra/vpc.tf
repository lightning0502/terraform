# VPC 생성
resource "aws_vpc" "sun_vpc" {
    tags = { Name = "${local.readonly_name}-sun-vpc" }

    # IPv4 CIDR block
    cidr_block = "10.0.0.0/16"

    # 추가 구성 설정
    enable_dns_hostnames = true
    enable_dns_support = true
    # enable_network_address_usage_metrics = true
}

# public subnet
resource "aws_subnet" "public_subnet" {
    tags = { Name = "${local.readonly_name}-sun-subnet" }

    # 암묵적 의존성 on -> 서브넷은 반드시 VPC 소속이여야함
    vpc_id = aws_vpc.sun_vpc.id

    # IPv4 CIDR block
    cidr_block = "10.0.1.0/24"

    # AZ(가용 영역) 지정, 각 region에 존재하는 subnet(a, b, c, d)을 꼭 지정해줘야함!
    availability_zone = "${local.default_seoul_region}a"

    # public IP 할당 (map type으로 관리 true)
    map_public_ip_on_launch = true
}

# internet gateway
resource "aws_internet_gateway" "igw_public" {
    tags = { Name = "${local.readonly_name}-igw_public" }
    vpc_id = aws_vpc.sun_vpc.id # 소속
}

# public route table
resource "aws_route_table" "public_route_table" {
    tags = { Name = "${local.readonly_name}-sun_route_table" }
    vpc_id = aws_vpc.sun_vpc.id # 소속

    # route table <--> internet gateway 연결부
    route {
        cidr_block = "${local.all_cidr_ipv4}"
        gateway_id = aws_internet_gateway.igw_public.id
    }
}

# connect igw + public route table
resource "aws_route_table_association" "public_association" {
    subnet_id = aws_subnet.public_subnet.id
    route_table_id = aws_route_table.public_route_table.id
}

###############################################################################################################
# private subnet
resource "aws_subnet" "private_subnet" {
    tags = { Name = "${local.readonly_name}-sun-private-subnet" }

    # 암묵적 의존성 on -> 서브넷은 반드시 VPC 소속이여야함
    vpc_id = aws_vpc.sun_vpc.id

    # IPv4 CIDR block
    cidr_block = "10.0.2.0/24"

    # AZ(가용 영역) 지정, 각 region에 존재하는 subnet(a, b, c, d)을 꼭 지정해줘야함!
    availability_zone = "${local.default_seoul_region}a"
}

# NAT Elastic IP 단독 생성 (allocation_id로 연결하기 때문에)
resource "aws_eip" "private_nat_elastic_ip" {
    tags = { Name = "${local.readonly_name}-NAT-elastic-ip" }
    domain = "vpc"
}

# NAT gateway
resource "aws_nat_gateway" "private_nat_gateway" {
    tags = { Name = "${local.readonly_name}-NAT-gateway" }

    # Elastic IP 할당
    allocation_id = aws_eip.private_nat_elastic_ip.id

    # subnet 연결 (pull 의존성 때문에!)
    subnet_id = aws_subnet.public_subnet.id

    # 명시적 의존 (pull 의존성 때문에!)
    depends_on = [ aws_internet_gateway.igw_public ]
}

# private route table
resource "aws_route_table" "private_route_table" {
    tags = { Name = "${local.readonly_name}-sun_private_route_table" }
    vpc_id = aws_vpc.sun_vpc.id # 소속

    # route table <--> private NAT gateway 연결부
    route {
        cidr_block = "${local.all_cidr_ipv4}"

        # private NAT으로 설정
        gateway_id = aws_nat_gateway.private_nat_gateway.id
    }
}

# connet NAT + private route table
resource "aws_route_table_association" "private_association" {
    subnet_id = aws_subnet.private_subnet.id
    route_table_id = aws_route_table.private_route_table.id
}
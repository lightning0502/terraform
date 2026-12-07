# VPC
resource "aws_vpc" "sun_vpc" {
    tags = { Name = "${local.cluster_name}-VPC" }

    # IPv4 CIDR block
    cidr_block = var.vpc_cidr_block

    # 추가 구성 설정
    enable_dns_hostnames = true
    enable_dns_support = true
    enable_network_address_usage_metrics = true
}


# Internet gateway
# public internet gateway
resource "aws_internet_gateway" "igw_public" {
    tags = { Name = "${local.cluster_name}-igw-public" }
    vpc_id = aws_vpc.sun_vpc.id # 소속
}


# subnet
resource "aws_subnet" "public_subnet" {
    # IPv4 CIDR block n개 준비 -> multi AZ, tag 순서대로 구성
    for_each = local.array_public_subnet

    # AZ(가용 영역) 지정, 각 region에 존재하는 subnet(a, c)을 꼭 지정해줘야함!
    availability_zone = each.value.AZ
    cidr_block = each.value.CIDR

    # public IP 할당 (map type으로 관리 on + default == false)
    map_public_ip_on_launch = true

    # 암묵적 의존성 on -> 서브넷은 반드시 VPC 소속이여야함
    vpc_id = aws_vpc.sun_vpc.id

    tags = {
        Name = "${local.cluster_name}-public-subnet-${upper(each.key)}"

        # kubernetes custom tag
        "kubernetes.io/role/elb" = "1"
    }
}
resource "aws_subnet" "private_subnet_app" {
    # IPv4 CIDR block n개 준비 -> multi AZ, tag 순서대로 구성
    for_each = local.array_private_app_subnet

    # AZ(가용 영역) 지정, 각 region에 존재하는 subnet(a, c)을 꼭 지정해줘야함!
    availability_zone = each.value.AZ
    cidr_block = each.value.CIDR

    # 암묵적 의존성 on -> 서브넷은 반드시 VPC 소속이여야함
    vpc_id = aws_vpc.sun_vpc.id

    tags = {
        Name = "${local.cluster_name}-private-subnet-app-${upper(each.key)}"

        # kubernetes custom tag
        "kubernetes.io/role/internal-elb" = "1"
    }
}
resource "aws_subnet" "private_subnet_rds" {
    # IPv4 CIDR block n개 준비 -> multi AZ, tag 순서대로 구성
    for_each = local.array_private_rds_subnet

    # AZ(가용 영역) 지정, 각 region에 존재하는 subnet(a, c)을 꼭 지정해줘야함!
    availability_zone = each.value.AZ
    cidr_block = each.value.CIDR

    # 암묵적 의존성 on -> 서브넷은 반드시 VPC 소속이여야함
    vpc_id = aws_vpc.sun_vpc.id

    tags = {
        Name = "${local.cluster_name}-private-subnet-rds-${upper(each.key)}"
    }
}



# NAT gateway




# route table / association
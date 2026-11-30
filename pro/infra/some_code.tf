# functions list URL : https://developer.hashicorp.com/terraform/language/functions
output "upper" {
    value = upper( var.age )
}



# 객체? map인가? -> 내부 value의 타입이 모두 같다면 map, 그 외엔 객체인 듯?
locals {
    servers = {
        web = "t3.micro"
        was = "t3.small"
        db = "t3.medium"
    }
}


# for문
output "specification_servers" {
    value = {
        for name, type in local.servers:
            name => "Server name : ${ name } / instance : ${ type }"
    }
}


# for_each문
resource "terraform_data" "for_each_server" {
    for_each = local.servers

    input = {
        key = each.key
        value = each.value
    }
}


# count문
# resource "aws_instance" "aws_instance" {
#     tags = {
#         Name = "Instance-ai-cp2-12"
#     }

#     ami = data.aws_ami.default_AMI.id
#     instance_type = var.instance_type
#     key_name = var.key_name
#     subnet_id = data.aws_subnets.default_subnet.ids[0]
#     vpc_security_group_ids = [ aws_security_group.police.id ]

#     # 스펙이 같은 경우를 count=n개 구성할 때 쓰는 것
#     count = 3

#     # instance name 설정 방법
#     # tags = {
#     #     Name = "some_name_instance_${count.index + 1}"
#     # }
# }
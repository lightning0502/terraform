# terminal -> terraform plan 명령어에 의한 각종 정보 출력

# VPC 정보 출력
output "output_vpc_id" {
    description = "서울 리전의 기본 VPC의 ID"
    value = data.aws_vpc.default_vpc.id
}

# 서브넷 정보 출력
output "output_subnet" {
    description = "서울 리전의 기본 VPC에 속한 서브넷 ID List"
    value = data.aws_subnets.default_subnet.ids # id list
}

output "output_AMI" {
    description = "AMI 조회하기"
    value = data.aws_ami.default_AMI.id
}

# output "output_EIP" {
#     description = "public IP"
#     value = aws_eip.eip.public_ip
# }

# output "output_EC2_instance_id" {
#     description = "EC2 instance ID"
#     value = aws_instance.aws_instance.id
# }
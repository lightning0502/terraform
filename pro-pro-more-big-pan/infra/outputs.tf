# terminal -> terraform plan 명령어에 의한 각종 정보 출력

# 인프라 구성 후 생성되는 동적 + 변수 값 출력
output "common_tags" {
    description = "모든 자원에 삽입되는 공용 태그"
    value = local.common_tags
}


# VPC 정보 출력
# output "output_vpc_id" {
#     description = "서울 리전의 기본 VPC의 ID"
#     value = aws_vpc.sun_vpc.id
# }

# # 서브넷 정보 출력
# output "output_subnet" {
#     description = "서울 리전의 기본 VPC에 속한 서브넷 ID List"
#     value = aws_subnet.subnet_public.id
# }

# output "output_AMI" {
#     description = "AMI 조회하기"
#     value = data.aws_ami.default_AMI.id
# }

# output "output_EIP" {
#     description = "public IP"
#     value = aws_eip.eip.public_ip
# }

# output "output_EC2_instance_id" {
#     description = "EC2 instance ID"
#     value = aws_instance.instance.id
# }
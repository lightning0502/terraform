# terraform 사용 시 사용할 변수 정의

# 인프라가 구성될 기본 리전
variable "region" {
    default = "ap-northeast-2" # 서울
}

# EC2 instance 유형
variable "instance_type" {
    default = "t2.nano"
    # default = "t3.micro"
}

# pem 등 key name
variable "key_name" {
    default = "sun"
}

variable "port_ssh" {
    default = 22 # SSH
}

variable "port_http" {
    default = 80 # HTTP
}

variable "port_https" {
    default = 443 # HTTPS
}
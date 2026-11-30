# terraform 사용 시 사용할 변수 정의
# 예제
variable "type-map" {
    default = {
        A = "값"
        B = 123
    }

    # default = ["aa", 123]
}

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

variable "port_ssh_22" {
    default = 22 # SSH
}

variable "port_http_80" {
    default = 80 # HTTP
}
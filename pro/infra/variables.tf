# terraform 사용 시 사용할 변수 정의
variable "type-map" { # 예 1
    type = map(string)
    default = {
        A = "값"
        B = 123
    }

    # type = list(number)
    # default = ["aa", 123]
}
variable "age" { # 예 2
    default = 0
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

variable "environment_DEV" {
    default = "DEV"
}

variable "environment_PRD" {
    default = "PRD"
}


# user interection -> terraform apply 이후 입력받게 해놓음 -> DEV or PRD 환경 설정할 때 쓰는 듯?
# variable "port_user" {
#     description = "사용자 입력 Port 값"
#     type = number
# }
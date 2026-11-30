
# 목표
    - terraform 작성 시 사용하는 주요 문법


# Structure
    - pro/                            # 최상위 메인 폴더
        ├── README.md
        ├── .gitignore
        ├── infra/
        │   ├── version.tf          # 버전 관리
        │   ├── variables.tf
        │   ├── some_code.tf        # 내부 함수 사용법, 반복문 등...
        │   ├── terraform.tfvars    # 실제 변수에 값을 주입하는 .env 역할
        │   ├── dev.tfvars          # 실제 변수에 값을 주입하는 .env 역할
        │   ├── locals.tf           # 상수 (private + 외부에서 수정 불가)
        │   └── provider.tf         # AWS 공급자에 대한 정보
        │
        └── count/                  # 파일 째 반복문 예시
            ├── main.tf             # count를 사용한 케이스가 맨 아래에 존재
            ... 생략


# 인프라 구성 절차 실행 (현재 위치 + 인프라 구성 파일의 경로에 따라 옵션을 사용할 수 있음 + 초기화)
    1. 테라폼 초기화
        - terraform init

    2. 문법 검사
        - terraform validate

    3. 실행 계획 확인 (planning, simulation)
        - terraform plan

    4. 테라폼 생성 & 적용 (AWS 인스턴스에서 public IP 가져오고, user-name은 ec2-user로 SSH 접속 체크를 해봐야함)
        - terraform apply

    5. 테라폼 삭제
        - terraform destroy

    [ 상대경로 ]
        terraform -chdir=./pro/infra init

    [ 절대경로 ]
        terraform -chdir="C:\Users\Dell5371\Desktop\docker_space\terraform\pro\infra" init

    [ CMD or git bash or mac install ]
        terraform -chdir=./pro/intra init


# Variable 변경을 CLI로 하는 법
    - 예) terraform apply -var="age=99" -var="is_old=true"

    - *.tfvars의 경우, 특정 환경(개발, 운영 등)에 맞게 아래의 명령어로 변수값 재할당 가능함
        - terraform apply -var=file="dev.tfvars"
        - terraform apply -var=file="terraform.tfvars"


# 문법 명령어 사용법
    - for, for_each : ./infra/some_code.tf
    - count, Dynamic, depends_on : ./pro/basic-pro/main.tf


# depends_on
    - 명시적인 참조 선언 -> 리소스 생성 시 지정한 리소스를 참조하거나 생성돼야 한다.


# lifecycle
    - prevent_destroy : 삭제하지 않겠다!
        - Elastic IP, RDS (RDB?), S3 bucket (저장소), Route53, etc...
        # 예) resource "aws_eip" "eip" {
        #     lifecycle {
        #         prevent_destroy = true
        #     }
        #     instance = aws_instance.aws_instance.id
        #     domain = "vpc"
        # }
        
    - create_before_destroy : 생성 후 삭제한다! (리소스 교체 + 무중단 등)
        # 예) resource "aws_eip" "eip" {
        #     lifecycle {
        #         create_before_destroy = true
        #     }
        #     instance = aws_instance.aws_instance.id
        #     domain = "vpc"
        # }

    
# workspace (테라폼 환경의 상태?)
    - 물리적으로는 동일하나, state만 구분함.
    - 목록 조회 : terraform workspace list
    - 공간 생성 : terraform workspace new [공간_이름]
        - root 폴더 아래에 terraform.tfstate.d가 생성됨, 이후 내용물은 terraform apply 실행 시 완성됨
    - 공간 선택 : terraform workspace select [공간_이름]
    - 예)   locals {
                instance_type = {
                    default = "t2.nano"
                    dev = "t3.micro"
                    stg = "t3.small"
                    prd = "t3.medium"
                }
            }
            resource "aws_instance" "web_instance" {
                ami = data.aws_ami.default_AMI.id
                instance_type = local.instance_type[ terraform.workspace ]
                tags = {
                Name = "web-${ terraform.workspace }"
                }
            }


# state (terraform apply 이후에 사용해야함)
    - terraform state list
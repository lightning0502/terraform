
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
    - for_each : 
    

# 목표
    - terraform 작성 시 사용하는 주요 문법


# 인프라 구성 절차 실행 (현재 위치 + 인프라 구성 파일의 경로에 따라 옵션을 사용할 수 있음 + 초기화)
    [ 상대경로 ]
        terraform -chdir=./pro/infra init

    [ 절대경로 ]
        terraform -chdir="C:\Users\Dell5371\Desktop\docker_space\terraform\pro\infra" init

    [ CMD or git bash or mac install ]
        terraform -chdir=./pro/intra init


# Variable
    - d


# Structure
        pro/                        # 최상위 메인 폴더
        ├── README.md
        ├── .gitignore
        ├── infra/
        │   ├── version.tf          # 버전 관리
        │   ├── variables.tf
        │   ├── terraform.tfvars    # 실제 변수에 값을 주입하는 .env 역할
        │   ├── dev.tfvars          # 실제 변수에 값을 주입하는 .env 역할
        │   └── provider.tf         # AWS 공급자에 대한 정보
        │
        ├── 
        ├── 
        ├── v




    - 실무 레벨 프로젝트 구조 (참고용)
    terraform-infra/
        ├── .gitignore
        ├── modules/                # 재사용할 인프라 부품 (함수 개념)
        │   ├── vpc/
        │   │   ├── main.tf
        │   │   ├── variables.tf
        │   │   └── outputs.tf
        │   └── ec2/
        │       ├── main.tf
        │       ├── variables.tf
        │       └── outputs.tf
        └── envs/                   # 실제 배포되는 환경별 폴더 (각각 별도 tfstate 보유)
            ├── dev/
            │   ├── backend.tf      # S3 백엔드 설정
            │   ├── provider.tf
            │   ├── main.tf         # ../../modules/vpc, ec2 호출
            │   └── terraform.tfvars
            └── prod/
                ├── backend.tf
                ├── provider.tf
                ├── main.tf
                └── terraform.tfvars
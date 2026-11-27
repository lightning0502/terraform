
# synopsis
    - 깡통 EC2 구성
    - 문법!


# Structure
    - *.tf : terraform file
    - *.tfvars : 환경 변수 -> 외부 세팅값 사용 가능

    현 깡통 프로젝트 구조
    basic/
        ├── .gitignore
        ├── provider.tf             # terraform init + 버전 관리
        ├── terraform.tfvars        # 실제 변수에 값을 주입하는 .env 역할
        ├── variables.tf            # 변수 선언 (껍데기)
        ├── main.tf                 # EC2 구성에 대한 모든 설정 (중요한 소스코드)
        └── outputs.tf              # 각종 정보를 출력하는 곳 and 통상적으로 인프라 구성 후 결과물 출력하는 곳


    실무 레벨 프로젝트 구조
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


# 인프로 구성 핵심 절차 (명령어)
    - cd basic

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


# target infra system
[ Internet ]
    ↑
    ↑
[ Elastic IP ]     : 리소스 할당 생성
    ↑
    ↑
[ AWS EC2 ]        : AmazonLinux2를 사용하려고 함(EC2-user)
    ↑
    ↑
[ Security Group ] : 인바운드(SSH(port 22)), 아웃바운드(전체) 
    ↑
    ↑
[ VPC(default) ]   : 프로젝트의 기반 + 클라우드내 사설임
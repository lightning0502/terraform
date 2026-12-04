
# synopsis
    - pro-pro-more-big-fan 기반에 kubernetes 도입하기
        - 디테일하게 직접 전체를 구성하기 -> 온프레미스
        - auto mode 기반으로 데이터 파트 직접 구성 -> Elastic Container Registry, Elastic Kubernetes Service를 활용하여 Infrastructure as Code, 코드형 인프라 적용

# kubernetes
    - 컨테이너를 여러 서버에 배치하고 장애를 복구하거나 트래픽에 따라 확장 / 감소하는 시스템
    - 수많은 컨테이너화된 앱의 배포, 확장, 관리를 자동화하는 오픈소스 기반 플랫폼
    - 기본 단위는 클러스터
        - AWS EKS에서 1개 생성 == 클러스터 하나 생성
            - 클러스터 구성
                - 컨트롤 플레인 (master node) -> 클러스터 전체의 CPU -> auto mode 사용 가능
                - 데이터 플레인 (worker node) -> 실제 컨테이너 앱의 구동 및 실제 연산을 담당하는 역할 -> auto mode 사용 시, 집중적 커스텀 영역

# kubernetes 구조
    - 쿠버네티스 중심 기반으로 구성 (./쿠버네티스구조_2.png)
    - AWS EKS 중심 기반으로 구성 (./쿠버네티스구조_2.png)


# project 구조
    /kubernetes
        ├── README.md
        ├── .gitignore
        ├── /apps
        │   ├── /web                    # WEB serber
        │   │   ├── Dockerfile
        │   │   ├── index.html
        │   │   └── nginx.conf
        │   │
        │   └── /was                    # WAS server
        │       ├── Dockerfile
        │       ├── app.py
        │       └── requirements.txt
        │
        ├── /infra                      # 인프라 구성
        │   ├── 01_version.tf           # 버전 관리
        │   ├── 02_variables.tf         # 변수 및 외부 입력 부 처리
        │   ├── 03_locals.tf            # 반복, 상수, 공용
        │   ├── 04_providers.tf         # AWS, region, common tag
        │   ├── 05_vpc.tf               # VPC, subnet, igw, route table ( NAT는 구성하지 않음 )
        │   ├── 06_iam.tf               # Elastic Kubernetes Service Cluster role, auto mode role 구성
        │   ├── 07_logging.tf           # EKS control plane -> 로그 발생 -> cloud watch
        │   ├── 08_eks.tf               # 쿠버네티스 auto mode 기반으로 구성
        │   ├── 09_security.tf          # 보안 그룹
        │   ├── 10_ecr.tf               # WEB / WAS 이미지 저장소, 관리 정책 -> CICD 연계
        │   ├── 11_rds.tf               # MySQL, secrets manager
        │   ├── 12_output.tf            # 각종 정보 출력부
        │   └── terraform.tfvars
        │
        ├── /k8s                        # 쿠버네티스 구성
        │   └── *.yaml.tpl              # 인프라 구성 후 참조랑 리소스(.env?)들을 전달하기 위한 yaml 템플릿
        │
        └── /script                     # 인프라 구성 시 필요한 이미지 구성값 등 연계 작업 용도
            ├── apply-all.bat
            ├── apply-all.sh
            ├── destroy-all.bat
            └── destroy-all.sh
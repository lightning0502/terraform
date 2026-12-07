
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
    - AWS EKS 중심 기반으로 구성 (./쿠버네티스구조_1.png)
    - 도입 장점
        1. 배포 표준화
            - WEB, WAS를 컨테이너 이미지로 구성 -> 동일 이미지를 DEV/STG/PRD 환경에 배포
        2. 자동 장애 복구 기능
            - Pod가 종료(강제 또는 장애 등)되면 Deployment가 새로운 Pod를 자동 생성함 (Pod 내부에 컨테이너가 존재함)
        3. 빠른 확장
            - Horizontal Pod Autoscaler가 트래픽 또는 자원 사용량을 체크 -> Pod 수량을 자동 조절함
        4. 서비스 연결 단순화 (트래픽 이동 부분)
            - WEB pod 앞에 Web Service라는 고정 이름으로 접근 -> pod 삭제 후 IP가 변경되더라도 web service가 앞에서 커버링 가능
            - 대표 IP로만 접근 -> low-level 부분은 알아서 처리 됨
        5. 무중단 업데이트
            - pod의 수가 항상 유지 됨
            - 업데이트 또는 교체 이슈에 무중단 대응 가능
        6. 고가용성
            - Pod가 분산되어 node 안에서 n개의 pod가 존재 가능함 -> multi AZ 구성 가능
        7. 선언형 관리
            - 서버에 직접 접속해서 관리 안 함 (old ver)
            - .yaml(쿠버네티스 구성) + .tf(테라폼으로 인프라 구성)으로 원하는 state를 설정 가능
            - 동적으로 세팅되는 값들의 처리는 .tpl(템플릿)을 사용할 수 있음 예) *.yaml.tpl
        8. CI CD 연계
            - Github Action, Elastic Container Registry(이미지 저장소), ArgoCD 등을 사용하여 이미지 빌드 및 배포 등 자동화 가능
        9. 서비스 확장
            - WEB / WAS / DB 1차 구성 -> CI CD 연결 -> 모니터링 기능 추가 -> 항상 동일한 환경으로 서비스 제공 가능함.

    - kubectl (kubernetes control)
        1. 설치 : curl.exe -LO "https://dl.k8s.io/release/v1.37.0/bin/windows/amd64/kubectl.exe"
        2. cluster 관리 및 제어하기 위한 CLI tool
        3. Pod / Container 배포 및 resource 생성/삭제 + 상태 체크 + 외부에서 로그 확인 등
        4. 방향성 : kubectl(local PC) -> RestAPI -> Internet Gateway -> AWS load balancer -> ingress -> API server(Control plane 소속) -> etc...
        5. *.k8s (k ubernete s)
        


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
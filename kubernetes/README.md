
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


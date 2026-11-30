
# synopsis
    - terraform 연습 -> IaC 실습


# terraform 정의
    - terraform은 HCL(Hashicorp Configuration Language)를 기반으로 인프라 코드를 정의하고 관리하는 선언형 IaC 도구


# 구성
    - terraform(HCL) : IaC 도구, 인프라 생성 & 관리 & 제어
    - Provider : AWS, Azure, GCP 등 클라우드 API 호출
    - *.tf : HCL 기반 변수 설정 단위
    - *.tfvars : 외부에서 변수 할당
    - *.tfstate : 중요한 것! 인프라 생성 후 설정 + Hash값 등을 저장하는 파일
locals {
  project = "인프라 자동화"
  env = "${var.environment_DEV}"

  # 타변수 참조 가능
  name = "${local.project}-${local.env}"
}
#!/bin/bash
set -euo pipefail

echo "base branch: ${BASE_BRANCH_NAME}"
echo "head branch: ${HEAD_BRANCH_NAME}"

cat <<EOF_BACKEND > backend.tf
terraform {
  backend "s3" {
    key = "${BASE_REPO_NAME}-${BASE_BRANCH_NAME}.tfstate"
    bucket = "${COMPANY}-terraform-state-s3-bucket"
    region = "${AWS_DEFAULT_REGION}"
  }
}
EOF_BACKEND

cat <<EOF_ATLANTIS > atlantis.yaml
version: 2
projects:
- name: ${BASE_BRANCH_NAME}
  dir: .
  workflow: ${BASE_BRANCH_NAME}
workflows:
  ${BASE_BRANCH_NAME}:
    plan:
      steps:
      - env:
          name: TF_VAR_repo_name
          command: 'echo "${BASE_REPO_NAME}"'
      - env:
          name: TF_VAR_branch_name
          command: 'echo "${BASE_BRANCH_NAME}"'
      - run: rm -rf .terraform
      - init:
          extra_args: [-force-copy]
      - plan:
          extra_args: ["-var-file", "env/${BASE_BRANCH_NAME}.tfvars"]
EOF_ATLANTIS
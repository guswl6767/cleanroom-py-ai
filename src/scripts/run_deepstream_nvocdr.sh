#!/usr/bin/env bash
set -euo pipefail

: "${NVOCDR_DIR:=/opt/nvocdr}"
: "${MODELS_DIR:=/models}"
: "${ENGINES_DIR:=/engines}"

# 1) 엔진 없으면 생성
/usr/local/bin/build_engines.sh

# 2) nvOCDR DeepStream 샘플 경로(레포 내부)
#    (레포 구조는 바뀔 수 있으니 실제 파일명은 컨테이너에서 확인)
cd "${NVOCDR_DIR}"

# 예시: deepstream 샘플이 제공하는 config를 실행한다고 가정
# (여기서 네 입력 소스 파일/RTSP로 config만 바꿔 끼우면 됨)
if [ -f "deepstream/configs/nvocdr_app_config.txt" ]; then
  deepstream-app -c "deepstream/configs/nvocdr_app_config.txt"
else
  echo "[ERR] DeepStream nvOCDR sample config not found."
  echo "Check: ${NVOCDR_DIR}/deepstream/ ..."
  exit 1
fi

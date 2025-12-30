#!/usr/bin/env bash
set -euo pipefail

: "${MODELS_DIR:=/models}"
: "${ENGINES_DIR:=/engines}"

mkdir -p "${MODELS_DIR}" "${ENGINES_DIR}"
cd "${MODELS_DIR}"

# 1) download ONNX + character_list (README와 동일 경로)
if [ ! -f "ocdnet.onnx" ]; then
  wget --content-disposition \
    'https://api.ngc.nvidia.com/v2/models/org/nvidia/team/tao/ocdnet/deployable_v1.0/files?redirect=true&path=dcn_resnet18.onnx' \
    -O ocdnet.onnx
fi

if [ ! -f "ocrnet.onnx" ]; then
  wget --content-disposition \
    'https://api.ngc.nvidia.com/v2/models/org/nvidia/team/tao/ocrnet/deployable_v1.0.1/files?redirect=true&path=ocrnet_resnet50.onnx' \
    -O ocrnet.onnx
fi

if [ ! -f "character_list.txt" ]; then
  wget --content-disposition \
    'https://api.ngc.nvidia.com/v2/models/org/nvidia/team/tao/ocrnet/deployable_v1.0/files?redirect=true&path=character_list' \
    -O character_list.txt
fi

# 2) build engines if not exist
cd "${ENGINES_DIR}"

if [ ! -f "ocdnet.fp16.engine" ]; then
  /usr/src/tensorrt/bin/trtexec \
    --onnx="${MODELS_DIR}/ocdnet.onnx" \
    --minShapes=input:1x3x736x1280 \
    --optShapes=input:1x3x736x1280 \
    --maxShapes=input:4x3x736x1280 \
    --fp16 \
    --saveEngine="./ocdnet.fp16.engine"
fi

if [ ! -f "ocrnet.fp16.engine" ]; then
  /usr/src/tensorrt/bin/trtexec \
    --onnx="${MODELS_DIR}/ocrnet.onnx" \
    --minShapes=input:1x1x32x100 \
    --optShapes=input:32x1x32x100 \
    --maxShapes=input:32x1x32x100 \
    --fp16 \
    --saveEngine="./ocrnet.fp16.engine"
fi

echo "[OK] Engines ready in ${ENGINES_DIR}"

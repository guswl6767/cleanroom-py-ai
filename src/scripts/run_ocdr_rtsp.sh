#!/usr/bin/env bash
set -euo pipefail

RTSP_URL="${1:-rtsp://id:pw@ip:554/stream}"
LATENCY_MS="${2:-200}"
SINK="${3:-display}"     # display | fakesink | file
OUT_MP4="${4:-/data/output.mp4}"

OCDR_SO=/opt/nvocdr/deepstream/libnvocdr_impl.so
ENGINE_DIR=/root/Storage/cleanroom-py-ai/nvocdr/engines
MODEL_DIR=/root/Storage/cleanroom-py-ai/nvocdr/models

if [ "${SINK}" = "display" ]; then
  SINK_ELEM="nveglglessink sync=0"
elif [ "${SINK}" = "fakesink" ]; then
  SINK_ELEM="fakesink sync=0"
elif [ "${SINK}" = "file" ]; then
  SINK_ELEM="nvv4l2h264enc bitrate=6000000 insert-sps-pps=1 iframeinterval=30 ! h264parse ! qtmux ! filesink location=${OUT_MP4} sync=0"
else
  echo "SINK must be one of: display | fakesink | file"
  exit 1
fi

gst-launch-1.0 -e \
  nvstreammux name=m batch-size=1 width=1280 height=720 live-source=1 batched-push-timeout=40000 ! \
    nvdsvideotemplate customlib-name="${OCDR_SO}" \
      customlib-props="ocdnet-engine-path:${ENGINE_DIR}/ocdnet.fp16.engine" \
      customlib-props="ocdnet-input-shape:3,736,1280" \
      customlib-props="ocdnet-binarize-threshold:0.1" \
      customlib-props="ocdnet-polygon-threshold:0.3" \
      customlib-props="ocdnet-max-candidate:200" \
      customlib-props="ocdnet-unclip-ratio:1.5" \
      customlib-props="ocrnet-engine-path:${ENGINE_DIR}/ocrnet.fp16.engine" \
      customlib-props="ocrnet-dict-path:${MODEL_DIR}/character_list.txt" \
      customlib-props="ocrnet-input-shape:1,32,100" ! \
    nvmultistreamtiler rows=1 columns=1 width=1280 height=720 ! \
    nvvideoconvert ! nvdsosd ! nvvideoconvert ! \
    ${SINK_ELEM} \
  rtspsrc location="${RTSP_URL}" protocols=tcp latency="${LATENCY_MS}" drop-on-latency=true ! \
    rtph264depay ! h264parse ! nvv4l2decoder ! \
    queue ! m.sink_0

# =========================
# 0) DeepStream base
# =========================
ARG DS_IMAGE="nvcr.io/nvidia/deepstream:8.0-triton-multiarch"
FROM ${DS_IMAGE}

ARG PYTHON_VERSION=3.9
ARG CONDA_ENV=cleanroom_env

ENV TZ=Asia/Seoul \
    DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    CONDA_DIR=/opt/conda \
    PATH=/opt/conda/bin:$PATH

# =========================
# 1) apt packages
# =========================
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      wget curl git vim tmux ca-certificates \
      build-essential cmake pkg-config \
      libopencv-dev \
      libgl1 libglib2.0-0 \
    && rm -rf /var/lib/apt/lists/*

# =========================
# 2) Miniforge (no ToS)
# =========================
RUN wget -q https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Linux-x86_64.sh \
      -O /tmp/miniforge.sh && \
    bash /tmp/miniforge.sh -b -p $CONDA_DIR && \
    rm -f /tmp/miniforge.sh && \
    $CONDA_DIR/bin/conda clean -afy

SHELL ["/bin/bash", "-lc"]

RUN conda create -n ${CONDA_ENV} python=${PYTHON_VERSION} -y && conda clean -afy
ENV CONDA_DEFAULT_ENV=${CONDA_ENV}
ENV PATH=$CONDA_DIR/envs/${CONDA_ENV}/bin:$PATH

# (선택) python 도구들
RUN pip install --no-cache-dir numpy opencv-python==4.* tqdm

# =========================
# 3) nvOCDR build
# =========================
ENV NVOCDR_DIR=/opt/nvocdr
RUN git clone https://github.com/NVIDIA-AI-IOT/NVIDIA-Optical-Character-Detection-and-Recognition-Solution.git ${NVOCDR_DIR} && \
    cd ${NVOCDR_DIR} && \
    make && \
    echo "export LD_LIBRARY_PATH=${NVOCDR_DIR}:\$LD_LIBRARY_PATH" >> /etc/bash.bashrc

# =========================
# 4) scripts
# =========================
COPY src/scripts/build_engines.sh /usr/local/bin/build_engines.sh
COPY src/scripts/run_deepstream_nvocdr.sh /usr/local/bin/run_deepstream_nvocdr.sh
RUN chmod +x /usr/local/bin/build_engines.sh /usr/local/bin/run_deepstream_nvocdr.sh

WORKDIR /root/Projects/cleanroom-py-ai

CMD ["bash"]

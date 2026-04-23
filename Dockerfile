FROM yanwk/comfyui-boot:cu126-slim

WORKDIR /app

RUN apt-get update && apt-get install -y git

COPY custom_nodes.txt /tmp/custom_nodes.txt

RUN mkdir -p /app/custom_nodes && \
    while read repo; do \
        git clone $repo /app/custom_nodes/$(basename $repo); \
    done < /tmp/custom_nodes.txt

# 自动安装依赖
RUN find /app/custom_nodes -name "requirements.txt" -exec pip install -r {} \; || true



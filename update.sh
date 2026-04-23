#!/bin/bash

set -e

SERVICE_NAME="comfyui"
IMAGE_NAME="my-comfyui"
BASE_IMAGE="yanwk/comfyui-boot:cu126-slim"

echo "==== [1] 拉取最新基础镜像 ===="
docker pull ${BASE_IMAGE}

echo "==== [2] 构建自定义镜像 ===="
docker build --pull -t ${IMAGE_NAME} .

echo "==== [3] 使用 docker-compose 重建容器 ===="
docker compose up -d --force-recreate

echo "==== 完成 ===="
echo "访问: http://localhost:8188"

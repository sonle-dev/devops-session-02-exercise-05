#!/bin/bash
# Script triển khai môi trường Production cho StoreX
# Kết hợp file cấu hình gốc (docker-compose.yml) và cấu hình Production (docker-compose.prod.yml),
# tự động bỏ qua docker-compose.override.yml.

set -e

echo "[1/3] Kiểm tra hợp lệ cấu hình Production..."
docker compose -f docker-compose.yml -f docker-compose.prod.yml config -q

echo "[2/3] Khởi chạy StoreX ở môi trường Production (3 replicas backend, giới hạn 512M RAM)..."
docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d --remove-orphans

echo "[3/3] Trạng thái các container Production:"
docker compose -f docker-compose.yml -f docker-compose.prod.yml ps

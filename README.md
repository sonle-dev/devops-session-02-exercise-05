# Bài Tập 5: Thiết kế kiến trúc triển khai Đa môi trường (Multi-environment)

* **Dự án:** StoreX (`backend` + `postgres`)
* **Học viên:** sonledev

---

## 1. Kiến trúc 3 file Compose theo nguyên tắc DRY (Don't Repeat Yourself)

Thay vì sao chép toàn bộ cấu hình sang nhiều file riêng lẻ dễ lệch cấu hình, hệ thống tách thành 3 tầng:

| File | Vai trò | Mục đích |
| :--- | :--- | :--- |
| **`docker-compose.yml`** | **Base** (cấu hình nền tảng) | Chứa các thành phần dùng chung ở mọi môi trường: image (`storex-backend:v4`, `postgres:13`), biến kết nối Database (`SPRING_DATASOURCE_*`), `healthcheck`, network `storex_net`, volume `postgres_data`. Không mở sẵn port cố định để tránh xung đột khi scale nhiều replica ở Production. |
| **`docker-compose.override.yml`** | **Staging / Dev** (tự động nạp) | Chạy `1` replica, bật `ENV=staging`, `LOG_LEVEL=DEBUG`, mở port ứng dụng (`8080:8080`), port remote debug Java (`5005:5005`) và port DB (`5432:5432`) ra máy host để kiểm thử và debug nội bộ. |
| **`docker-compose.prod.yml`** | **Production** (ghi đè tường minh) | Bật `ENV=production`, `LOG_LEVEL=WARN`, chính sách `restart: always`, scale `backend` lên `3` replicas (`deploy.replicas: 3`), chỉ dùng `expose: ["8080"]` nội bộ (không bind trùng port host) và giới hạn tài nguyên `deploy.resources.limits` (tối đa `512M` RAM, `0.50` CPU cho mỗi container backend; `1G` RAM, `1.00` CPU cho Postgres). |

---

## 2. Hướng dẫn triển khai từng môi trường

### 2.1. Môi trường Staging / Development
Docker Compose mặc định tự động đọc và gộp `docker-compose.yml` + `docker-compose.override.yml`:

```bash
# Kiểm tra cấu hình sau khi gộp Base + Override
docker compose config

# Khởi chạy môi trường Staging/Dev
docker compose up -d

# Tắt môi trường Staging/Dev
docker compose down
```
*(Nếu dùng Docker Compose v1 cũ, thay `docker compose` bằng `docker-compose`).*

---

### 2.2. Môi trường Production
Sử dụng cờ `-f` chỉ định rõ danh sách file theo thứ tự ghi đè (`docker-compose.yml` trước, `docker-compose.prod.yml` sau). Khi dùng `-f`, Docker Compose sẽ **bỏ qua** `docker-compose.override.yml`, đảm bảo cổng debug và cấu hình dev không bị lộ ra Production:

```bash
# Kiểm tra cấu hình sau khi gộp Base + Production
docker compose -f docker-compose.yml -f docker-compose.prod.yml config

# Khởi chạy môi trường Production
docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d
# Hoặc với Docker Compose v1:
docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d

# Xem danh sách 3 replicas backend + postgres đang chạy
docker compose -f docker-compose.yml -f docker-compose.prod.yml ps

# Tắt môi trường Production
docker compose -f docker-compose.yml -f docker-compose.prod.yml down
```

Hoặc chạy trực tiếp bằng script đi kèm:
```bash
chmod +x deploy-prod.sh
./deploy-prod.sh
```

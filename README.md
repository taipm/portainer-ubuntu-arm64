# Portainer CE for Ubuntu ARM64

Bộ cài đặt Portainer CE sử dụng Docker Compose cho Ubuntu ARM64 (chạy trên Parallels/macOS).

## Yêu cầu hệ thống

- Ubuntu 20.04/22.04/24.04 ARM64
- RAM: 2GB+ (khuyến nghị 4GB)
- Disk: 10GB+ trống
- Parallels Desktop trên macOS (Apple Silicon)

## Cài đặt nhanh

### 1. Clone repository

```bash
git clone https://github.com/YOUR_USERNAME/portainer-ubuntu-arm64.git
cd portainer-ubuntu-arm64
```

### 2. Chạy script cài đặt

```bash
chmod +x install.sh
sudo ./install.sh
```

Script sẽ tự động:
- Cập nhật hệ thống
- Cài đặt Docker CE
- Cài đặt Docker Compose
- Khởi động Portainer

## Cài đặt thủ công

Nếu đã có Docker, chỉ cần chạy:

```bash
docker compose up -d
```

## Truy cập Portainer

Sau khi cài đặt, truy cập Portainer tại:

| Giao thức | URL |
|-----------|-----|
| HTTPS (khuyến nghị) | `https://<IP-ADDRESS>:9443` |
| HTTP | `http://<IP-ADDRESS>:9000` |

Lấy địa chỉ IP của Ubuntu VM:
```bash
hostname -I | awk '{print $1}'
```

## Thiết lập lần đầu

1. Mở trình duyệt và truy cập URL trên
2. Tạo tài khoản admin (username + password)
3. Chọn "Get Started" để kết nối Docker local
4. Bắt đầu quản lý containers!

## Các lệnh thường dùng

```bash
# Khởi động Portainer
docker compose up -d

# Dừng Portainer
docker compose down

# Xem logs
docker compose logs -f

# Kiểm tra trạng thái
docker compose ps

# Restart Portainer
docker compose restart

# Cập nhật Portainer lên phiên bản mới nhất
docker compose pull
docker compose up -d
```

## Cấu trúc thư mục

```
portainer-ubuntu-arm64/
├── docker-compose.yml    # Cấu hình Docker Compose chính
├── install.sh            # Script cài đặt tự động
├── uninstall.sh          # Script gỡ cài đặt
├── .env.example          # File cấu hình mẫu
└── README.md             # Hướng dẫn sử dụng
```

## Cấu hình

### Thay đổi múi giờ

Chỉnh sửa trong `docker-compose.yml`:

```yaml
environment:
  - TZ=Asia/Ho_Chi_Minh  # Thay đổi theo múi giờ của bạn
```

### Thay đổi port

Chỉnh sửa trong `docker-compose.yml`:

```yaml
ports:
  - "8000:8000"   # Edge Agent
  - "9443:9443"   # HTTPS Web UI
  - "9000:9000"   # HTTP Web UI
```

## Bảo mật

- Luôn sử dụng HTTPS (port 9443) trong môi trường production
- Có thể xóa port 9000 (HTTP) để tăng bảo mật:

```yaml
ports:
  - "9443:9443"   # Chỉ giữ HTTPS
```

- Đặt mật khẩu admin mạnh khi thiết lập lần đầu

## Gỡ cài đặt

```bash
chmod +x uninstall.sh
sudo ./uninstall.sh
```

## Troubleshooting

### Không thể kết nối Docker socket

```bash
sudo chmod 666 /var/run/docker.sock
```

### Port đã được sử dụng

```bash
# Kiểm tra port đang dùng
sudo lsof -i :9000
sudo lsof -i :9443

# Thay đổi port trong docker-compose.yml
```

### Xem logs chi tiết

```bash
docker logs portainer
```

## Tài liệu tham khảo

- [Portainer Documentation](https://docs.portainer.io/)
- [Docker Documentation](https://docs.docker.com/)
- [Portainer GitHub](https://github.com/portainer/portainer)

## License

MIT License

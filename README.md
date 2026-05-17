# Hệ thống Quản lý Người dùng Phân quyền

Hệ thống Full-stack bao gồm Backend (ASP.NET Core Web API) và Frontend (Flutter) với tính năng xác thực JWT và phân quyền người dùng.

## Yêu cầu hệ thống
- **Docker & Docker Compose** (Để chạy SQL Server và Backend dễ dàng)
- **.NET 6 SDK** (Nếu muốn chạy backend không qua Docker)
- **Flutter SDK** (Để chạy Frontend)

## Cấu trúc thư mục
- `Backend/`: Mã nguồn ASP.NET Core Web API theo Clean Architecture.
- `Frontend/`: Mã nguồn Flutter.
- `docker-compose.yml`: Cấu hình chạy SQL Server và API bằng Docker.

## Hướng dẫn cài đặt Backend

### Cách 1: Chạy bằng Docker (Khuyên dùng)
1. Mở terminal tại thư mục gốc của dự án.
2. Chạy lệnh:
   ```bash
   docker-compose up -d --build
   ```
3. API sẽ chạy tại `http://localhost:8080`.
*(Lưu ý: Mật khẩu mặc định của SQL Server là `Your_password123`)*

### Cách 2: Chạy thủ công
1. Cập nhật chuỗi kết nối (Connection String) trong `Backend/RoleBasedAuth.Api/appsettings.json` để trỏ tới SQL Server của bạn.
2. Mở terminal tại thư mục `Backend/RoleBasedAuth.Api`.
3. Chạy lệnh:
   ```bash
   dotnet ef database update
   dotnet run
   ```

## Hướng dẫn cài đặt Frontend (Flutter)

1. Mở terminal tại thư mục `Frontend`.
2. Chạy lệnh tải các thư viện:
   ```bash
   flutter pub get
   ```
3. Khởi chạy ứng dụng:
   ```bash
   flutter run
   ```

## Tài khoản quản trị mặc định (Seed data)
- **Email**: `admin@admin.com`
- **Mật khẩu**: `Admin@123`

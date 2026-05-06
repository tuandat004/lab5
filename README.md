# Lab 5 — Flutter Todo App + ASP.NET Core JWT Backend

## Kiến trúc hệ thống

```
todo_app (Flutter)  <──HTTP/JWT──>  TodoApi (ASP.NET Core 9) <──EF Core──> todo.db (SQLite)
```

## Cấu trúc thư mục

```
lab5/
├── TodoApi/                    ← Backend ASP.NET Core Web API
│   ├── Controllers/
│   │   ├── AuthController.cs   ← POST /api/auth/register, /api/auth/login
│   │   └── TodoController.cs   ← GET/POST/PUT/DELETE /api/todo (yêu cầu JWT)
│   ├── Data/
│   │   └── AppDbContext.cs     ← EF Core DbContext (SQLite)
│   ├── DTOs/
│   │   └── TodoDtos.cs         ← Record DTOs cho request/response
│   ├── Models/
│   │   ├── User.cs             ← Entity User
│   │   └── TodoItem.cs         ← Entity TodoItem
│   ├── Services/
│   │   ├── AuthService.cs      ← Đăng ký, đăng nhập, tạo JWT
│   │   └── TodoService.cs      ← CRUD Todo
│   ├── appsettings.json        ← JWT config, Connection String
│   └── Program.cs              ← DI, middleware, CORS, JWT auth
│
└── todo_app/                   ← Frontend Flutter
    └── lib/
        ├── config/
        │   └── api_config.dart ← URL backend
        ├── services/
        │   └── api_service.dart← HTTP calls + token management
        ├── screens/
        │   ├── login_screen.dart
        │   ├── register_screen.dart
        │   └── home_screen.dart
        └── main.dart           ← Auto-login via JWT check
```

## Cách chạy

### Bước 1: Chạy Backend (ASP.NET Core)

```powershell
cd C:\Users\Dat\OneDrive\Desktop\lab5\TodoApi
dotnet run
# Server chạy tại: http://localhost:5062
```

> Database SQLite (`todo.db`) được tự động tạo khi server khởi động.

### Bước 2: Kiểm tra IP máy tính

```cmd
ipconfig
# Ghi lại IPv4 Address (ví dụ: 192.168.1.5)
```

### Bước 3: Cập nhật IP trong Flutter

Mở file `todo_app/lib/config/api_config.dart`:
- Khi chạy trên **Android Emulator**: giữ `10.0.2.2` (đây là địa chỉ trỏ về máy host)
- Khi chạy trên **thiết bị thật**: đổi thành IP máy tính (ví dụ: `192.168.1.5`)

### Bước 4: Chạy Flutter App

```powershell
cd C:\Users\Dat\OneDrive\Desktop\lab5\todo_app
flutter run
```

## API Endpoints

| Method | Endpoint | Auth | Mô tả |
|--------|----------|------|-------|
| POST | `/api/auth/register` | Không | Đăng ký tài khoản |
| POST | `/api/auth/login` | Không | Đăng nhập, trả về JWT |
| GET | `/api/todo` | Bearer JWT | Lấy danh sách todo |
| POST | `/api/todo` | Bearer JWT | Tạo todo mới |
| PUT | `/api/todo/{id}` | Bearer JWT | Cập nhật todo |
| DELETE | `/api/todo/{id}` | Bearer JWT | Xóa todo |

## Tính năng

- ✅ Đăng ký / Đăng nhập với JWT (24h)
- ✅ Auto-login: kiểm tra token hết hạn khi mở app
- ✅ CRUD Todo đầy đủ
- ✅ Đánh dấu hoàn thành/chưa hoàn thành
- ✅ Slide để sửa/xóa (flutter_slidable)
- ✅ Tab "Chưa xong" / "Hoàn thành"
- ✅ UI đẹp: dark theme, gradient, glassmorphism
- ✅ Mật khẩu được hash bằng BCrypt
- ✅ CORS cho phép mọi origin

## Test API với curl

```bash
# Đăng ký
curl -X POST http://localhost:5062/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"test@test.com","password":"123456"}'

# Đăng nhập
curl -X POST http://localhost:5062/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@test.com","password":"123456"}'

# Tạo todo (thay YOUR_TOKEN bằng token nhận được)
curl -X POST http://localhost:5062/api/todo \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"title":"Học Flutter","description":"Làm lab 5"}'
```

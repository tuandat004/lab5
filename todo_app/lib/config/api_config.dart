// Địa chỉ IP máy tính của bạn trên mạng LAN (không phải localhost)
// Để lấy IP: mở cmd → gõ ipconfig → xem IPv4 Address
// Khi chạy trên Android emulator, dùng 10.0.2.2 thay cho 127.0.0.1
const String baseUrl = 'http://10.0.2.2:5076/api';

const String registerUrl = '$baseUrl/auth/register';
const String loginUrl = '$baseUrl/auth/login';
const String todoUrl = '$baseUrl/todo';

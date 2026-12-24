# TechNews – Website tin tức công nghệ (ASP.NET Web Forms, .NET Framework 4.7.2)

Gồm **2 phân hệ**: trang người dùng (xem tin, đăng nhập/đăng ký, bình luận, lưu bài) và trang quản trị
(Bootstrap 5, Master Page riêng, soạn bài bằng CKEditor 5).

## 1. Cài đặt nhanh
1. Mở SQL Server Management Studio, chạy `Database/TechNews.sql` (tạo CSDL `TechNews`, bảng, dữ liệu mẫu).
2. Mở `TechNews.sln` bằng Visual Studio 2019/2022 (cần workload *ASP.NET and web development*).
3. Sửa chuỗi kết nối `TechNewsDb` trong `TechNews/Web.config` nếu không dùng LocalDB
   (ví dụ SQL Express: `Server=.\SQLEXPRESS;Database=TechNews;Trusted_Connection=True;`).
4. Nhấn **F5**. Cần Internet vì Bootstrap, Chart.js và CKEditor nạp từ CDN.

Tài khoản mẫu (có trong script SQL):

| Vai trò | Tài khoản | Mật khẩu |
|---|---|---|
| Admin | `admin` | `Admin@123` |
| Editor | `editor1` | `Editor@123` |
| User | `user1` / `user2` | `User@123` |

## 2. Mô hình 3 lớp (tách thành 4 project trong một Solution)
| Project | Lớp | Vai trò | Tham chiếu |
|---|---|---|---|
| `TechNews.DTO` | Models | Các lớp dữ liệu (`ArticleDTO`, `UserDTO`, …) và `OperationResult` | không |
| `TechNews.DAL` | Data Access | Truy cập SQL Server bằng ADO.NET, tham số hóa 100%, Transaction khi ghi nhiều bảng | DTO |
| `TechNews.BUS` | Business | Nghiệp vụ: kiểm tra dữ liệu, tạo slug, băm mật khẩu, lọc HTML, thống kê | DTO, DAL |
| `TechNews` (Web) | Presentation | Giao diện Web Forms (`.aspx`, `.master`), chỉ gọi BUS, không chứa SQL | DTO, BUS |

Luồng: `.aspx.cs` → `BUS` → `DAL` → SQL Server; dữ liệu đi lại bằng `DTO`.
Chiều tham chiếu một hướng nên DAL không thể gọi ngược lên BUS hay giao diện.
Trong project Web, thư mục `Helpers/` chỉ giữ các tiện ích cần `System.Web` (đăng nhập, tải ảnh, thông báo giao diện).
Chuỗi kết nối vẫn nằm ở `Web.config` của project Web (DAL đọc qua `ConfigurationManager`).

## 3. Chức năng
**Người dùng:** danh sách bài theo tuần có phân trang, lọc theo chuyên mục/tag, tìm kiếm, banner, bài xem nhiều;
trang chi tiết (mục lục tự sinh, đếm lượt xem), đăng ký/đăng nhập, bình luận, lưu bài (`Bookmarks.aspx`).

**Quản trị** (`/Admin`, vai trò Admin hoặc Editor):
- Dashboard, **Báo cáo** (KPI + 4 biểu đồ Chart.js: lượt xem theo ngày, top bài, bình luận theo ngày, bài theo chuyên mục)
- Thêm/sửa/xóa: **Bài viết** (CKEditor 5 cho cả *Mô tả* và *Nội dung chi tiết*, cùng kiểu `NVARCHAR(MAX)`), **Chuyên mục**, **Tag**, duyệt (ẩn/hiện/xóa) **Bình luận**
- Chỉ **Admin**: **Người dùng & phân quyền**, **Banner**, **Cấu hình site**

## 4. Bảo mật đã làm
- Mật khẩu `SHA-256(Salt + mật khẩu)`, khớp cách script SQL tạo dữ liệu mẫu.
- Forms Authentication + phân quyền theo vai trò (`Admin/Web.config` và kiểm tra lại ở `AdminBasePage`).
- Truy vấn tham số hóa (chống SQL Injection); dữ liệu hiển thị được HTML-encode (chống XSS);
  HTML từ CKEditor được lọc script/iframe/`on*` trước khi lưu.
- Tải ảnh: kiểm tra đuôi tệp, dung lượng 5 MB và chữ ký tệp; đổi tên ngẫu nhiên; chỉ staff được tải.
- Chống open-redirect ở `ReturnUrl`; trang admin không cache.

## 5. Lưu ý
- Ảnh trong bài mẫu nằm ở `Content/ArticleImages/`; ảnh tải lên từ trang quản trị lưu ở `Uploads/`.
- Bộ lọc HTML là bản cơ bản cho bài tập; dự án thật nên dùng thư viện chuyên dụng.
- Chức năng AI: tóm tắt bài (trang bài viết), gợi ý tiêu đề và tag (trang soạn bài). Cấu hình: dán API key Gemini vào `GeminiApiKey` trong `TechNews/Web.config`.
- Project được viết mà **chưa biên dịch trên máy thật** (môi trường tạo mã không có Visual Studio). Nếu Build báo lỗi,
  hãy gửi lại thông báo lỗi để chỉnh.

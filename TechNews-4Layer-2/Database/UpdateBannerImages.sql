-- Chạy file này nếu bạn đã tạo CSDL từ bản script cũ: đổi ảnh banner sang độ phân giải 1920x640 cho sắc nét.
USE TechNews;
GO
UPDATE Banners SET ImageUrl = REPLACE(ImageUrl, '/1200/400', '/1920/640') WHERE ImageUrl LIKE '%/1200/400';
GO

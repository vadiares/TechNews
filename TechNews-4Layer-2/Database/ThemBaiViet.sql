-- Thêm 14 bài viết. Chạy SAU TechNews.sql. Chạy lại nhiều lần cũng không bị trùng.
USE TechNews;
GO
SET NOCOUNT ON;
DECLARE @Author INT = (SELECT UserId FROM Users WHERE Username = 'admin');
DECLARE @Id INT;

IF NOT EXISTS (SELECT 1 FROM Articles WHERE Slug = 'siri-ai-them-tieng-viet')
BEGIN
  INSERT INTO Articles (Title, Slug, Summary, Content, ThumbnailUrl, CategoryId, AuthorId, Status, IsFeatured, ViewCount, CreatedAt)
  VALUES (N'Siri AI bổ sung tiếng Việt trên iOS 27.3', 'siri-ai-them-tieng-viet', N'<p>Apple phát hành iOS 27.3, đưa tiếng Việt (bản beta) vào Siri AI thế hệ mới.</p>',
    N'<p>Theo bản điểm tin ngày 16/12 dẫn VnExpress và Dân Trí, tiếng Việt là ngôn ngữ thứ bảy được Siri AI hỗ trợ.</p><p>Tính năng đang ở giai đoạn beta, nên trải nghiệm thực tế có thể còn thay đổi qua các bản cập nhật sau.</p><p><em>Nguồn: <a href="https://dev.to/vuhung16au/diem-tin-tri-tue-nhan-tao-mo-hinh-ngon-ngu-lon-llms-tai-viet-nam-16122026-4300" target="_blank" rel="noopener">DEV Community (tổng hợp)</a></em></p>',
    N'~/Content/ArticleImages/ai-tao-sinh-02.jpg', 1, @Author, 1, 0, 412, '2026-12-16T09:00:00');
  SET @Id = SCOPE_IDENTITY();
  INSERT INTO ArticleTags (ArticleId, TagId) SELECT @Id, TagId FROM Tags WHERE Slug IN ('ai', 'iphone');
  INSERT INTO ArticleViewDaily (ArticleId, ViewDate, ViewCount, IsDemo)
    SELECT @Id, DATEADD(DAY, -v.d, CONVERT(date, GETDATE())), 12 + ((@Id * 17 + v.d * 11) % 57), 1
    FROM (VALUES (0),(1),(2),(3),(4),(5),(6)) v(d);
END

IF NOT EXISTS (SELECT 1 FROM Articles WHERE Slug = 'viettel-cong-bo-mo-hinh-vai-1-3')
BEGIN
  INSERT INTO Articles (Title, Slug, Summary, Content, ThumbnailUrl, CategoryId, AuthorId, Status, IsFeatured, ViewCount, CreatedAt)
  VALUES (N'Viettel AI công bố mô hình ngôn ngữ lớn VAI-1.3', 'viettel-cong-bo-mo-hinh-vai-1-3', N'<p>Mô hình VAI-1.3 được phát triển trên nền tảng NVIDIA Nemotron 3 Super, tập trung vào tiếng Việt.</p>',
    N'<p>Theo bản điểm tin ngày 17/12, mô hình được huấn luyện với hơn 80 tỷ token tiếng Việt.</p><p>Đây là một bước trong hướng phát triển AI chủ quyền, tức là doanh nghiệp trong nước tự làm chủ quy trình huấn luyện.</p><p><em>Nguồn: <a href="https://dev.to/vuhung16au/diem-tin-tri-tue-nhan-tao-mo-hinh-ngon-ngu-lon-llms-tai-viet-nam-17122026-1opa" target="_blank" rel="noopener">DEV Community (tổng hợp)</a></em></p>',
    N'~/Content/ArticleImages/ai-tao-sinh-03.jpg', 1, @Author, 1, 0, 356, '2026-12-17T09:00:00');
  SET @Id = SCOPE_IDENTITY();
  INSERT INTO ArticleTags (ArticleId, TagId) SELECT @Id, TagId FROM Tags WHERE Slug IN ('ai', 'chip');
  INSERT INTO ArticleViewDaily (ArticleId, ViewDate, ViewCount, IsDemo)
    SELECT @Id, DATEADD(DAY, -v.d, CONVERT(date, GETDATE())), 12 + ((@Id * 17 + v.d * 11) % 57), 1
    FROM (VALUES (0),(1),(2),(3),(4),(5),(6)) v(d);
END

IF NOT EXISTS (SELECT 1 FROM Articles WHERE Slug = 'amazon-mo-cua-cho-tac-nhan-ai')
BEGIN
  INSERT INTO Articles (Title, Slug, Summary, Content, ThumbnailUrl, CategoryId, AuthorId, Status, IsFeatured, ViewCount, CreatedAt)
  VALUES (N'Amazon lần đầu cho tác nhân AI bên ngoài tiếp cận trang mua sắm', 'amazon-mo-cua-cho-tac-nhan-ai', N'<p>Qua thỏa thuận với Instinct, tác nhân AI được tiếp cận Amazon ở mức hạn chế.</p>',
    N'<p>Khi người dùng tìm sản phẩm, tác nhân AI có thể gợi ý mặt hàng đang bán trên Amazon.</p><p>Quyền truy cập hiện còn rất giới hạn.</p><p><em>Nguồn: <a href="https://www.vietnamplus.vn/nhung-bien-dong-toan-cau-qua-dau-chan-ky-thuat-so-nam-2026-post1156361.vnp" target="_blank" rel="noopener">VietnamPlus</a></em></p>',
    N'~/Content/ArticleImages/ai-tao-sinh-01.jpg', 1, @Author, 1, 0, 188, '2026-12-22T09:00:00');
  SET @Id = SCOPE_IDENTITY();
  INSERT INTO ArticleTags (ArticleId, TagId) SELECT @Id, TagId FROM Tags WHERE Slug IN ('ai');
  INSERT INTO ArticleViewDaily (ArticleId, ViewDate, ViewCount, IsDemo)
    SELECT @Id, DATEADD(DAY, -v.d, CONVERT(date, GETDATE())), 12 + ((@Id * 17 + v.d * 11) % 57), 1
    FROM (VALUES (0),(1),(2),(3),(4),(5),(6)) v(d);
END

IF NOT EXISTS (SELECT 1 FROM Articles WHERE Slug = 'iphone-21-lo-tinh-nang-privacy-island')
BEGIN
  INSERT INTO Articles (Title, Slug, Summary, Content, ThumbnailUrl, CategoryId, AuthorId, Status, IsFeatured, ViewCount, CreatedAt)
  VALUES (N'Tin đồn: iPhone 21 có thể thêm tính năng chống nhìn trộm', 'iphone-21-lo-tinh-nang-privacy-island', N'<p>Nguồn rò rỉ cho biết Apple có thể che nội dung ở vùng Dynamic Island khi nhìn từ góc nghiêng.</p>',
    N'<p>Thông tin đến từ tài khoản Ice Universe, với tên gọi được nhắc tới là Privacy Island.</p><p>Apple chưa xác nhận, nên đây chỉ là tin đồn.</p><p><em>Nguồn: <a href="https://dantri.com.vn/cong-nghe/diem-tuan-iphone-21-galaxy-s27-lo-thong-tin-moi-20261213004443726.htm" target="_blank" rel="noopener">Dân Trí</a></em></p>',
    N'~/Content/ArticleImages/smartphone-gap-xu-huong-hay-to-mo-02.jpg', 2, @Author, 1, 0, 275, '2026-12-13T09:00:00');
  SET @Id = SCOPE_IDENTITY();
  INSERT INTO ArticleTags (ArticleId, TagId) SELECT @Id, TagId FROM Tags WHERE Slug IN ('iphone');
  INSERT INTO ArticleViewDaily (ArticleId, ViewDate, ViewCount, IsDemo)
    SELECT @Id, DATEADD(DAY, -v.d, CONVERT(date, GETDATE())), 12 + ((@Id * 17 + v.d * 11) % 57), 1
    FROM (VALUES (0),(1),(2),(3),(4),(5),(6)) v(d);
END

IF NOT EXISTS (SELECT 1 FROM Articles WHERE Slug = 'galaxy-s27-co-the-tro-lai-bo-nho-128gb')
BEGIN
  INSERT INTO Articles (Title, Slug, Summary, Content, ThumbnailUrl, CategoryId, AuthorId, Status, IsFeatured, ViewCount, CreatedAt)
  VALUES (N'Galaxy S27 có thể quay lại bản bộ nhớ 128GB', 'galaxy-s27-co-the-tro-lai-bo-nho-128gb', N'<p>Giá chip nhớ tăng mạnh có thể khiến Samsung đưa tùy chọn 128GB trở lại.</p>',
    N'<p>Theo các nguồn rò rỉ, mục tiêu là giữ giá Galaxy S27 không tăng nhiều so với thế hệ trước.</p><p>Galaxy S26 bản tiêu chuẩn đã bắt đầu từ 256GB, nên đây sẽ là một bước lùi.</p><p><em>Nguồn: <a href="https://dantri.com.vn/cong-nghe/diem-tuan-iphone-21-galaxy-s27-lo-thong-tin-moi-20261213004443726.htm" target="_blank" rel="noopener">Dân Trí</a></em></p>',
    N'~/Content/ArticleImages/smartphone-gap-xu-huong-hay-to-mo-03.jpg', 2, @Author, 1, 0, 231, '2026-12-14T09:00:00');
  SET @Id = SCOPE_IDENTITY();
  INSERT INTO ArticleTags (ArticleId, TagId) SELECT @Id, TagId FROM Tags WHERE Slug IN ('android');
  INSERT INTO ArticleViewDaily (ArticleId, ViewDate, ViewCount, IsDemo)
    SELECT @Id, DATEADD(DAY, -v.d, CONVERT(date, GETDATE())), 12 + ((@Id * 17 + v.d * 11) % 57), 1
    FROM (VALUES (0),(1),(2),(3),(4),(5),(6)) v(d);
END

IF NOT EXISTS (SELECT 1 FROM Articles WHERE Slug = 'smartphone-toan-cau-giam-manh-quy-3')
BEGIN
  INSERT INTO Articles (Title, Slug, Summary, Content, ThumbnailUrl, CategoryId, AuthorId, Status, IsFeatured, ViewCount, CreatedAt)
  VALUES (N'Lượng smartphone xuất xưởng toàn cầu giảm 21,2% trong quý III', 'smartphone-toan-cau-giam-manh-quy-3', N'<p>IDC cho biết khủng hoảng chip nhớ đang đẩy chi phí linh kiện lên cao.</p>',
    N'<p>Trong quý III, toàn thị trường xuất xưởng 258,1 triệu máy, giảm 21,2% so với cùng kỳ.</p><p>Đây là mức giảm theo năm lớn nhất từng ghi nhận trong một quý.</p><p><em>Nguồn: <a href="https://dantri.com.vn/cong-nghe/diem-tuan-iphone-21-galaxy-s27-lo-thong-tin-moi-20261213004443726.htm" target="_blank" rel="noopener">Dân Trí</a></em></p>',
    N'~/Content/ArticleImages/smartphone-gap-xu-huong-hay-to-mo-01.jpg', 2, @Author, 1, 0, 164, '2026-12-15T09:00:00');
  SET @Id = SCOPE_IDENTITY();
  INSERT INTO ArticleTags (ArticleId, TagId) SELECT @Id, TagId FROM Tags WHERE Slug IN ('android', 'iphone', 'chip');
  INSERT INTO ArticleViewDaily (ArticleId, ViewDate, ViewCount, IsDemo)
    SELECT @Id, DATEADD(DAY, -v.d, CONVERT(date, GETDATE())), 12 + ((@Id * 17 + v.d * 11) % 57), 1
    FROM (VALUES (0),(1),(2),(3),(4),(5),(6)) v(d);
END

IF NOT EXISTS (SELECT 1 FROM Articles WHERE Slug = 'lenovo-dua-loat-laptop-ai-yoga-ve-viet-nam')
BEGIN
  INSERT INTO Articles (Title, Slug, Summary, Content, ThumbnailUrl, CategoryId, AuthorId, Status, IsFeatured, ViewCount, CreatedAt)
  VALUES (N'Lenovo đưa loạt laptop AI Yoga về Việt Nam', 'lenovo-dua-loat-laptop-ai-yoga-ve-viet-nam', N'<p>Dòng Yoga mới có các lựa chọn chip Intel, AMD và NVIDIA.</p>',
    N'<p>Lenovo công bố dải sản phẩm này ngày 10/12, gồm Yoga Pro 7i, Yoga Slim 7i và Yoga 7i 2-in-1 Aura Edition.</p><p>Các máy hướng đến tác vụ AI chạy trực tiếp trên thiết bị.</p><p><em>Nguồn: <a href="https://dantri.com.vn/cong-nghe/diem-tuan-iphone-21-galaxy-s27-lo-thong-tin-moi-20261213004443726.htm" target="_blank" rel="noopener">Dân Trí</a></em></p>',
    N'~/Content/ArticleImages/laptop-mong-nhe-chip-arm-pin-va-tuong-thich-02.jpg', 3, @Author, 1, 0, 142, '2026-12-12T09:00:00');
  SET @Id = SCOPE_IDENTITY();
  INSERT INTO ArticleTags (ArticleId, TagId) SELECT @Id, TagId FROM Tags WHERE Slug IN ('laptop', 'ai', 'chip');
  INSERT INTO ArticleViewDaily (ArticleId, ViewDate, ViewCount, IsDemo)
    SELECT @Id, DATEADD(DAY, -v.d, CONVERT(date, GETDATE())), 12 + ((@Id * 17 + v.d * 11) % 57), 1
    FROM (VALUES (0),(1),(2),(3),(4),(5),(6)) v(d);
END

IF NOT EXISTS (SELECT 1 FROM Articles WHERE Slug = 'apple-nang-cap-macbook-pro-va-imac-chip-m6')
BEGIN
  INSERT INTO Articles (Title, Slug, Summary, Content, ThumbnailUrl, CategoryId, AuthorId, Status, IsFeatured, ViewCount, CreatedAt)
  VALUES (N'Apple nâng cấp MacBook Pro 14 inch và iMac lên chip M6', 'apple-nang-cap-macbook-pro-va-imac-chip-m6', N'<p>Hai dòng máy đổi vi xử lý M6, giữ nguyên kiểu dáng.</p>',
    N'<p>Theo VnExpress, MacBook Pro 14 inch bản 2026 có thời lượng pin công bố 24 giờ.</p><p>Thiết kế và các lựa chọn màu sắc không thay đổi.</p><p><em>Nguồn: <a href="https://vnexpress.net/cong-nghe/thiet-bi" target="_blank" rel="noopener">VnExpress</a></em></p>',
    N'~/Content/ArticleImages/laptop-mong-nhe-chip-arm-pin-va-tuong-thich-01.jpg', 3, @Author, 1, 0, 298, '2026-12-18T09:00:00');
  SET @Id = SCOPE_IDENTITY();
  INSERT INTO ArticleTags (ArticleId, TagId) SELECT @Id, TagId FROM Tags WHERE Slug IN ('laptop', 'chip');
  INSERT INTO ArticleViewDaily (ArticleId, ViewDate, ViewCount, IsDemo)
    SELECT @Id, DATEADD(DAY, -v.d, CONVERT(date, GETDATE())), 12 + ((@Id * 17 + v.d * 11) % 57), 1
    FROM (VALUES (0),(1),(2),(3),(4),(5),(6)) v(d);
END

IF NOT EXISTS (SELECT 1 FROM Articles WHERE Slug = 'microsoft-ngan-chan-eviltokens')
BEGIN
  INSERT INTO Articles (Title, Slug, Summary, Content, ThumbnailUrl, CategoryId, AuthorId, Status, IsFeatured, ViewCount, CreatedAt)
  VALUES (N'Microsoft ngăn chặn chiến dịch lừa đảo EvilTokens dùng AI', 'microsoft-ngan-chan-eviltokens', N'<p>Vụ việc cho thấy tội phạm mạng đang dùng tác nhân AI để lừa đảo ở quy mô lớn.</p>',
    N'<p>Bản điểm tin ngày 19/12 dẫn Dân Trí cho biết Đơn vị Phòng chống Tội phạm Kỹ thuật số của Microsoft đã vào cuộc.</p><p>Người dùng nên bật xác thực hai lớp và không nhập mã đăng nhập theo yêu cầu lạ.</p><p><em>Nguồn: <a href="https://dev.to/vuhung16au/diem-tin-tri-tue-nhan-tao-mo-hinh-ngon-ngu-lon-llms-tai-viet-nam-19122026-5eb0" target="_blank" rel="noopener">DEV Community (tổng hợp)</a></em></p>',
    N'~/Content/ArticleImages/5-thoi-quen-bao-ve-tai-khoan-truc-tuyen-02.jpg', 4, @Author, 1, 0, 207, '2026-12-19T09:00:00');
  SET @Id = SCOPE_IDENTITY();
  INSERT INTO ArticleTags (ArticleId, TagId) SELECT @Id, TagId FROM Tags WHERE Slug IN ('bao-mat', 'ai');
  INSERT INTO ArticleViewDaily (ArticleId, ViewDate, ViewCount, IsDemo)
    SELECT @Id, DATEADD(DAY, -v.d, CONVERT(date, GETDATE())), 12 + ((@Id * 17 + v.d * 11) % 57), 1
    FROM (VALUES (0),(1),(2),(3),(4),(5),(6)) v(d);
END

IF NOT EXISTS (SELECT 1 FROM Articles WHERE Slug = 'nan-nhan-ransomware-tai-viet-nam-tang-gap-doi')
BEGIN
  INSERT INTO Articles (Title, Slug, Summary, Content, ThumbnailUrl, CategoryId, AuthorId, Status, IsFeatured, ViewCount, CreatedAt)
  VALUES (N'Cảnh báo: số nạn nhân ransomware tại Việt Nam tăng gấp đôi', 'nan-nhan-ransomware-tai-viet-nam-tang-gap-doi', N'<p>Chuyên gia Ngô Minh Hiếu cũng lưu ý nhiều công cụ AI bị lạm dụng trong năm 2026.</p>',
    N'<p>Theo Dân Trí (được dẫn trong bản điểm tin ngày 22/12), có 108 công cụ AI bị lạm dụng trong năm.</p><p>Nên sao lưu dữ liệu định kỳ ở nơi tách biệt và cẩn thận với tệp đính kèm.</p><p><em>Nguồn: <a href="https://dev.to/vuhung16au/diem-tin-tri-tue-nhan-tao-mo-hinh-ngon-ngu-lon-llms-tai-viet-nam-22122026-5jb" target="_blank" rel="noopener">DEV Community (tổng hợp)</a></em></p>',
    N'~/Content/ArticleImages/5-thoi-quen-bao-ve-tai-khoan-truc-tuyen-03.jpg', 4, @Author, 1, 0, 253, '2026-12-21T09:00:00');
  SET @Id = SCOPE_IDENTITY();
  INSERT INTO ArticleTags (ArticleId, TagId) SELECT @Id, TagId FROM Tags WHERE Slug IN ('bao-mat');
  INSERT INTO ArticleViewDaily (ArticleId, ViewDate, ViewCount, IsDemo)
    SELECT @Id, DATEADD(DAY, -v.d, CONVERT(date, GETDATE())), 12 + ((@Id * 17 + v.d * 11) % 57), 1
    FROM (VALUES (0),(1),(2),(3),(4),(5),(6)) v(d);
END

IF NOT EXISTS (SELECT 1 FROM Articles WHERE Slug = 'messenger-anh-tuc-thi-gay-kho-chiu')
BEGIN
  INSERT INTO Articles (Title, Slug, Summary, Content, ThumbnailUrl, CategoryId, AuthorId, Status, IsFeatured, ViewCount, CreatedAt)
  VALUES (N'Tính năng ảnh tức thì trên Messenger khiến người dùng phàn nàn', 'messenger-anh-tuc-thi-gay-kho-chiu', N'<p>Một số người thấy ảnh của người lạ và lo ngại về quyền riêng tư.</p>',
    N'<p>Tính năng cho phép chụp và chia sẻ ảnh ngay với bạn bè, khá giống ứng dụng Locket.</p><p>Nhiều người cũng phản ánh hay bấm nhầm vào biểu tượng của tính năng này.</p><p><em>Nguồn: <a href="https://dantri.com.vn/cong-nghe/diem-tuan-iphone-21-galaxy-s27-lo-thong-tin-moi-20261213004443726.htm" target="_blank" rel="noopener">Dân Trí</a></em></p>',
    N'~/Content/ArticleImages/lap-trinh-vien-nen-hoc-gi-trong-nam-toi-02.jpg', 5, @Author, 1, 0, 176, '2026-12-13T09:00:00');
  SET @Id = SCOPE_IDENTITY();
  INSERT INTO ArticleTags (ArticleId, TagId) SELECT @Id, TagId FROM Tags WHERE Slug IN ('android', 'bao-mat');
  INSERT INTO ArticleViewDaily (ArticleId, ViewDate, ViewCount, IsDemo)
    SELECT @Id, DATEADD(DAY, -v.d, CONVERT(date, GETDATE())), 12 + ((@Id * 17 + v.d * 11) % 57), 1
    FROM (VALUES (0),(1),(2),(3),(4),(5),(6)) v(d);
END

IF NOT EXISTS (SELECT 1 FROM Articles WHERE Slug = 'anh-yeu-cau-whatsapp-mo-cua-cho-tro-ly-ai')
BEGIN
  INSERT INTO Articles (Title, Slug, Summary, Content, ThumbnailUrl, CategoryId, AuthorId, Status, IsFeatured, ViewCount, CreatedAt)
  VALUES (N'Anh buộc WhatsApp mở cửa cho trợ lý AI của hãng khác', 'anh-yeu-cau-whatsapp-mo-cua-cho-tro-ly-ai', N'<p>Cơ quan cạnh tranh Anh yêu cầu WhatsApp cho phép trợ lý AI bên ngoài hoạt động.</p>',
    N'<p>Thông tin nằm trong bản tổng hợp tin AI tuần 14–20/12.</p><p>Quyết định này liên quan đến việc giữ cạnh tranh giữa các trợ lý AI.</p><p><em>Nguồn: <a href="https://dung.vn/tin-tuc-ai-tuan-14-20-12-2026/" target="_blank" rel="noopener">dung.vn (tổng hợp)</a></em></p>',
    N'~/Content/ArticleImages/lap-trinh-vien-nen-hoc-gi-trong-nam-toi-01.jpg', 5, @Author, 1, 0, 119, '2026-12-20T09:00:00');
  SET @Id = SCOPE_IDENTITY();
  INSERT INTO ArticleTags (ArticleId, TagId) SELECT @Id, TagId FROM Tags WHERE Slug IN ('ai');
  INSERT INTO ArticleViewDaily (ArticleId, ViewDate, ViewCount, IsDemo)
    SELECT @Id, DATEADD(DAY, -v.d, CONVERT(date, GETDATE())), 12 + ((@Id * 17 + v.d * 11) % 57), 1
    FROM (VALUES (0),(1),(2),(3),(4),(5),(6)) v(d);
END

IF NOT EXISTS (SELECT 1 FROM Articles WHERE Slug = 'bioshock-legacy-len-xbox-game-pass')
BEGIN
  INSERT INTO Articles (Title, Slug, Summary, Content, ThumbnailUrl, CategoryId, AuthorId, Status, IsFeatured, ViewCount, CreatedAt)
  VALUES (N'Ba game BioShock bản Legacy lên Xbox Game Pass', 'bioshock-legacy-len-xbox-game-pass', N'<p>Bộ BioShock Legacy Collection có mặt trên Game Pass kèm nhiều nâng cấp.</p>',
    N'<p>Theo Pure Xbox, cả ba trò chơi đã được thêm vào thư viện.</p><p>Đây là dịp để người chơi mới trải nghiệm lại loạt game này.</p><p><em>Nguồn: <a href="https://www.purexbox.com/news/2026/12" target="_blank" rel="noopener">Pure Xbox</a></em></p>',
    N'~/Content/ArticleImages/cau-hinh-choi-game-2k-ngan-sach-vua-phai-02.jpg', 6, @Author, 1, 0, 187, '2026-12-10T09:00:00');
  SET @Id = SCOPE_IDENTITY();
  INSERT INTO ArticleTags (ArticleId, TagId) SELECT @Id, TagId FROM Tags WHERE Slug IN ('game');
  INSERT INTO ArticleViewDaily (ArticleId, ViewDate, ViewCount, IsDemo)
    SELECT @Id, DATEADD(DAY, -v.d, CONVERT(date, GETDATE())), 12 + ((@Id * 17 + v.d * 11) % 57), 1
    FROM (VALUES (0),(1),(2),(3),(4),(5),(6)) v(d);
END

IF NOT EXISTS (SELECT 1 FROM Articles WHERE Slug = 'monster-hunter-wilds-va-rayman-thang-12')
BEGIN
  INSERT INTO Articles (Title, Slug, Summary, Content, ThumbnailUrl, CategoryId, AuthorId, Status, IsFeatured, ViewCount, CreatedAt)
  VALUES (N'Tháng 12: Monster Hunter Wilds lên Switch 2, Rayman trở lại', 'monster-hunter-wilds-va-rayman-thang-12', N'<p>Hai cái tên đáng chú ý cho mùa nghỉ lễ cuối năm.</p>',
    N'<p>Monster Hunter Wilds có trên Nintendo Switch 2 từ ngày 4/12.</p><p>Rayman Legends Retold, bản làm lại của Ubisoft, phát hành từ ngày 3/12 trên PC, PS5, Xbox Series và Switch 2.</p><p><em>Nguồn: <a href="https://www.sortiraparis.com/en/what-to-do-in-paris/gaming/articles/237083-video-game-releases-in-december-2026-what-to-play-on-pc-and-consoles-over-the-holidays" target="_blank" rel="noopener">Sortiraparis</a></em></p>',
    N'~/Content/ArticleImages/cau-hinh-choi-game-2k-ngan-sach-vua-phai-03.jpg', 6, @Author, 1, 0, 224, '2026-12-04T09:00:00');
  SET @Id = SCOPE_IDENTITY();
  INSERT INTO ArticleTags (ArticleId, TagId) SELECT @Id, TagId FROM Tags WHERE Slug IN ('game');
  INSERT INTO ArticleViewDaily (ArticleId, ViewDate, ViewCount, IsDemo)
    SELECT @Id, DATEADD(DAY, -v.d, CONVERT(date, GETDATE())), 12 + ((@Id * 17 + v.d * 11) % 57), 1
    FROM (VALUES (0),(1),(2),(3),(4),(5),(6)) v(d);
END
GO
SELECT COUNT(*) AS SoBaiDaDang FROM Articles WHERE Status = 1;
GO
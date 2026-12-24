/* =====================================================================
   TechNews - CSDL web tin tuc cong nghe (SQL Server / LocalDB)
   Chay trong SSMS hoac Visual Studio (SQL Server Object Explorer).
   Chuoi ket noi mau (LocalDB):
   Server=(localdb)\MSSQLLocalDB;Database=TechNews;Trusted_Connection=True;
   editor1 / Editor@123,admin / Admin@123, user1 và user2 / User@123.
   ===================================================================== */

USE master;
GO
IF DB_ID(N'TechNews') IS NOT NULL
BEGIN
    ALTER DATABASE TechNews SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE TechNews;
END
GO
CREATE DATABASE TechNews;
GO
USE TechNews;
GO

/* ---------------------------------------------------------------------
   1. Roles - vai tro (1 = Admin, 2 = Editor, 3 = User)
   --------------------------------------------------------------------- */
CREATE TABLE Roles (
    RoleId      INT IDENTITY(1,1) CONSTRAINT PK_Roles PRIMARY KEY,
    RoleName    NVARCHAR(50)  NOT NULL CONSTRAINT UQ_Roles_Name UNIQUE,
    Description NVARCHAR(200) NULL
);
GO

/* ---------------------------------------------------------------------
   2. Users - nguoi dung
   --------------------------------------------------------------------- */
CREATE TABLE Users (
    UserId       INT IDENTITY(1,1) CONSTRAINT PK_Users PRIMARY KEY,
    Username     VARCHAR(50)   NOT NULL CONSTRAINT UQ_Users_Username UNIQUE,
    Email        VARCHAR(100)  NOT NULL CONSTRAINT UQ_Users_Email UNIQUE,
    FullName     NVARCHAR(100) NOT NULL,
    PasswordHash VARCHAR(64)   NOT NULL,
    Salt         VARCHAR(32)   NOT NULL,
    AvatarUrl    NVARCHAR(500) NULL,
    RoleId       INT           NOT NULL CONSTRAINT DF_Users_Role DEFAULT 3,
    IsActive     BIT           NOT NULL CONSTRAINT DF_Users_Active DEFAULT 1,
    CreatedAt    DATETIME      NOT NULL CONSTRAINT DF_Users_Created DEFAULT GETDATE(),
    CONSTRAINT FK_Users_Roles FOREIGN KEY (RoleId) REFERENCES Roles(RoleId),
    CONSTRAINT CK_Users_Email CHECK (Email LIKE '%_@_%._%')
);
GO

/* ---------------------------------------------------------------------
   3. Categories - chuyen muc
   --------------------------------------------------------------------- */
CREATE TABLE Categories (
    CategoryId   INT IDENTITY(1,1) CONSTRAINT PK_Categories PRIMARY KEY,
    CategoryName NVARCHAR(100) NOT NULL CONSTRAINT UQ_Categories_Name UNIQUE,
    Slug         VARCHAR(120)  NOT NULL CONSTRAINT UQ_Categories_Slug UNIQUE,
    Description  NVARCHAR(300) NULL,
    SortOrder    INT           NOT NULL CONSTRAINT DF_Categories_Sort DEFAULT 0,
    IsActive     BIT           NOT NULL CONSTRAINT DF_Categories_Active DEFAULT 1
);
GO

/* ---------------------------------------------------------------------
   4. Articles - bai viet
   --------------------------------------------------------------------- */
CREATE TABLE Articles (
    ArticleId    INT IDENTITY(1,1) CONSTRAINT PK_Articles PRIMARY KEY,
    Title        NVARCHAR(250)  NOT NULL,
    Slug         VARCHAR(280)   NOT NULL CONSTRAINT UQ_Articles_Slug UNIQUE,
    Summary      NVARCHAR(MAX)  NULL,
    Content      NVARCHAR(MAX)  NOT NULL,
    ThumbnailUrl NVARCHAR(500)  NULL,
    CategoryId   INT            NOT NULL,
    AuthorId     INT            NOT NULL,
    Status       TINYINT        NOT NULL CONSTRAINT DF_Articles_Status DEFAULT 1,
    IsFeatured   BIT            NOT NULL CONSTRAINT DF_Articles_Featured DEFAULT 0,
    ViewCount    INT            NOT NULL CONSTRAINT DF_Articles_Views DEFAULT 0,
    CreatedAt    DATETIME       NOT NULL CONSTRAINT DF_Articles_Created DEFAULT GETDATE(),
    UpdatedAt    DATETIME       NULL,
    CONSTRAINT FK_Articles_Categories FOREIGN KEY (CategoryId) REFERENCES Categories(CategoryId),
    CONSTRAINT FK_Articles_Users      FOREIGN KEY (AuthorId)   REFERENCES Users(UserId),
    CONSTRAINT CK_Articles_Status CHECK (Status IN (0, 1)),
    CONSTRAINT CK_Articles_Views  CHECK (ViewCount >= 0)
);
GO
CREATE INDEX IX_Articles_Category ON Articles(CategoryId);
CREATE INDEX IX_Articles_Created  ON Articles(CreatedAt DESC);
GO

/* ---------------------------------------------------------------------
   5. ArticleViewDaily - luot xem bai viet theo ngay
   --------------------------------------------------------------------- */
CREATE TABLE ArticleViewDaily
(
    ArticleId INT NOT NULL,
    ViewDate DATE NOT NULL,
    ViewCount INT NOT NULL,
    IsDemo BIT NOT NULL CONSTRAINT DF_ArticleViewDaily_IsDemo DEFAULT (0),
    CONSTRAINT PK_ArticleViewDaily PRIMARY KEY (ArticleId, ViewDate, IsDemo),
    CONSTRAINT FK_ArticleViewDaily_Articles
        FOREIGN KEY (ArticleId) REFERENCES Articles(ArticleId)
        ON DELETE CASCADE,
    CONSTRAINT CK_ArticleViewDaily_ViewCount CHECK (ViewCount >= 0)
);
GO
CREATE INDEX IX_ArticleViewDaily_ViewDate ON ArticleViewDaily(ViewDate);
GO

/* ---------------------------------------------------------------------
   6. Tags
   --------------------------------------------------------------------- */
CREATE TABLE Tags (
    TagId   INT IDENTITY(1,1) CONSTRAINT PK_Tags PRIMARY KEY,
    TagName NVARCHAR(50) NOT NULL CONSTRAINT UQ_Tags_Name UNIQUE,
    Slug    VARCHAR(60)  NOT NULL CONSTRAINT UQ_Tags_Slug UNIQUE
);
GO

/* ---------------------------------------------------------------------
   7. ArticleTags
   --------------------------------------------------------------------- */
CREATE TABLE ArticleTags (
    ArticleId INT NOT NULL,
    TagId     INT NOT NULL,
    CONSTRAINT PK_ArticleTags PRIMARY KEY (ArticleId, TagId),
    CONSTRAINT FK_ArticleTags_Articles FOREIGN KEY (ArticleId) REFERENCES Articles(ArticleId) ON DELETE CASCADE,
    CONSTRAINT FK_ArticleTags_Tags     FOREIGN KEY (TagId)     REFERENCES Tags(TagId)         ON DELETE CASCADE
);
GO

/* ---------------------------------------------------------------------
   8. Comments
   --------------------------------------------------------------------- */
CREATE TABLE Comments (
    CommentId INT IDENTITY(1,1) CONSTRAINT PK_Comments PRIMARY KEY,
    ArticleId INT           NOT NULL,
    UserId    INT           NOT NULL,
    Content   NVARCHAR(1000) NOT NULL,
    IsHidden  BIT           NOT NULL CONSTRAINT DF_Comments_Hidden DEFAULT 0,
    CreatedAt DATETIME      NOT NULL CONSTRAINT DF_Comments_Created DEFAULT GETDATE(),
    CONSTRAINT FK_Comments_Articles FOREIGN KEY (ArticleId) REFERENCES Articles(ArticleId) ON DELETE CASCADE,
    CONSTRAINT FK_Comments_Users    FOREIGN KEY (UserId)    REFERENCES Users(UserId),
    CONSTRAINT CK_Comments_Content CHECK (LEN(LTRIM(RTRIM(Content))) > 0)
);
GO
CREATE INDEX IX_Comments_Article ON Comments(ArticleId);
GO

/* ---------------------------------------------------------------------
   9. Bookmarks
   --------------------------------------------------------------------- */
CREATE TABLE Bookmarks (
    UserId    INT      NOT NULL,
    ArticleId INT      NOT NULL,
    SavedAt   DATETIME NOT NULL CONSTRAINT DF_Bookmarks_Saved DEFAULT GETDATE(),
    CONSTRAINT PK_Bookmarks PRIMARY KEY (UserId, ArticleId),
    CONSTRAINT FK_Bookmarks_Users    FOREIGN KEY (UserId)    REFERENCES Users(UserId) ON DELETE CASCADE,
    CONSTRAINT FK_Bookmarks_Articles FOREIGN KEY (ArticleId) REFERENCES Articles(ArticleId) ON DELETE CASCADE
);
GO

/* ---------------------------------------------------------------------
   10. Banners
   --------------------------------------------------------------------- */
CREATE TABLE Banners (
    BannerId  INT IDENTITY(1,1) CONSTRAINT PK_Banners PRIMARY KEY,
    Title     NVARCHAR(150) NOT NULL,
    ImageUrl  NVARCHAR(500) NOT NULL,
    LinkUrl   NVARCHAR(500) NULL,
    SortOrder INT           NOT NULL CONSTRAINT DF_Banners_Sort DEFAULT 0,
    IsActive  BIT           NOT NULL CONSTRAINT DF_Banners_Active DEFAULT 1
);
GO

/* ---------------------------------------------------------------------
   11. Settings
   --------------------------------------------------------------------- */
CREATE TABLE Settings (
    SettingKey   VARCHAR(50)    NOT NULL CONSTRAINT PK_Settings PRIMARY KEY,
    SettingValue NVARCHAR(500)  NULL,
    Description  NVARCHAR(200)  NULL
);
GO

/* =====================================================================
   CHÈN DỮ LIỆU BAN ĐẦU
   ===================================================================== */

INSERT INTO Roles (RoleName, Description) VALUES
(N'Admin',  N'Quản trị toàn bộ hệ thống: người dùng, cấu hình, banner, bài viết'),
(N'Editor', N'Biên tập viên: quản lý bài viết, chuyên mục, tag, duyệt bình luận'),
(N'User',   N'Người dùng thường: đọc, bình luận, lưu bài');
GO

INSERT INTO Users (Username, Email, FullName, PasswordHash, Salt, AvatarUrl, RoleId) VALUES
('admin', 'admin@technews.local', N'Quản trị viên',
    CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', 'aD9kT2xQ' + 'Admin@123'), 2), 'aD9kT2xQ',
    N'https://i.pravatar.cc/150?img=12', 1),
('user1', 'user1@technews.local', N'Nguyễn Văn An',
    CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', 'pL3mZ8vR' + 'User@123'), 2), 'pL3mZ8vR',
    N'https://i.pravatar.cc/150?img=32', 3),
('user2', 'user2@technews.local', N'Trần Thu Hà',
    CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', 'qW7nC4yB' + 'User@123'), 2), 'qW7nC4yB',
    N'https://i.pravatar.cc/150?img=47', 3),
('editor1', 'editor1@technews.local', N'Lê Minh Quân',
    CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', 'eT5hJ1sK' + 'Editor@123'), 2), 'eT5hJ1sK',
    N'https://i.pravatar.cc/150?img=15', 2);
GO

INSERT INTO Categories (CategoryName, Slug, Description, SortOrder) VALUES
(N'Trí tuệ nhân tạo', 'tri-tue-nhan-tao', N'AI, machine learning, chatbot',        1),
(N'Điện thoại',       'dien-thoai',       N'Smartphone và phụ kiện',               2),
(N'Máy tính',         'may-tinh',         N'Laptop, PC, linh kiện',                3),
(N'Bảo mật',          'bao-mat',          N'An ninh mạng, quyền riêng tư',         4),
(N'Phần mềm',         'phan-mem',         N'Ứng dụng, hệ điều hành, lập trình',    5),
(N'Game',             'game',             N'Tin tức game và thiết bị chơi game',   6);
GO

INSERT INTO Tags (TagName, Slug) VALUES
(N'AI',        'ai'),
(N'ChatGPT',   'chatgpt'),
(N'iPhone',    'iphone'),
(N'Android',   'android'),
(N'Laptop',    'laptop'),
(N'Bảo mật',   'bao-mat'),
(N'Windows',   'windows'),
(N'Lập trình', 'lap-trinh'),
(N'Chip',      'chip'),
(N'Game',      'game');
GO

-- Chèn dữ liệu Articles ban đầu (để các câu lệnh UPDATE bên dưới có cái để sửa đổi/cập nhật chi tiết HTML)
INSERT INTO Articles (Title, Slug, Summary, Content, ThumbnailUrl, CategoryId, AuthorId, Status, IsFeatured, ViewCount, CreatedAt) VALUES
(N'AI tạo sinh đang thay đổi cách chúng ta làm việc', 'ai-tao-sinh-thay-doi-cach-lam-viec', N'Dang cap nhat', N'Dang cap nhat', N'https://picsum.photos/seed/ai1/800/450', 1, 1, 1, 1, 320, DATEADD(DAY, -1, GETDATE())),
(N'Smartphone gập: xu hướng hay chỉ là sự tò mò?', 'smartphone-gap-xu-huong-hay-to-mo', N'Dang cap nhat', N'Dang cap nhat', N'https://picsum.photos/seed/phone1/800/450', 2, 1, 1, 1, 210, DATEADD(DAY, -2, GETDATE())),
(N'Laptop mỏng nhẹ chip ARM: pin trâu có đủ thuyết phục?', 'laptop-mong-nhe-chip-arm', N'Dang cap nhat', N'Dang cap nhat', N'https://picsum.photos/seed/laptop1/800/450', 3, 4, 1, 0, 145, DATEADD(DAY, -3, GETDATE())),
(N'5 thói quen đơn giản để bảo vệ tài khoản trực tuyến', '5-thoi-quen-bao-ve-tai-khoan', N'Dang cap nhat', N'Dang cap nhat', N'https://picsum.photos/seed/sec1/800/450', 4, 1, 1, 0, 98, DATEADD(DAY, -4, GETDATE())),
(N'Lập trình viên nên học gì trong năm tới?', 'lap-trinh-vien-nen-hoc-gi', N'Dang cap nhat', N'Dang cap nhat', N'https://picsum.photos/seed/code1/800/450', 5, 1, 1, 1, 260, DATEADD(DAY, -5, GETDATE())),
(N'Cấu hình chơi game 2K mượt với ngân sách vừa phải', 'cau-hinh-choi-game-2k', N'Dang cap nhat', N'Dang cap nhat', N'https://picsum.photos/seed/game1/800/450', 6, 4, 1, 0, 75, DATEADD(DAY, -6, GETDATE())),
(N'Windows cập nhật mới: những thay đổi đáng chú ý', 'windows-cap-nhat-moi', N'Dang cap nhat', N'Dang cap nhat', N'https://picsum.photos/seed/win1/800/450', 5, 1, 1, 0, 60, DATEADD(DAY, -7, GETDATE())),
(N'Bài viết nháp: đánh giá chip mới', 'bai-nhap-danh-gia-chip-moi', N'<p>Bản nháp, chưa công khai.</p>', N'<p>Nội dung đang soạn.</p>', NULL, 3, 1, 0, 0, 0, GETDATE());
GO

/* =====================================================================
   CẬP NHẬT NỘI DUNG CHI TIẾT + ẢNH CHO 7 BÀI VIẾT
   Nội dung được lấy từ ContentPack/Articles; ảnh nằm trong Content/ArticleImages.
   ===================================================================== */
SET XACT_ABORT ON;
BEGIN TRANSACTION;
BEGIN TRY

    UPDATE dbo.Articles
       SET Summary = N'AI tạo sinh đang chuyển từ công cụ thử nghiệm thành trợ lý trong nhiều quy trình làm việc. Giá trị lớn nhất không nằm ở việc thay con người, mà ở khả năng rút ngắn những bước lặp lại — miễn là đầu ra được kiểm chứng và dữ liệu được sử dụng đúng cách.',
           Content = N'<p>Chỉ trong vài năm, AI tạo sinh đã đi từ những màn trình diễn gây tò mò sang các công cụ có mặt trong trình soạn thảo văn bản, phần mềm thiết kế, môi trường lập trình và nền tảng cộng tác. Người dùng có thể yêu cầu hệ thống tóm tắt tài liệu, gợi ý cấu trúc bài viết, giải thích đoạn mã hoặc chuyển một bảng dữ liệu thành nhận xét dễ hiểu. Nhưng câu hỏi quan trọng không còn là AI làm được gì trong một lần thử, mà là nó giúp công việc hằng ngày tốt hơn đến đâu.</p>
<figure class="article-figure article-figure--wide"><img src="Content/ArticleImages/ai-tao-sinh-01.jpg" alt="AI trong quy trình làm việc" loading="lazy" /><figcaption><span class="figure-index">Ảnh 1</span>AI có thể hỗ trợ nhiều công đoạn, từ soạn thảo đến phân tích dữ liệu.</figcaption></figure>

<p>Để trả lời, cần nhìn AI như một lớp hỗ trợ trong quy trình, thay vì một người làm thay toàn bộ nhiệm vụ. Công cụ có thể tạo bản nháp rất nhanh, nhưng con người vẫn phải xác định mục tiêu, cung cấp ngữ cảnh, kiểm tra kết quả và chịu trách nhiệm với quyết định cuối cùng.</p>
<h2>AI tạo sinh hoạt động theo cách nào?</h2>
<p>Các mô hình tạo sinh học những quy luật trong lượng dữ liệu lớn để dự đoán phần tiếp theo của văn bản, hình ảnh, âm thanh hoặc mã. Khi nhận yêu cầu, mô hình tạo ra câu trả lời phù hợp với mẫu đã học và ngữ cảnh được cung cấp. Điều này khiến chúng linh hoạt: cùng một công cụ có thể viết dàn ý, giải thích khái niệm, chuyển giọng văn hoặc đề xuất cách xử lý một vấn đề.</p>
<p>Tuy nhiên, mô hình không tự động biết câu trả lời nào đúng trong thế giới thực. Một câu trả lời trôi chảy vẫn có thể chứa con số sai, nguồn không tồn tại hoặc kết luận thiếu điều kiện. NIST gọi nhóm rủi ro này là hiện tượng tạo thông tin sai nhưng được trình bày với vẻ chắc chắn. Vì vậy, độ mượt của câu chữ không thể thay cho việc kiểm chứng.</p>
<h2>Những công việc AI hỗ trợ tốt</h2>
<ul><li><strong>Tổng hợp thông tin:</strong> rút ý chính từ tài liệu dài, nhóm các chủ đề lặp lại và tạo bản tóm tắt ban đầu.</li><li><strong>Soạn thảo:</strong> lập dàn ý, viết bản nháp, điều chỉnh cách diễn đạt hoặc tạo nhiều phương án tiêu đề.</li><li><strong>Lập trình:</strong> giải thích đoạn mã, gợi ý kiểm thử, tạo ví dụ và hỗ trợ tìm lỗi — nhưng mã sinh ra vẫn cần được đọc, chạy thử và rà soát bảo mật.</li><li><strong>Phân tích dữ liệu:</strong> gợi ý câu hỏi, mô tả xu hướng hoặc hỗ trợ viết truy vấn; kết quả phải được đối chiếu với dữ liệu gốc.</li></ul>
<p>Ở các tác vụ có quy tắc rõ, đầu vào được kiểm soát và kết quả dễ kiểm tra, AI thường phát huy hiệu quả tốt hơn. Ngược lại, các quyết định liên quan đến pháp lý, tài chính, sức khỏe, tuyển dụng hoặc quyền lợi cá nhân cần mức giám sát cao hơn.</p>
<figure class="article-figure article-figure--wide"><img src="Content/ArticleImages/ai-tao-sinh-02.jpg" alt="Một trợ lý cho nhiều tác vụ" loading="lazy" /><figcaption><span class="figure-index">Ảnh 2</span>Các nhóm công cụ tạo sinh thường hỗ trợ văn bản, mã nguồn, hình ảnh và dữ liệu.</figcaption></figure>

<h2>Điều gì vẫn cần con người?</h2>
<p>Con người hiểu bối cảnh tổ chức, mục tiêu kinh doanh, ưu tiên của khách hàng và những ngoại lệ không xuất hiện trong dữ liệu. AI có thể đề xuất một câu trả lời hợp lý về mặt ngôn ngữ nhưng bỏ sót điều kiện quan trọng. Nó cũng có thể phản ánh thiên lệch trong dữ liệu hoặc tạo ra nội dung không phù hợp với đối tượng sử dụng.</p>
<p>Vì thế, nên chia quy trình thành ba phần: con người xác định vấn đề và giới hạn; AI hỗ trợ tạo hoặc xử lý bản nháp; con người kiểm tra, chỉnh sửa và phê duyệt. Với công việc lặp lại, có thể tự động hóa thêm từng bước, nhưng cần lưu dấu nguồn dữ liệu, quyền truy cập và người chịu trách nhiệm.</p>
<h2>Cách sử dụng AI an toàn trong công việc</h2>
<ol><li>Không đưa mật khẩu, dữ liệu khách hàng, hồ sơ nhân sự hoặc tài liệu nội bộ nhạy cảm vào công cụ chưa được tổ chức cho phép.</li><li>Yêu cầu AI chỉ rõ giả định, phần chưa chắc chắn và nguồn cần kiểm tra.</li><li>Đối chiếu tên riêng, số liệu, ngày tháng, trích dẫn và đoạn mã trước khi sử dụng.</li><li>Không để AI tự phê duyệt quyết định có tác động lớn đến con người.</li><li>Đo hiệu quả bằng thời gian tiết kiệm, tỷ lệ lỗi và chất lượng đầu ra — không chỉ bằng số lượng nội dung được tạo.</li></ol>
<blockquote>AI hữu ích nhất khi nó giúp con người làm việc tốt hơn, chứ không phải khi chúng ta ngừng kiểm tra những gì nó tạo ra.</blockquote>

<figure class="article-figure article-figure--wide"><img src="Content/ArticleImages/ai-tao-sinh-03.jpg" alt="Con người vẫn cần kiểm chứng" loading="lazy" /><figcaption><span class="figure-index">Ảnh 3</span>Đầu ra cần được rà soát về độ chính xác, quyền riêng tư và bản quyền.</figcaption></figure>
<h2>Kết luận</h2>
<p>AI tạo sinh đang thay đổi cách tổ chức công việc, nhưng lợi ích không tự xuất hiện chỉ vì một nhóm cài thêm công cụ mới. Cần chọn đúng tác vụ, thiết lập quy tắc dữ liệu, đào tạo người dùng và giữ bước kiểm chứng. Khi được đặt đúng vai trò, AI có thể giảm việc lặp lại để con người dành nhiều thời gian hơn cho tư duy, sáng tạo và quyết định.</p>
<h2>Nguồn tham khảo</h2>
<ul><li><a href="https://www.nist.gov/publications/artificial-intelligence-risk-management-framework-generative-artificial-intelligence" target="_blank" rel="noopener noreferrer">NIST — Artificial Intelligence Risk Management Framework: Generative AI Profile</a></li><li><a href="https://support.microsoft.com/en-gb/microsoft-365-copilot/validate-copilot-output" target="_blank" rel="noopener noreferrer">Microsoft Support — Validate Copilot output before you act on it</a></li></ul>',
           ThumbnailUrl = N'~/Content/ArticleImages/ai-tao-sinh-01.jpg',
           UpdatedAt = GETDATE()
     WHERE Title = N'AI tạo sinh đang thay đổi cách chúng ta làm việc';
    IF @@ROWCOUNT <> 1
        THROW 51011, N'Không tìm thấy đúng một bài viết: AI tạo sinh đang thay đổi cách chúng ta làm việc', 1;

    UPDATE dbo.Articles
       SET Summary = N'Điện thoại gập mang lại màn hình lớn trong thân máy nhỏ gọn, nhưng bản lề, màn hình dẻo, độ bền và chi phí sửa chữa vẫn là những đánh đổi cần cân nhắc. Thiết kế này phù hợp với một số nhu cầu cụ thể, không phải lựa chọn tốt nhất cho tất cả mọi người.',
           Content = N'<p>Điện thoại gập từng được xem như một màn trình diễn công nghệ: thiết bị có thể mở ra thành màn hình lớn hơn nhưng vẫn nằm gọn trong túi. Sau nhiều thế hệ, kiểu dáng này đã thực tế hơn, phần mềm hỗ trợ đa nhiệm tốt hơn và lựa chọn sản phẩm cũng đa dạng hơn. Dù vậy, câu hỏi “có nên mua hay không” vẫn phụ thuộc vào nhu cầu sử dụng, chứ không chỉ vào cảm giác mới lạ.</p>
<figure class="article-figure article-figure--wide"><img src="Content/ArticleImages/smartphone-gap-xu-huong-hay-to-mo-01.jpg" alt="Hai kiểu thiết kế phổ biến" loading="lazy" /><figcaption><span class="figure-index">Ảnh 1</span>Thiết kế vỏ sò ưu tiên nhỏ gọn; thiết kế dạng quyển sách ưu tiên không gian hiển thị.</figcaption></figure>

<h2>Hai kiểu gập, hai cách sử dụng</h2>
<p>Thiết kế gập vỏ sò thường ưu tiên sự nhỏ gọn. Khi mở ra, người dùng có một màn hình có kích thước gần điện thoại thông thường; khi gập lại, thiết bị ngắn hơn và dễ cất giữ. Kiểu này phù hợp với người thích máy nhỏ, muốn xem thông báo nhanh trên màn hình ngoài và không cần không gian làm việc quá lớn.</p>
<p>Thiết kế gập dạng quyển sách hướng đến màn hình trong rộng hơn. Khi mở máy, không gian hiển thị gần một máy tính bảng mini, hữu ích cho đọc tài liệu, chia đôi màn hình, xem bản đồ hoặc làm việc với nhiều cửa sổ. Đổi lại, máy thường lớn và nặng hơn, giá cao hơn và không phải ứng dụng nào cũng tận dụng tốt tỷ lệ màn hình mới.</p>
<h2>Bản lề và màn hình là hai điểm phải xem kỹ</h2>
<p>Điểm khác biệt lớn nhất so với điện thoại thanh truyền thống là thiết bị có bộ phận chuyển động và màn hình phải uốn cong lặp lại. Bản lề cần giữ được độ ổn định, hạn chế bụi lọt vào và tạo cảm giác mở đóng nhất quán. Màn hình dẻo lại phải cân bằng giữa khả năng uốn, độ sáng, lớp bảo vệ và cảm giác chạm.</p>
<figure class="article-figure article-figure--wide"><img src="Content/ArticleImages/smartphone-gap-xu-huong-hay-to-mo-02.jpg" alt="Bản lề và màn hình gập" loading="lazy" /><figcaption><span class="figure-index">Ảnh 2</span>Cụm bản lề và lớp màn hình dẻo là những thành phần cần được kiểm tra kỹ.</figcaption></figure>

<p>Nếp gấp ở giữa màn hình có thể nhìn thấy hoặc cảm nhận khi vuốt, tùy thiết kế và góc ánh sáng. Đây không nhất thiết là lỗi, nhưng người mua nên trực tiếp thử máy dưới nhiều điều kiện. Cũng cần xem chính sách bảo hành đối với màn hình trong, bản lề và hư hỏng do va đập; chi phí thay màn hình gập có thể cao hơn nhiều so với màn hình điện thoại thông thường.</p>
<h2>Đừng chỉ nhìn vào độ mỏng và cấu hình</h2>
<p>Một mẫu máy có chip mạnh vẫn có thể không phù hợp nếu pin không đáp ứng một ngày sử dụng hoặc camera kém hơn lựa chọn cùng tầm giá. Hãy kiểm tra thời lượng pin thực tế, chất lượng camera chính và camera phụ, độ sáng ngoài trời, khả năng chống nước/bụi theo chuẩn công bố, loa, rung và nhiệt độ khi chạy tác vụ nặng.</p>
<p>Phần mềm quan trọng không kém phần cứng. Ứng dụng có tự điều chỉnh khi gập mở không? Nội dung có bị cắt ở màn hình ngoài? Chế độ chia đôi màn hình có hữu ích với ứng dụng bạn dùng mỗi ngày? Nếu công việc chủ yếu là nhắn tin, mạng xã hội và chụp ảnh nhanh, lợi ích của màn hình lớn có thể không đủ bù cho giá thành.</p>
<h2>Ai nên cân nhắc điện thoại gập?</h2>
<ul><li><strong>Người thường đọc tài liệu và đa nhiệm:</strong> kiểu gập quyển sách có thể đem lại giá trị rõ ràng nếu ứng dụng hỗ trợ tốt.</li><li><strong>Người thích thiết bị nhỏ gọn:</strong> kiểu gập vỏ sò giúp giảm chiều dài khi bỏ túi.</li><li><strong>Người ưu tiên độ bền, camera và giá trị sử dụng:</strong> điện thoại thanh truyền thống vẫn thường là lựa chọn dễ dự đoán hơn.</li></ul>
<p>Trước khi mua, hãy cầm thử máy, mở đóng nhiều lần tại cửa hàng, kiểm tra nếp gấp, bản lề và chính sách sửa chữa. Đọc đánh giá dài hạn và tìm hiểu giá linh kiện quan trọng hơn việc chỉ xem thông số trong ngày ra mắt.</p>

<figure class="article-figure article-figure--wide"><img src="Content/ArticleImages/smartphone-gap-xu-huong-hay-to-mo-03.jpg" alt="Không gian đa nhiệm" loading="lazy" /><figcaption><span class="figure-index">Ảnh 3</span>Màn hình lớn có thể hữu ích khi đọc tài liệu hoặc sử dụng nhiều ứng dụng cùng lúc.</figcaption></figure>
<h2>Kết luận</h2>
<p>Điện thoại gập không còn đơn thuần là sự tò mò, nhưng cũng chưa phải lựa chọn mặc định cho mọi người. Nó đáng mua khi màn hình lớn hoặc khả năng thu gọn giải quyết một nhu cầu cụ thể của bạn. Nếu không, một chiếc điện thoại truyền thống tốt trong cùng ngân sách có thể đem lại camera, pin và độ bền dễ hài lòng hơn.</p>
<h2>Nguồn tham khảo</h2>
<ul><li><a href="https://www.ifixit.com/repairability/smartphone-repairability-scores" target="_blank" rel="noopener noreferrer">iFixit — Smartphone Repairability Scores</a></li></ul>',
           ThumbnailUrl = N'~/Content/ArticleImages/smartphone-gap-xu-huong-hay-to-mo-01.jpg',
           UpdatedAt = GETDATE()
     WHERE Title = N'Smartphone gập: xu hướng hay chỉ là sự tò mò?';
    IF @@ROWCOUNT <> 1
        THROW 51011, N'Không tìm thấy đúng một bài viết: Smartphone gập: xu hướng hay chỉ là sự tò mò?', 1;

    UPDATE dbo.Articles
       SET Summary = N'Laptop Windows dùng chip ARM hứa hẹn thời lượng pin dài, thiết kế mát và khả năng kết nối linh hoạt. Tuy nhiên, trải nghiệm thực tế còn phụ thuộc vào ứng dụng, driver, thiết bị ngoại vi và những phần mềm chuyên dụng mà người dùng cần.',
           Content = N'<p>Laptop mỏng nhẹ thường phải đánh đổi giữa hiệu năng, nhiệt độ, tiếng quạt và thời lượng pin. Nền tảng ARM thu hút sự chú ý vì thiết kế SoC tích hợp nhiều thành phần và tập trung vào hiệu quả năng lượng. Nhưng với máy tính Windows, câu hỏi không chỉ là chip có nhanh hay không: mọi ứng dụng, driver và thiết bị ngoại vi quen thuộc có hoạt động ổn định không?</p>
<figure class="article-figure article-figure--wide"><img src="Content/ArticleImages/laptop-mong-nhe-chip-arm-pin-va-tuong-thich-01.jpg" alt="Laptop ARM hướng đến tính di động" loading="lazy" /><figcaption><span class="figure-index">Ảnh 1</span>Hiệu quả năng lượng phụ thuộc cả chip, màn hình, pin và tác vụ thực tế.</figcaption></figure>

<h2>ARM khác x86 ở đâu?</h2>
<p>ARM và x86 là hai kiến trúc tập lệnh khác nhau. Nhiều laptop Windows truyền thống sử dụng bộ xử lý x86-64; một số dòng máy mới dùng chip ARM64. Cả hai đều có thể chạy Windows, nhưng phần mềm được biên dịch cho một kiến trúc không nhất thiết chạy trực tiếp trên kiến trúc còn lại.</p>
<p>Ứng dụng được xây dựng riêng cho ARM64 có thể chạy trực tiếp trên phần cứng. Với ứng dụng x86 hoặc x64 cũ, Windows 11 trên ARM có lớp giả lập để mở rộng khả năng tương thích. Microsoft cho biết Prism được tích hợp trong Windows 11 24H2 và hỗ trợ giả lập ứng dụng x86/x64; tuy vậy, giả lập không bảo đảm mọi phần mềm hoặc driver đều hoạt động như trên máy x86.</p>
<h2>Điểm mạnh: hiệu quả năng lượng và trải nghiệm di động</h2>
<p>Thiết kế SoC tích hợp CPU, GPU, bộ điều khiển bộ nhớ và các bộ xử lý chuyên dụng có thể giúp nhà sản xuất tối ưu mức tiêu thụ điện và kích thước bo mạch. Với một cấu hình được tối ưu tốt, người dùng có thể nhận được máy mỏng, ít tiếng quạt và thời lượng pin phù hợp cho làm việc di động.</p>
<figure class="article-figure article-figure--wide"><img src="Content/ArticleImages/laptop-mong-nhe-chip-arm-pin-va-tuong-thich-02.jpg" alt="ARM và x86 là hai kiến trúc khác nhau" loading="lazy" /><figcaption><span class="figure-index">Ảnh 2</span>Khả năng tương thích ứng dụng cần được xác minh theo từng phần mềm.</figcaption></figure>

<p>Nhưng không nên kết luận mọi laptop ARM đều có pin vượt trội. Màn hình, dung lượng pin, độ sáng, kết nối mạng, ứng dụng chạy nền và mức tải công việc đều ảnh hưởng đáng kể. Cần xem bài thử nghiệm cùng điều kiện sử dụng thay vì dựa vào một con số quảng cáo.</p>
<h2>Khả năng tương thích mới là bài kiểm tra quan trọng</h2>
<p>Ứng dụng văn phòng, trình duyệt và nhiều phần mềm phổ biến đã có bản ARM64 hoặc chạy qua giả lập. Rủi ro thường nằm ở phần mềm chuyên ngành, tiện ích cũ, plugin, phần mềm ảo hóa, công cụ bảo mật cấp thấp và driver thiết bị. Một ứng dụng có thể mở được nhưng tính năng phụ thuộc driver vẫn không hoạt động.</p>
<p>Trước khi mua, hãy lập danh sách những ứng dụng bắt buộc: phần mềm kế toán, IDE, máy ảo, VPN, ứng dụng trường học, thiết bị in/scan, bảng vẽ hoặc giao diện âm thanh. Tra cứu trang hỗ trợ của nhà phát hành và nhà sản xuất thiết bị. Nếu công việc phụ thuộc một driver chỉ có bản x64, hãy xác nhận hỗ trợ ARM trước khi quyết định.</p>
<h2>Cách kiểm tra laptop ARM trước khi mua</h2>
<ol><li>Kiểm tra chính xác phiên bản ứng dụng và driver mà bạn đang dùng.</li><li>Tìm bản ARM64 gốc; nếu không có, hỏi nhà phát hành về khả năng chạy qua giả lập.</li><li>Thử thiết bị ngoại vi thực tế, nhất là máy in, máy quét, thiết bị âm thanh và bộ chuyển đổi.</li><li>Đọc bài đánh giá có đo pin theo tác vụ cụ thể, không chỉ xem thông số nhà sản xuất.</li><li>Kiểm tra chính sách đổi trả nếu phần mềm quan trọng không tương thích.</li></ol>
<blockquote>Khả năng chạy được một ứng dụng không đồng nghĩa với việc toàn bộ hệ sinh thái công việc của bạn đã tương thích.</blockquote>

<figure class="article-figure article-figure--wide"><img src="Content/ArticleImages/laptop-mong-nhe-chip-arm-pin-va-tuong-thich-03.jpg" alt="Kiểm tra hệ sinh thái trước khi mua" loading="lazy" /><figcaption><span class="figure-index">Ảnh 3</span>Driver và thiết bị ngoại vi chuyên dụng có thể là điểm cần cân nhắc.</figcaption></figure>
<h2>Kết luận</h2>
<p>Laptop ARM là lựa chọn đáng cân nhắc cho người làm việc di động, chủ yếu dùng trình duyệt, văn phòng và ứng dụng phổ biến đã được hỗ trợ. Với người dùng phần mềm chuyên ngành hoặc thiết bị ngoại vi cũ, nên kiểm tra tương thích trước. Pin tốt chỉ thực sự có ý nghĩa khi chiếc máy vẫn làm được những việc bạn cần.</p>
<h2>Nguồn tham khảo</h2>
<ul><li><a href="https://learn.microsoft.com/en-us/windows/arm/apps-on-arm-x86-emulation" target="_blank" rel="noopener noreferrer">Microsoft Learn — How emulation works on Arm</a></li><li><a href="https://learn.microsoft.com/en-us/windows/arm/apps-on-arm/compatibility-troubleshooter" target="_blank" rel="noopener noreferrer">Microsoft Learn — Adjust Emulation Settings on Arm</a></li><li><a href="https://support.microsoft.com/en-us/surface/drivers-firmware/using-software-and-peripherals-on-surface-arm-based-devices" target="_blank" rel="noopener noreferrer">Microsoft Support — Using software and peripherals on ARM-based devices</a></li></ul>',
           ThumbnailUrl = N'~/Content/ArticleImages/laptop-mong-nhe-chip-arm-pin-va-tuong-thich-01.jpg',
           UpdatedAt = GETDATE()
     WHERE Title = N'Laptop mỏng nhẹ chip ARM: pin trâu có đủ thuyết phục?';
    IF @@ROWCOUNT <> 1
        THROW 51011, N'Không tìm thấy đúng một bài viết: Laptop mỏng nhẹ chip ARM: pin trâu có đủ thuyết phục?', 1;

    UPDATE dbo.Articles
       SET Summary = N'Bảo vệ tài khoản không chỉ là đặt mật khẩu dài. Mật khẩu riêng cho từng dịch vụ, xác thực chống lừa đảo, cập nhật thiết bị và thói quen kiểm tra đường dẫn có thể giảm đáng kể nguy cơ bị chiếm quyền.',
           Content = N'<p>Email, mạng xã hội, tài khoản ngân hàng và dịch vụ lưu trữ đám mây thường liên kết với nhau. Nếu một tài khoản bị chiếm, kẻ tấn công có thể dùng nó để đặt lại mật khẩu hoặc giả mạo danh tính ở những nơi khác. Vì vậy, bảo mật tài khoản nên được xem là một thói quen hằng ngày, không phải việc chỉ làm một lần khi tạo mật khẩu.</p>
<figure class="article-figure article-figure--wide"><img src="Content/ArticleImages/5-thoi-quen-bao-ve-tai-khoan-truc-tuyen-01.jpg" alt="Bảo vệ thiết bị và tài khoản" loading="lazy" /><figcaption><span class="figure-index">Ảnh 1</span>Mật khẩu riêng, cập nhật phần mềm và xác thực nhiều yếu tố tạo thành nhiều lớp bảo vệ.</figcaption></figure>

<h2>1. Dùng mật khẩu riêng cho từng dịch vụ</h2>
<p>Dùng một mật khẩu cho nhiều website tạo ra rủi ro dây chuyền. Khi một dịch vụ bị lộ dữ liệu, thông tin đăng nhập có thể được thử tự động trên các dịch vụ khác. Hãy dùng mật khẩu dài, khó đoán và không tái sử dụng. Trình quản lý mật khẩu có thể tạo và lưu mật khẩu riêng cho từng tài khoản, giảm nhu cầu ghi nhớ tất cả.</p>
<p>Không nên dùng các mẫu dễ đoán như ngày sinh, tên thú cưng hoặc chuỗi ký tự phổ biến. Nếu một dịch vụ hỗ trợ passkey, hãy cân nhắc sử dụng thay cho mật khẩu truyền thống.</p>
<h2>2. Bật xác thực nhiều yếu tố — ưu tiên phương thức chống phishing</h2>
<p>Xác thực nhiều yếu tố bổ sung một bước xác minh ngoài mật khẩu. Tuy nhiên, không phải mọi phương thức đều chống lừa đảo tốt như nhau. Mã OTP gửi qua SMS hoặc email vẫn có thể bị dụ cung cấp trên trang giả mạo. Passkey và khóa bảo mật FIDO2/WebAuthn được thiết kế để gắn thông tin xác thực với đúng website hoặc dịch vụ, nhờ đó giảm nguy cơ bị đánh cắp qua trang giả.</p>
<figure class="article-figure article-figure--wide"><img src="Content/ArticleImages/5-thoi-quen-bao-ve-tai-khoan-truc-tuyen-02.jpg" alt="Xác thực nhiều yếu tố" loading="lazy" /><figcaption><span class="figure-index">Ảnh 2</span>Ưu tiên passkey hoặc khóa bảo mật khi dịch vụ hỗ trợ.</figcaption></figure>

<p>Nếu chưa có passkey, hãy bật ứng dụng xác thực hoặc phương thức mạnh nhất mà dịch vụ cung cấp. Lưu mã khôi phục ở nơi an toàn và kiểm tra cách lấy lại tài khoản trước khi cần dùng.</p>
<h2>3. Nhận diện email và trang đăng nhập giả</h2>
<p>Phishing thường tạo cảm giác khẩn cấp: tài khoản sắp bị khóa, đơn hàng gặp sự cố hoặc cần xác nhận thông tin ngay. Đừng bấm liên kết chỉ vì tên thương hiệu và logo trông quen thuộc. Hãy kiểm tra tên miền, địa chỉ người gửi và nội dung yêu cầu. Khi có nghi ngờ, tự mở ứng dụng hoặc gõ địa chỉ website đã biết thay vì dùng liên kết trong tin nhắn.</p>
<p>Cảnh giác với tệp đính kèm bất ngờ, mã QR không rõ nguồn và lời đề nghị cung cấp mã xác thực. Nhân viên hỗ trợ hợp pháp không cần bạn đọc mã OTP để “xác minh” tài khoản.</p>
<h2>4. Cập nhật thiết bị và bảo vệ email khôi phục</h2>
<p>Hệ điều hành, trình duyệt và ứng dụng cập nhật thường xuyên để sửa lỗi bảo mật. Hãy bật cập nhật tự động khi phù hợp, gỡ ứng dụng không còn sử dụng và khóa màn hình bằng PIN hoặc sinh trắc học. Email chính cũng cần được bảo vệ kỹ vì nó thường là chìa khóa khôi phục các tài khoản khác.</p>
<h2>5. Kiểm tra phiên đăng nhập và chuẩn bị phương án khôi phục</h2>
<p>Định kỳ xem danh sách thiết bị, phiên đăng nhập và ứng dụng bên thứ ba được cấp quyền. Đăng xuất khỏi thiết bị lạ, thu hồi quyền không còn cần thiết và cập nhật số điện thoại hoặc email khôi phục. Nếu phát hiện đăng nhập bất thường, đổi mật khẩu từ thiết bị đáng tin cậy, kết thúc phiên đáng ngờ và liên hệ nhà cung cấp dịch vụ.</p>
<h2>Khi nghi ngờ tài khoản bị xâm nhập</h2>
<ol><li>Ưu tiên bảo vệ email chính và tài khoản quản lý mật khẩu.</li><li>Đổi mật khẩu từ thiết bị sạch, bật phương thức xác thực mạnh.</li><li>Đăng xuất các phiên không nhận ra và thu hồi ứng dụng đáng ngờ.</li><li>Kiểm tra quy tắc chuyển tiếp email, thông tin khôi phục và giao dịch gần đây.</li><li>Thông báo cho ngân hàng hoặc dịch vụ liên quan nếu có dữ liệu tài chính.</li></ol>

<figure class="article-figure article-figure--wide"><img src="Content/ArticleImages/5-thoi-quen-bao-ve-tai-khoan-truc-tuyen-03.jpg" alt="Nhận diện dấu hiệu phishing" loading="lazy" /><figcaption><span class="figure-index">Ảnh 3</span>Kiểm tra tên miền và không cung cấp mã xác thực qua liên kết đáng ngờ.</figcaption></figure>
<h2>Kết luận</h2>
<p>Bảo mật hiệu quả đến từ nhiều lớp nhỏ phối hợp với nhau. Mật khẩu riêng, xác thực mạnh, cảnh giác phishing, cập nhật thiết bị và kiểm tra phiên đăng nhập là năm việc dễ bắt đầu. Không có biện pháp nào loại bỏ mọi rủi ro, nhưng những thói quen này khiến việc chiếm tài khoản khó hơn đáng kể.</p>
<h2>Nguồn tham khảo</h2>
<ul><li><a href="https://learn.microsoft.com/en-us/security/zero-trust/sfi/phishing-resistant-mfa" target="_blank" rel="noopener noreferrer">Microsoft Learn — Phishing-resistant MFA</a></li><li><a href="https://www.cisa.gov/secure-our-world" target="_blank" rel="noopener noreferrer">CISA — Secure Our World</a></li></ul>',
           ThumbnailUrl = N'~/Content/ArticleImages/5-thoi-quen-bao-ve-tai-khoan-truc-tuyen-01.jpg',
           UpdatedAt = GETDATE()
     WHERE Title = N'5 thói quen đơn giản để bảo vệ tài khoản trực tuyến';
    IF @@ROWCOUNT <> 1
        THROW 51011, N'Không tìm thấy đúng một bài viết: 5 thói quen đơn giản để bảo vệ tài khoản trực tuyến', 1;

    UPDATE dbo.Articles
       SET Summary = N'Thay vì chạy theo mọi framework mới, lập trình viên nên xây nền tảng có thể chuyển đổi giữa công nghệ: tư duy giải quyết vấn đề, cơ sở dữ liệu, API, kiểm thử, bảo mật và khả năng học công cụ mới — kể cả AI.',
           Content = N'<p>Công nghệ thay đổi nhanh khiến người mới dễ có cảm giác phải học thật nhiều ngôn ngữ, framework và công cụ cùng lúc. Nhưng danh sách công nghệ dài không tự động tạo nên một lập trình viên giỏi. Điều có giá trị lâu dài hơn là khả năng hiểu vấn đề, thiết kế giải pháp, kiểm tra kết quả và duy trì phần mềm sau khi đưa vào sử dụng.</p>
<figure class="article-figure article-figure--wide"><img src="Content/ArticleImages/lap-trinh-vien-nen-hoc-gi-trong-nam-toi-01.jpg" alt="Bắt đầu từ nền tảng" loading="lazy" /><figcaption><span class="figure-index">Ảnh 1</span>Nắm vững ngôn ngữ, cấu trúc dữ liệu và tư duy giải quyết vấn đề.</figcaption></figure>

<h2>Bắt đầu từ nền tảng lập trình</h2>
<p>Hãy chọn một ngôn ngữ phù hợp với mục tiêu và học đủ sâu để hiểu biến, kiểu dữ liệu, điều kiện, vòng lặp, hàm, cấu trúc dữ liệu, xử lý lỗi và cách tổ chức mã. Sau đó luyện giải quyết bài toán nhỏ, đọc mã của người khác và tự sửa lỗi. Không cần học nhiều ngôn ngữ cùng lúc; một nền tảng vững giúp việc chuyển sang ngôn ngữ mới dễ hơn.</p>
<p>Cấu trúc dữ liệu và thuật toán không chỉ phục vụ phỏng vấn. Chúng giúp lựa chọn cách lưu trữ, tìm kiếm, sắp xếp và xử lý dữ liệu phù hợp. Hãy hiểu độ phức tạp ở mức thực hành và biết khi nào một giải pháp đơn giản đã đủ tốt.</p>
<h2>Hiểu cách ứng dụng làm việc với dữ liệu</h2>
<p>Phần lớn ứng dụng thực tế đều cần lưu trữ và trao đổi dữ liệu. Hãy học SQL, thiết kế bảng, khóa chính/khóa ngoại, chỉ mục, transaction và cách tránh truy vấn kém hiệu quả. Khi hiểu dữ liệu, bạn sẽ thiết kế chức năng bền vững hơn thay vì chỉ làm giao diện cho đẹp.</p>
<figure class="article-figure article-figure--wide"><img src="Content/ArticleImages/lap-trinh-vien-nen-hoc-gi-trong-nam-toi-02.jpg" alt="Những kỹ năng bổ trợ quan trọng" loading="lazy" /><figcaption><span class="figure-index">Ảnh 2</span>Database, API, Git, kiểm thử và bảo mật là nền tảng của ứng dụng thực tế.</figcaption></figure>

<p>Tiếp theo là HTTP, REST API, xác thực, phân quyền, mã trạng thái và cách xử lý lỗi. Một ứng dụng không chỉ cần “gọi được API”; nó cần kiểm soát ai được phép làm gì, dữ liệu nào được trả về và điều gì xảy ra khi dịch vụ bên ngoài không phản hồi.</p>
<h2>Biết kiểm thử, Git và triển khai</h2>
<p>Git giúp theo dõi thay đổi, làm việc theo nhánh và quay lại phiên bản ổn định. Kiểm thử giúp phát hiện lỗi trước khi người dùng gặp phải. Hãy tập viết unit test cho logic quan trọng, kiểm tra luồng nghiệp vụ và thử các trường hợp đầu vào bất thường.</p>
<p>Ở mức tiếp theo, hãy làm quen với log, cấu hình môi trường, biến môi trường, backup, triển khai và giám sát. Một dự án hoàn thành không chỉ là chạy được trên máy cá nhân; nó còn phải có cách cài đặt, cập nhật và khôi phục khi xảy ra sự cố.</p>
<h2>Đưa bảo mật vào từ đầu</h2>
<ul><li>Kiểm tra dữ liệu đầu vào ở cả giao diện và máy chủ.</li><li>Dùng truy vấn tham số thay vì ghép chuỗi SQL.</li><li>Mã hóa mật khẩu bằng thuật toán băm chuyên dụng cho mật khẩu, có salt và cấu hình phù hợp.</li><li>Phân quyền ở phía máy chủ, không chỉ ẩn nút trên giao diện.</li><li>Không đưa khóa bí mật hoặc thông tin kết nối vào mã nguồn công khai.</li></ul>
<h2>Sử dụng AI như một công cụ học tập</h2>
<p>AI có thể giải thích lỗi, đề xuất ví dụ, tạo bộ khung kiểm thử và giúp đọc tài liệu. Nhưng nếu chỉ sao chép mã mà không hiểu, bạn sẽ khó sửa khi yêu cầu thay đổi hoặc khi mã được tạo ra có lỗi. Hãy yêu cầu công cụ giải thích giả định, kiểm tra đầu ra bằng cách chạy thử và đối chiếu tài liệu chính thức.</p>
<h2>Một lộ trình thực tế trong 12 tuần</h2>
<ol><li><strong>Tuần 1–3:</strong> củng cố ngôn ngữ, cấu trúc dữ liệu và Git.</li><li><strong>Tuần 4–6:</strong> xây một ứng dụng có database và API.</li><li><strong>Tuần 7–9:</strong> bổ sung đăng nhập, phân quyền, kiểm thử và xử lý lỗi.</li><li><strong>Tuần 10–12:</strong> triển khai, viết README, backup và hoàn thiện portfolio.</li></ol>
<p>Hãy chọn một dự án vừa sức nhưng có đủ luồng thực tế, chẳng hạn quản lý sản phẩm, website tin tức hoặc hệ thống đặt lịch. Làm xong một sản phẩm có thể giải thích rõ thường có giá trị hơn nhiều bản demo rời rạc.</p>

<figure class="article-figure article-figure--wide"><img src="Content/ArticleImages/lap-trinh-vien-nen-hoc-gi-trong-nam-toi-03.jpg" alt="Học qua dự án hoàn chỉnh" loading="lazy" /><figcaption><span class="figure-index">Ảnh 3</span>Một dự án có triển khai và tài liệu giúp kết nối kiến thức thành kỹ năng.</figcaption></figure>
<h2>Kết luận</h2>
<p>Trong năm tới, lợi thế của lập trình viên không nằm ở việc thuộc lòng nhiều framework nhất. Đó là khả năng học liên tục, hiểu hệ thống và chịu trách nhiệm với chất lượng phần mềm. Hãy chọn một hướng đi, xây nền tảng, hoàn thành dự án thật và dùng công cụ mới — kể cả AI — để tăng năng suất chứ không thay thế tư duy.</p>
<h2>Nguồn tham khảo</h2>
<ul><li><a href="https://developer.mozilla.org/en-US/docs/Learn_web_development" target="_blank" rel="noopener noreferrer">MDN — Learn web development</a></li><li><a href="https://roadmap.sh/" target="_blank" rel="noopener noreferrer">roadmap.sh — Developer roadmaps</a></li></ul>',
           ThumbnailUrl = N'~/Content/ArticleImages/lap-trinh-vien-nen-hoc-gi-trong-nam-toi-01.jpg',
           UpdatedAt = GETDATE()
     WHERE Title = N'Lập trình viên nên học gì trong năm tới?';
    IF @@ROWCOUNT <> 1
        THROW 51011, N'Không tìm thấy đúng một bài viết: Lập trình viên nên học gì trong năm tới?', 1;

    UPDATE dbo.Articles
       SET Summary = N'Chơi game ở độ phân giải 1440p không chỉ phụ thuộc vào một chiếc card đồ họa. Màn hình, VRAM, CPU, bộ nhớ, thiết lập đồ họa và kỳ vọng FPS cần được cân đối để tránh dồn quá nhiều ngân sách vào một linh kiện.',
           Content = N'<p>Độ phân giải 2K, thường được dùng để chỉ 2560 × 1440 (1440p), là lựa chọn cân bằng giữa độ sắc nét và tải xử lý. So với Full HD, số điểm ảnh nhiều hơn đáng kể; vì vậy card đồ họa phải làm việc nặng hơn. Một cấu hình hợp lý không nhất thiết phải dùng linh kiện đắt nhất, mà cần phù hợp với loại game, tần số quét màn hình và mức thiết lập mong muốn.</p>
<figure class="article-figure article-figure--wide"><img src="Content/ArticleImages/cau-hinh-choi-game-2k-ngan-sach-vua-phai-01.jpg" alt="Một góc máy chơi game 1440p" loading="lazy" /><figcaption><span class="figure-index">Ảnh 1</span>Mục tiêu FPS và thể loại game quyết định cách phân bổ ngân sách.</figcaption></figure>

<h2>Xác định mục tiêu trước khi chọn linh kiện</h2>
<p>Hãy trả lời ba câu hỏi: bạn chơi game eSports hay game AAA nặng đồ họa? Muốn đạt khoảng 60 FPS hay tận dụng màn hình tần số quét cao? Có bật ray tracing hay chấp nhận dùng công nghệ nâng cấp hình ảnh? Những lựa chọn này ảnh hưởng trực tiếp đến GPU và ngân sách.</p>
<p>Game cạnh tranh thường ưu tiên FPS cao và độ trễ thấp; game thế giới mở có thể ưu tiên chất lượng hình ảnh và độ ổn định. Không nên dùng một mức FPS duy nhất để đánh giá mọi thể loại.</p>
<h2>GPU và VRAM là trọng tâm ở 1440p</h2>
<p>Ở độ phân giải này, GPU thường là linh kiện quyết định tốc độ khung hình. Khi so sánh card, hãy tìm benchmark ở đúng 1440p và đúng nhóm game bạn chơi. Đừng chỉ nhìn tên dòng hoặc số nhân; hiệu năng thực tế còn phụ thuộc kiến trúc, xung nhịp, giới hạn điện, driver và công nghệ nâng cấp hình ảnh.</p>
<figure class="article-figure article-figure--wide"><img src="Content/ArticleImages/cau-hinh-choi-game-2k-ngan-sach-vua-phai-02.jpg" alt="1440p có nhiều điểm ảnh hơn Full HD" loading="lazy" /><figcaption><span class="figure-index">Ảnh 2</span>Độ phân giải cao hơn làm tăng tải xử lý đồ họa.</figcaption></figure>

<p>VRAM chứa texture, dữ liệu khung hình và tài nguyên đồ họa. Thiếu bộ nhớ video có thể gây giật, tải texture chậm hoặc buộc giảm thiết lập. Tuy nhiên, dung lượng VRAM lớn không tự động biến một GPU yếu thành GPU mạnh. Hãy xem cả hiệu năng xử lý lẫn bộ nhớ và kiểm tra benchmark trong game thực tế.</p>
<h2>CPU, RAM và SSD không nên bị bỏ quên</h2>
<p>CPU ảnh hưởng đến tốc độ chuẩn bị khung hình, mô phỏng và các tác vụ nền. Với game eSports tốc độ cao hoặc game mô phỏng đông nhân vật, CPU có thể trở thành nút thắt ngay cả khi GPU còn dư tải. Với game thiên về đồ họa, GPU thường quan trọng hơn nhưng vẫn cần CPU đủ mạnh để không giới hạn hệ thống.</p>
<p>RAM nên đủ cho hệ điều hành, game và ứng dụng chạy nền; cấu hình hai thanh phù hợp với nền tảng có thể giúp băng thông tốt hơn. SSD không trực tiếp làm tăng FPS trung bình trong mọi game, nhưng giúp tải màn chơi và dữ liệu nhanh hơn, đồng thời giảm cảm giác chờ đợi.</p>
<h2>Đừng quên màn hình và nguồn điện</h2>
<p>Màn hình 1440p có tần số quét cao chỉ đáng giá nếu GPU có thể tạo đủ khung hình trong các trò chơi bạn thường dùng. Kiểm tra công nghệ đồng bộ thích ứng, chất lượng tấm nền, độ sáng và khả năng hiển thị màu. Nguồn điện cần có công suất và đầu cấp điện phù hợp với GPU, đồng thời nên chọn sản phẩm có chất lượng bảo vệ đáng tin cậy thay vì chỉ nhìn con số watt.</p>
<h2>Cách cân đối ngân sách</h2>
<ul><li>Ưu tiên GPU nếu mục tiêu chính là chơi game 1440p.</li><li>Chọn CPU đủ mạnh cho loại game, tránh mua quá cao cấp khi GPU mới là giới hạn.</li><li>Đầu tư RAM và SSD ở mức đáp ứng tốt, nhưng không hy sinh nguồn điện chất lượng.</li><li>So sánh giá cả bộ máy và khả năng nâng cấp, không chỉ giá từng linh kiện.</li><li>Dành một phần ngân sách cho màn hình phù hợp và tản nhiệt ổn định.</li></ul>
<p>Trước khi chốt cấu hình, hãy xem nhiều bài benchmark độc lập, chú ý 1% low bên cạnh FPS trung bình và kiểm tra nhiệt độ, độ ồn. Với card đồ họa, dữ liệu của nhà sản xuất hữu ích để tham khảo dòng sản phẩm và VRAM, nhưng quyết định cuối nên dựa trên thử nghiệm độc lập cùng mức giá tại thời điểm mua.</p>

<figure class="article-figure article-figure--wide"><img src="Content/ArticleImages/cau-hinh-choi-game-2k-ngan-sach-vua-phai-03.jpg" alt="Cân bằng các linh kiện" loading="lazy" /><figcaption><span class="figure-index">Ảnh 3</span>GPU, CPU, VRAM, RAM và nguồn điện cần được lựa chọn đồng bộ.</figcaption></figure>
<h2>Kết luận</h2>
<p>Muốn chơi game 1440p mượt, hãy bắt đầu từ mục tiêu FPS và nhóm game, sau đó chọn GPU, cân đối CPU, RAM, SSD, nguồn và màn hình. Không có cấu hình “tốt nhất” cho mọi người; cấu hình tốt là cấu hình đạt trải nghiệm mong muốn trong ngân sách và có đường nâng cấp hợp lý.</p>
<h2>Nguồn tham khảo</h2>
<ul><li><a href="https://www.amd.com/en/products/graphics/gaming/gaming-benchmarks.html" target="_blank" rel="noopener noreferrer">AMD — Gaming benchmarks and 1440p considerations</a></li><li><a href="https://www.amd.com/en/products/graphics/gaming/vram.html" target="_blank" rel="noopener noreferrer">AMD — VRAM and gaming resolution guidance</a></li></ul>',
           ThumbnailUrl = N'~/Content/ArticleImages/cau-hinh-choi-game-2k-ngan-sach-vua-phai-01.jpg',
           UpdatedAt = GETDATE()
     WHERE Title = N'Cấu hình chơi game 2K mượt với ngân sách vừa phải';
    IF @@ROWCOUNT <> 1
        THROW 51011, N'Không tìm thấy đúng một bài viết: Cấu hình chơi game 2K mượt với ngân sách vừa phải', 1;

    UPDATE dbo.Articles
       SET Summary = N'Tính đến tháng 11/2026, Windows 11 phiên bản 26H2 đã được phát hành cho các thiết bị đủ điều kiện. Bản cập nhật tập trung vào những cải tiến được triển khai qua các bản cập nhật dịch vụ; người dùng nên kiểm tra tính tương thích và trạng thái sự cố trước khi nâng cấp.',
           Content = N'<p>Windows Update thường mang đến các bản vá bảo mật, sửa lỗi và tính năng mới theo từng đợt. Vì vậy, cụm từ “bản cập nhật mới nhất” có thể chỉ một bản cập nhật tích lũy hàng tháng hoặc một phiên bản tính năng lớn. Với Windows 11, cần phân biệt hai loại này để biết thiết bị đang chạy phiên bản nào và bản cập nhật nào thực sự có sẵn.</p>
<figure class="article-figure article-figure--wide"><img src="Content/ArticleImages/windows-11-26h2-thay-doi-dang-chu-y-01.jpg" alt="Windows 11 phiên bản 26H2" loading="lazy" /><figcaption><span class="figure-index">Ảnh 1</span>Cần kiểm tra phiên bản và tình trạng triển khai trên thiết bị cụ thể.</figcaption></figure>

<h2>Windows 11 phiên bản 26H2 đã có mặt</h2>
<p>Theo trang Windows release health của Microsoft, Windows 11 phiên bản 26H2 đã được cung cấp cho các thiết bị đủ điều kiện. Microsoft mô tả đây là bản phát hành dựa trên nền tảng dịch vụ của các phiên bản gần đây; nhiều thiết bị có thể nhận bản cập nhật dưới dạng gói kích hoạt nhỏ thay vì một quá trình cài đặt lại toàn bộ hệ điều hành.</p>
<p>Việc phát hành vẫn có thể được triển khai theo từng giai đoạn. Nếu thiết bị chưa thấy tùy chọn nâng cấp, điều đó không nhất thiết có nghĩa máy bị lỗi. Microsoft có thể áp dụng biện pháp bảo vệ cập nhật khi phát hiện vấn đề tương thích trên một nhóm thiết bị.</p>
<h2>Những thay đổi đáng chú ý</h2>
<p>Trang lịch sử cập nhật phiên bản 26H2 của Microsoft đề cập các cải tiến được tích lũy từ những bản cập nhật dịch vụ trước đó, trong đó có sao lưu cài đặt Windows và danh sách ứng dụng Microsoft Store trong một số kịch bản khôi phục, các hành động dành riêng cho ứng dụng trên thanh tác vụ và cải tiến điều hướng trong File Explorer. Một số tính năng có thể phụ thuộc thiết bị, phiên bản hoặc chính sách quản lý của tổ chức.</p>
<figure class="article-figure article-figure--wide"><img src="Content/ArticleImages/windows-11-26h2-thay-doi-dang-chu-y-02.jpg" alt="Giao diện và trải nghiệm hệ thống" loading="lazy" /><figcaption><span class="figure-index">Ảnh 2</span>Các thay đổi có thể được triển khai theo từng đợt và tùy thiết bị.</figcaption></figure>

<p>Điều này có nghĩa không phải mọi máy tính sẽ nhìn thấy toàn bộ thay đổi cùng một lúc. Với tính năng được triển khai có kiểm soát, thời điểm xuất hiện có thể khác nhau giữa các thiết bị dù chúng cùng phiên bản Windows.</p>
<h2>Kiểm tra trước khi cập nhật</h2>
<ol><li>Mở Settings → System → About hoặc chạy lệnh <strong>winver</strong> để xem phiên bản hiện tại.</li><li>Sao lưu các tệp quan trọng và bảo đảm có đủ dung lượng trống.</li><li>Kiểm tra driver, phần mềm bảo mật, VPN, máy in và ứng dụng chuyên dụng.</li><li>Đọc trang Windows release health để xem sự cố đã biết và biện pháp bảo vệ cập nhật.</li><li>Cắm nguồn khi cập nhật laptop và không tắt máy giữa quá trình cài đặt.</li></ol>
<h2>Đừng bỏ qua thông tin về sự cố đã biết</h2>
<p>Trang trạng thái 26H2 của Microsoft từng ghi nhận một số vấn đề như lỗi kết nối Remote Desktop trong một cấu hình quản trị nhất định, lỗi tải màn hình nền ở một số môi trường máy ảo và vấn đề với một số thiết bị âm thanh USB. Trạng thái các lỗi này có thể thay đổi sau khi có bản vá; do đó không nên coi danh sách cũ là tình trạng hiện tại. Hãy kiểm tra ngày cập nhật và mã KB trên trang chính thức trước khi xử lý.</p>
<p>Nếu máy tính phục vụ công việc quan trọng, người dùng có thể chờ một khoảng thời gian ngắn để theo dõi phản hồi và kiểm tra bản sao lưu. Với máy cá nhân thông thường, việc duy trì các bản vá bảo mật vẫn rất quan trọng; trì hoãn vô thời hạn cũng tạo ra rủi ro.</p>

<figure class="article-figure article-figure--wide"><img src="Content/ArticleImages/windows-11-26h2-thay-doi-dang-chu-y-03.jpg" alt="Cập nhật có chuẩn bị" loading="lazy" /><figcaption><span class="figure-index">Ảnh 3</span>Sao lưu dữ liệu và kiểm tra thông tin sự cố trước khi nâng cấp.</figcaption></figure>
<h2>Kết luận</h2>
<p>Windows 11 26H2 là phiên bản cần theo dõi trong giai đoạn hiện tại, nhưng quyết định nâng cấp nên dựa trên tính tương thích của chính máy bạn. Hãy kiểm tra phiên bản, sao lưu dữ liệu, đọc thông tin sự cố và cài đặt bản vá mới nhất phù hợp. Một quy trình cập nhật tốt không chỉ là cài sớm, mà là cài đúng thời điểm và có phương án khôi phục.</p>
<h2>Nguồn tham khảo</h2>
<ul><li><a href="https://learn.microsoft.com/en-us/windows/release-health/status-windows-11-26h2" target="_blank" rel="noopener noreferrer">Microsoft Learn — Windows 11, version 26H2 known issues and notifications</a></li><li><a href="https://support.microsoft.com/vi-vn/servicing/os/windows-11/2026/09/windows-11-version-26h2-update-history" target="_blank" rel="noopener noreferrer">Microsoft Support — Lịch sử cập nhật Windows 11, phiên bản 26H2</a></li><li><a href="https://learn.microsoft.com/en-us/windows/release-information" target="_blank" rel="noopener noreferrer">Microsoft Learn — Windows release health</a></li></ul>',
           ThumbnailUrl = N'~/Content/ArticleImages/windows-11-26h2-thay-doi-dang-chu-y-01.jpg',
           UpdatedAt = GETDATE()
     WHERE Title = N'Windows cập nhật mới: những thay đổi đáng chú ý';
    IF @@ROWCOUNT <> 1
        THROW 51011, N'Không tìm thấy đúng một bài viết: Windows cập nhật mới: những thay đổi đáng chú ý', 1;

    COMMIT TRANSACTION;
    PRINT N'Đã cập nhật nội dung và ảnh cho 7 bài viết TechNews.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

/* =====================================================================
   CHÈN DỮ LIỆU CÁC BẢNG KHÁC (Tags, ArticleTags, Comments, Bookmarks, Banners, Settings)
   ===================================================================== */

DELETE FROM ArticleViewDaily
WHERE IsDemo = 1
  AND ViewDate >= DATEADD(DAY, -6, CONVERT(date, GETDATE()))
  AND ViewDate <= CONVERT(date, GETDATE());
GO

;WITH DayOffsets AS
(
    SELECT 0 AS DayOffset UNION ALL SELECT 1 UNION ALL SELECT 2
    UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6
),
PublishedArticles AS
(
    SELECT ArticleId
    FROM Articles
    WHERE Status = 1
)
INSERT INTO ArticleViewDaily (ArticleId, ViewDate, ViewCount, IsDemo)
SELECT
    a.ArticleId,
    DATEADD(DAY, -d.DayOffset, CONVERT(date, GETDATE())) AS ViewDate,
    12 + ((a.ArticleId * 17 + d.DayOffset * 11) % 57) AS ViewCount,
    1 AS IsDemo
FROM PublishedArticles AS a
CROSS JOIN DayOffsets AS d;
GO

INSERT INTO ArticleTags (ArticleId, TagId) VALUES
(1,1),(1,2),
(2,4),(2,3),
(3,5),(3,9),
(4,6),
(5,8),(5,1),
(6,10),(6,5),
(7,7),(7,6),
(8,9);
GO

INSERT INTO Comments (ArticleId, UserId, Content) VALUES
(1, 2, N'Bài viết hay, mình đã thử dùng AI để tóm tắt tài liệu và khá ổn.'),
(1, 3, N'Cần kiểm tra kỹ kết quả AI trả về, đúng như bài nói.'),
(2, 2, N'Điện thoại gập giá vẫn còn cao quá.'),
(5, 3, N'Cảm ơn bài viết, rất hữu ích cho người mới.');
GO

INSERT INTO Bookmarks (UserId, ArticleId) VALUES (2, 1), (2, 5), (3, 4);
GO

INSERT INTO Banners (Title, ImageUrl, LinkUrl, SortOrder) VALUES
(N'Công nghệ mỗi ngày', N'https://picsum.photos/seed/banner1/1920/640', N'/Default.aspx', 1),
(N'Xu hướng AI',        N'https://picsum.photos/seed/banner2/1920/640', N'/Category.aspx?slug=tri-tue-nhan-tao', 2);
GO

INSERT INTO Settings (SettingKey, SettingValue, Description) VALUES
('SiteName',    N'TechNews',                       N'Tên website'),
('SiteSlogan',  N'Tin công nghệ nhanh và gọn',     N'Khẩu hiệu'),
('ContactMail', N'contact@technews.local',         N'Email liên hệ'),
('PageSize',    N'8',                              N'Số bài mỗi trang');
GO

/* =====================================================================
   KIỂM TRA KẾT QUẢ SAU KHI CHẠY SCRIPT
   ===================================================================== */
SELECT 'Roles' AS T, COUNT(*) AS N FROM Roles UNION ALL
SELECT 'Users', COUNT(*) FROM Users UNION ALL
SELECT 'Categories', COUNT(*) FROM Categories UNION ALL
SELECT 'Articles', COUNT(*) FROM Articles UNION ALL
SELECT 'ArticleViewDaily', COUNT(*) FROM ArticleViewDaily UNION ALL
SELECT 'Tags', COUNT(*) FROM Tags UNION ALL
SELECT 'ArticleTags', COUNT(*) FROM ArticleTags UNION ALL
SELECT 'Comments', COUNT(*) FROM Comments UNION ALL
SELECT 'Bookmarks', COUNT(*) FROM Bookmarks UNION ALL
SELECT 'Banners', COUNT(*) FROM Banners UNION ALL
SELECT 'Settings', COUNT(*) FROM Settings;
GO

/* Kiểm tra nhanh thông tin độ dài nội dung sau khi cập nhật */
SELECT ArticleId, Title, LEN(Summary) AS SummaryChars,
       LEN(Content) AS ContentChars, UpdatedAt
FROM dbo.Articles
WHERE Title IN (
    N'AI tạo sinh đang thay đổi cách chúng ta làm việc',
    N'Smartphone gập: xu hướng hay chỉ là sự tò mò?',
    N'Laptop mỏng nhẹ chip ARM: pin trâu có đủ thuyết phục?',
    N'5 thói quen đơn giản để bảo vệ tài khoản trực tuyến',
    N'Lập trình viên nên học gì trong năm tới?',
    N'Cấu hình chơi game 2K mượt với ngân sách vừa phải',
    N'Windows cập nhật mới: những thay đổi đáng chú ý'
)
ORDER BY ArticleId;
GO
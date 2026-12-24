using System;
using System.Collections.Generic;

namespace TechNews.DTO
{
    public class ArticleDTO
    {
        public int ArticleId { get; set; }
        public string Title { get; set; }
        public string Slug { get; set; }
        public string Summary { get; set; }        // mô tả - NVARCHAR(MAX), HTML từ CKEditor
        public string Content { get; set; }        // chi tiết - NVARCHAR(MAX), HTML từ CKEditor
        public string ThumbnailUrl { get; set; }
        public int CategoryId { get; set; }
        public string CategoryName { get; set; }
        public string CategorySlug { get; set; }
        public int AuthorId { get; set; }
        public string AuthorName { get; set; }
        public int Status { get; set; }            // 0 = nháp, 1 = đã đăng
        public bool IsFeatured { get; set; }
        public int ViewCount { get; set; }
        public int ContentLength { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime? UpdatedAt { get; set; }
        public List<string> TagNames { get; set; }
        public List<string> TagSlugs { get; set; }

        public ArticleDTO()
        {
            TagNames = new List<string>();
            TagSlugs = new List<string>();
        }

        /// <summary>Thời gian đọc ước tính (phút), ~1200 ký tự HTML mỗi phút.</summary>
        public int ReadMinutes
        {
            get { return Math.Max(1, (int)Math.Ceiling(ContentLength / 1200.0)); }
        }
    }
}

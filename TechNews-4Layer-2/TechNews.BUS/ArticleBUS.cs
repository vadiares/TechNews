using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Linq;
using TechNews.DAL;
using TechNews.DTO;
using TechNews.Helpers;

namespace TechNews.BUS
{
    public static class ArticleBUS
    {
        // ---------- Đọc ----------
        public static List<ArticleDTO> GetPublished(int page, int pageSize, int? categoryId, int? tagId, string keyword, out int total)
        {
            if (page < 1) page = 1;
            if (pageSize < 1) pageSize = 8;
            return ArticleDAL.GetPublished(page, pageSize, categoryId, tagId, keyword, out total);
        }

        public static List<ArticleDTO> GetTop(int top) { return ArticleDAL.GetTop(top); }

        public static ArticleDTO GetPublishedBySlug(string slug)
        {
            return string.IsNullOrWhiteSpace(slug) ? null : ArticleDAL.GetPublishedBySlug(slug.Trim());
        }

        public static ArticleDTO GetById(int id) { return ArticleDAL.GetById(id); }

        public static List<ArticleDTO> GetForAdmin(string keyword, int? status) { return ArticleDAL.GetForAdmin(keyword, status); }

        /// <summary>Ghi nhận một lượt xem (không để lỗi thống kê làm hỏng trang đọc bài).</summary>
        public static void IncreaseView(int articleId)
        {
            try { ArticleDAL.IncreaseView(articleId); }
            catch (Exception ex) { Trace.TraceError(ex.ToString()); }
        }

        // ---------- Thêm / sửa ----------
        /// <summary>Tách chuỗi "ai, chatgpt" thành các cặp (tên, slug), bỏ trùng, tối đa 10 tag.</summary>
        public static List<KeyValuePair<string, string>> ParseTags(string csv)
        {
            List<KeyValuePair<string, string>> result = new List<KeyValuePair<string, string>>();
            if (string.IsNullOrWhiteSpace(csv)) return result;
            HashSet<string> seen = new HashSet<string>();
            foreach (string raw in csv.Split(new[] { ',', ';' }, StringSplitOptions.RemoveEmptyEntries))
            {
                string name = raw.Trim();
                if (name.Length == 0 || name.Length > 50) continue;
                string slug = SlugHelper.Slugify(name, 60);
                if (slug.Length == 0 || !seen.Add(slug)) continue;
                result.Add(new KeyValuePair<string, string>(name, slug));
            }
            return result;
        }

        private static string UniqueSlug(string title, int excludeId)
        {
            string baseSlug = SlugHelper.Slugify(title, 250);
            if (baseSlug.Length == 0) baseSlug = "bai-viet";
            string slug = baseSlug;
            int i = 2;
            while (ArticleDAL.SlugExists(slug, excludeId)) { slug = baseSlug + "-" + i; i++; }
            return slug;
        }

        public static OperationResult Save(ArticleDTO a, string tagsCsv)
        {
            a.Title = (a.Title ?? "").Trim();
            if (a.Title.Length == 0) return OperationResult.Fail("Tiêu đề không được để trống.");
            if (a.Title.Length > 250) return OperationResult.Fail("Tiêu đề tối đa 250 ký tự.");
            if (a.CategoryId <= 0) return OperationResult.Fail("Hãy chọn chuyên mục.");
            if (a.Status != 0 && a.Status != 1) return OperationResult.Fail("Trạng thái không hợp lệ.");

            a.Content = HtmlSanitizer.Clean(a.Content);
            a.Summary = HtmlSanitizer.Clean(a.Summary);
            if (HtmlSanitizer.StripTags(a.Content).Length == 0 && (a.Content ?? "").IndexOf("<img", StringComparison.OrdinalIgnoreCase) < 0)
                return OperationResult.Fail("Nội dung chi tiết không được để trống.");
            if (HtmlSanitizer.StripTags(a.Summary).Length == 0) a.Summary = null;

            a.ThumbnailUrl = (a.ThumbnailUrl ?? "").Trim();
            if (a.ThumbnailUrl.Length == 0) a.ThumbnailUrl = null;
            else if (!(a.ThumbnailUrl.StartsWith("http://", StringComparison.OrdinalIgnoreCase)
                    || a.ThumbnailUrl.StartsWith("https://", StringComparison.OrdinalIgnoreCase)
                    || a.ThumbnailUrl.StartsWith("~/") || (a.ThumbnailUrl.StartsWith("/") && !a.ThumbnailUrl.StartsWith("//"))))
                return OperationResult.Fail("Đường dẫn ảnh đại diện phải bắt đầu bằng http://, https:// hoặc /.");
            else if (a.ThumbnailUrl.Length > 500) return OperationResult.Fail("Đường dẫn ảnh đại diện quá dài.");

            List<KeyValuePair<string, string>> tags = ParseTags(tagsCsv);
            if (tags.Count > 10) return OperationResult.Fail("Mỗi bài viết tối đa 10 tag.");

            try
            {
                if (a.ArticleId == 0)
                {
                    a.Slug = UniqueSlug(a.Title, 0);
                    int id = ArticleDAL.Insert(a, tags);
                    return OperationResult.Success("Đã thêm bài viết.", id);
                }

                ArticleDTO old = ArticleDAL.GetById(a.ArticleId);
                if (old == null) return OperationResult.Fail("Không tìm thấy bài viết.");
                ArticleDAL.Update(a, tags);       // giữ nguyên slug để đường dẫn cũ không bị hỏng
                return OperationResult.Success("Đã cập nhật bài viết.", a.ArticleId);
            }
            catch (SqlException ex)
            {
                Trace.TraceError(ex.ToString());
                if (ex.Number == 2627 || ex.Number == 2601) return OperationResult.Fail("Đường dẫn bài viết bị trùng, hãy đổi tiêu đề.");
                return OperationResult.Fail("Lỗi cơ sở dữ liệu, bài viết chưa được lưu. Vui lòng thử lại.");
            }
        }

        public static OperationResult Delete(int id)
        {
            try
            {
                ArticleDAL.Delete(id);
                return OperationResult.Success("Đã xóa bài viết.");
            }
            catch (SqlException ex)
            {
                Trace.TraceError(ex.ToString());
                return OperationResult.Fail("Không xóa được bài viết.");
            }
        }

        // ---------- Lưu bài ----------
        public static bool IsBookmarked(int userId, int articleId) { return ArticleDAL.IsBookmarked(userId, articleId); }

        public static bool ToggleBookmark(int userId, int articleId)
        {
            if (ArticleDAL.IsBookmarked(userId, articleId)) { ArticleDAL.RemoveBookmark(userId, articleId); return false; }
            ArticleDAL.AddBookmark(userId, articleId);
            return true;
        }

        public static List<ArticleDTO> GetBookmarked(int userId) { return ArticleDAL.GetBookmarked(userId); }
    }
}

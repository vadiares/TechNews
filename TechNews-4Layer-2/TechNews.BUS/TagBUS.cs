using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Diagnostics;
using TechNews.DAL;
using TechNews.DTO;
using TechNews.Helpers;

namespace TechNews.BUS
{
    public static class TagBUS
    {
        public static List<TagDTO> GetAll() { return TagDAL.GetAll(); }
        public static List<TagDTO> GetPopular(int top) { return TagDAL.GetPopular(top); }
        public static TagDTO GetById(int id) { return TagDAL.GetById(id); }
        public static TagDTO GetBySlug(string slug) { return string.IsNullOrWhiteSpace(slug) ? null : TagDAL.GetBySlug(slug.Trim()); }

        public static OperationResult Save(TagDTO t)
        {
            t.TagName = (t.TagName ?? "").Trim();
            if (t.TagName.Length == 0) return OperationResult.Fail("Tên tag không được để trống.");
            if (t.TagName.Length > 50) return OperationResult.Fail("Tên tag tối đa 50 ký tự.");
            if (t.TagName.Contains(",") || t.TagName.Contains("|")) return OperationResult.Fail("Tên tag không được chứa dấu phẩy hoặc dấu |.");

            string slug = SlugHelper.Slugify(t.TagName, 60);
            if (slug.Length == 0) return OperationResult.Fail("Tên tag không hợp lệ.");
            if (TagDAL.SlugExists(slug, t.TagId)) return OperationResult.Fail("Đã có tag trùng tên.");
            t.Slug = slug;

            try
            {
                if (t.TagId == 0) return OperationResult.Success("Đã thêm tag.", TagDAL.Insert(t));
                TagDAL.Update(t);
                return OperationResult.Success("Đã cập nhật tag.", t.TagId);
            }
            catch (SqlException ex)
            {
                if (ex.Number == 2627 || ex.Number == 2601) return OperationResult.Fail("Tag đã tồn tại.");
                Trace.TraceError(ex.ToString());
                return OperationResult.Fail("Lỗi cơ sở dữ liệu, vui lòng thử lại.");
            }
        }

        public static OperationResult Delete(int id)
        {
            try
            {
                TagDAL.Delete(id);
                return OperationResult.Success("Đã xóa tag (và gỡ khỏi các bài viết liên quan).");
            }
            catch (SqlException ex)
            {
                Trace.TraceError(ex.ToString());
                return OperationResult.Fail("Không xóa được tag.");
            }
        }
    }
}

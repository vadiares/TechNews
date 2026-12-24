using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Diagnostics;
using TechNews.DAL;
using TechNews.DTO;
using TechNews.Helpers;

namespace TechNews.BUS
{
    public static class CategoryBUS
    {
        public static List<CategoryDTO> GetAll(bool activeOnly) { return CategoryDAL.GetAll(activeOnly); }
        public static CategoryDTO GetById(int id) { return CategoryDAL.GetById(id); }
        public static CategoryDTO GetBySlug(string slug) { return string.IsNullOrWhiteSpace(slug) ? null : CategoryDAL.GetBySlug(slug.Trim()); }

        public static OperationResult Save(CategoryDTO c)
        {
            c.CategoryName = (c.CategoryName ?? "").Trim();
            if (c.CategoryName.Length == 0) return OperationResult.Fail("Tên chuyên mục không được để trống.");
            if (c.CategoryName.Length > 100) return OperationResult.Fail("Tên chuyên mục tối đa 100 ký tự.");
            if (!string.IsNullOrEmpty(c.Description) && c.Description.Length > 300) return OperationResult.Fail("Mô tả tối đa 300 ký tự.");

            string slug = SlugHelper.Slugify(c.CategoryName);
            if (slug.Length == 0) return OperationResult.Fail("Tên chuyên mục không hợp lệ.");
            if (CategoryDAL.SlugExists(slug, c.CategoryId)) return OperationResult.Fail("Đã có chuyên mục trùng tên (hoặc trùng đường dẫn).");
            c.Slug = slug;

            try
            {
                if (c.CategoryId == 0)
                {
                    int id = CategoryDAL.Insert(c);
                    return OperationResult.Success("Đã thêm chuyên mục.", id);
                }
                CategoryDAL.Update(c);
                return OperationResult.Success("Đã cập nhật chuyên mục.", c.CategoryId);
            }
            catch (SqlException ex)
            {
                if (ex.Number == 2627 || ex.Number == 2601) return OperationResult.Fail("Tên chuyên mục đã tồn tại.");
                Trace.TraceError(ex.ToString());
                return OperationResult.Fail("Lỗi cơ sở dữ liệu, vui lòng thử lại.");
            }
        }

        public static OperationResult Delete(int id)
        {
            CategoryDTO c = CategoryDAL.GetById(id);
            if (c == null) return OperationResult.Fail("Không tìm thấy chuyên mục.");
            if (c.ArticleCount > 0)
                return OperationResult.Fail("Chuyên mục đang có " + c.ArticleCount + " bài viết, hãy chuyển bài sang chuyên mục khác hoặc tắt hiển thị thay vì xóa.");
            try
            {
                CategoryDAL.Delete(id);
                return OperationResult.Success("Đã xóa chuyên mục.");
            }
            catch (SqlException ex)
            {
                Trace.TraceError(ex.ToString());
                return OperationResult.Fail("Không xóa được chuyên mục.");
            }
        }
    }
}

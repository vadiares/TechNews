using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Diagnostics;
using TechNews.DAL;
using TechNews.DTO;

namespace TechNews.BUS
{
    public static class BannerBUS
    {
        public static List<BannerDTO> GetAll(bool activeOnly) { return BannerDAL.GetAll(activeOnly); }
        public static BannerDTO GetById(int id) { return BannerDAL.GetById(id); }

        private static bool ValidUrl(string u, bool allowEmpty)
        {
            if (string.IsNullOrWhiteSpace(u)) return allowEmpty;
            return u.StartsWith("http://", StringComparison.OrdinalIgnoreCase) || u.StartsWith("https://", StringComparison.OrdinalIgnoreCase)
                || u.StartsWith("~/") || (u.StartsWith("/") && !u.StartsWith("//"));
        }

        public static OperationResult Save(BannerDTO b)
        {
            b.Title = (b.Title ?? "").Trim();
            b.ImageUrl = (b.ImageUrl ?? "").Trim();
            b.LinkUrl = (b.LinkUrl ?? "").Trim();
            if (b.Title.Length == 0) return OperationResult.Fail("Tiêu đề banner không được để trống.");
            if (b.Title.Length > 150) return OperationResult.Fail("Tiêu đề banner tối đa 150 ký tự.");
            if (!ValidUrl(b.ImageUrl, false)) return OperationResult.Fail("Hãy nhập đường dẫn ảnh hợp lệ (http://, https:// hoặc /) hoặc tải ảnh lên.");
            if (!ValidUrl(b.LinkUrl, true)) return OperationResult.Fail("Liên kết banner phải bắt đầu bằng http://, https:// hoặc /.");
            if (b.ImageUrl.Length > 500 || b.LinkUrl.Length > 500) return OperationResult.Fail("Đường dẫn tối đa 500 ký tự.");
            if (b.LinkUrl.Length == 0) b.LinkUrl = null;

            try
            {
                if (b.BannerId == 0) return OperationResult.Success("Đã thêm banner.", BannerDAL.Insert(b));
                BannerDAL.Update(b);
                return OperationResult.Success("Đã cập nhật banner.", b.BannerId);
            }
            catch (SqlException ex)
            {
                Trace.TraceError(ex.ToString());
                return OperationResult.Fail("Lỗi cơ sở dữ liệu, vui lòng thử lại.");
            }
        }

        public static OperationResult Delete(int id)
        {
            try { BannerDAL.Delete(id); return OperationResult.Success("Đã xóa banner."); }
            catch (SqlException ex) { Trace.TraceError(ex.ToString()); return OperationResult.Fail("Không xóa được banner."); }
        }
    }
}

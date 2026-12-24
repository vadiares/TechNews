using System;
using System.IO;
using System.Web;
using System.Web.Hosting;

namespace TechNews.Helpers
{
    /// <summary>Lưu ảnh tải lên vào ~/Uploads/{folder}/{yyyyMM}/ với tên ngẫu nhiên; kiểm tra đuôi tệp, dung lượng và chữ ký (magic bytes).</summary>
    public static class UploadHelper
    {
        public const int MaxBytes = 5 * 1024 * 1024;
        private static readonly string[] Allowed = { ".jpg", ".jpeg", ".png", ".gif", ".webp" };

        public static string SaveImage(HttpPostedFile file, string folder, out string error)
        {
            error = null;
            if (file == null || file.ContentLength == 0) { error = "Chưa chọn tệp ảnh."; return null; }
            if (file.ContentLength > MaxBytes) { error = "Ảnh tối đa 5 MB."; return null; }

            string ext = Path.GetExtension(file.FileName ?? "").ToLowerInvariant();
            if (Array.IndexOf(Allowed, ext) < 0) { error = "Chỉ chấp nhận ảnh .jpg, .jpeg, .png, .gif, .webp."; return null; }

            byte[] head = new byte[12];
            file.InputStream.Position = 0;
            int n = file.InputStream.Read(head, 0, head.Length);
            file.InputStream.Position = 0;
            if (!LooksLikeImage(head, n)) { error = "Tệp không phải là ảnh hợp lệ."; return null; }

            string rel = "~/Uploads/" + folder + "/" + DateTime.Now.ToString("yyyyMM");
            string dir = HostingEnvironment.MapPath(rel);
            Directory.CreateDirectory(dir);
            string name = Guid.NewGuid().ToString("N") + ext;
            file.SaveAs(Path.Combine(dir, name));
            return rel + "/" + name;
        }

        private static bool LooksLikeImage(byte[] h, int n)
        {
            if (n < 12) return false;
            if (h[0] == 0xFF && h[1] == 0xD8 && h[2] == 0xFF) return true;                                   // JPEG
            if (h[0] == 0x89 && h[1] == 0x50 && h[2] == 0x4E && h[3] == 0x47) return true;                   // PNG
            if (h[0] == 0x47 && h[1] == 0x49 && h[2] == 0x46 && h[3] == 0x38) return true;                   // GIF
            if (h[0] == 0x52 && h[1] == 0x49 && h[2] == 0x46 && h[3] == 0x46 &&
                h[8] == 0x57 && h[9] == 0x45 && h[10] == 0x42 && h[11] == 0x50) return true;                 // WEBP
            return false;
        }
    }
}

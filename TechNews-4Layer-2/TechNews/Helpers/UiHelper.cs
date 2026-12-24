using System;
using System.Web;
using System.Web.UI.WebControls;

namespace TechNews.Helpers
{
    public static class UiHelper
    {
        private static readonly string[] CatColors =
            { "#2563eb", "#dc2626", "#059669", "#db2777", "#7c3aed", "#b45309", "#0891b2", "#4d7c0f" };

        public static string CatColor(object categoryId)
        {
            int id;
            if (categoryId == null || !int.TryParse(categoryId.ToString(), out id)) id = 0;
            return CatColors[Math.Abs(id) % CatColors.Length];
        }

        /// <summary>Hiển thị thông báo kiểu Bootstrap alert vào một Literal. type: success|danger|warning|info</summary>
        public static void Alert(Literal lit, string message, string type)
        {
            lit.Text = "<div class=\"alert alert-" + type + " alert-dismissible fade show\" role=\"alert\">"
                     + HttpUtility.HtmlEncode(message)
                     + "<button type=\"button\" class=\"btn-close\" data-bs-dismiss=\"alert\"></button></div>";
        }

        /// <summary>"~/Uploads/a.jpg" -> "/Uploads/a.jpg"; URL tuyệt đối giữ nguyên.</summary>
        public static string Url(string u)
        {
            if (string.IsNullOrWhiteSpace(u)) return "";
            if (u.StartsWith("~/")) return VirtualPathUtility.ToAbsolute(u);
            return u;
        }

        public static string Truncate(string text, int max)
        {
            if (string.IsNullOrEmpty(text) || text.Length <= max) return text ?? "";
            return text.Substring(0, max).TrimEnd() + "…";
        }

        public static string Date(object d)
        {
            return d is DateTime ? ((DateTime)d).ToString("dd/MM/yyyy") : "";
        }

        public static string DateTimeText(object d)
        {
            return d is DateTime ? ((DateTime)d).ToString("dd/MM/yyyy HH:mm") : "";
        }

        /// <summary>Thẻ ảnh đại diện (hoặc khung giữ chỗ nếu chưa có ảnh).</summary>
        public static string Thumb(object url, object alt)
        {
            string u = Url(url as string);
            if (u.Length == 0) return "<div class=\"thumb-empty\"><i class=\"bi bi-image\"></i></div>";
            return "<img class=\"thumb-img\" loading=\"lazy\" src=\"" + HttpUtility.HtmlAttributeEncode(u)
                 + "\" alt=\"" + HttpUtility.HtmlAttributeEncode(alt as string ?? "") + "\" />";
        }
    }
}

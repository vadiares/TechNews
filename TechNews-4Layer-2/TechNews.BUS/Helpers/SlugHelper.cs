using System.Globalization;
using System.Text;
using System.Text.RegularExpressions;

namespace TechNews.Helpers
{
    public static class SlugHelper
    {
        /// <summary>"Trí tuệ nhân tạo" -> "tri-tue-nhan-tao"</summary>
        public static string Slugify(string text, int maxLength = 120)
        {
            if (string.IsNullOrWhiteSpace(text)) return "";
            string s = text.Trim().ToLowerInvariant().Replace('đ', 'd');
            string normalized = s.Normalize(NormalizationForm.FormD);
            StringBuilder sb = new StringBuilder();
            foreach (char c in normalized)
            {
                if (CharUnicodeInfo.GetUnicodeCategory(c) != UnicodeCategory.NonSpacingMark) sb.Append(c);
            }
            s = Regex.Replace(sb.ToString(), "[^a-z0-9]+", "-").Trim('-');
            if (s.Length > maxLength) s = s.Substring(0, maxLength).Trim('-');
            return s;
        }
    }
}

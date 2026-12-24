using System.Net;
using System.Text.RegularExpressions;

namespace TechNews.Helpers
{
    public static class HtmlSanitizer
    {
        /// <summary>
        /// Làm sạch HTML do CKEditor gửi lên: bỏ script/iframe/style, thuộc tính on*, liên kết javascript:.
        /// (Bộ lọc cơ bản cho bài tập; dự án thật nên dùng thư viện như HtmlSanitizer.)
        /// </summary>
        public static string Clean(string html)
        {
            if (string.IsNullOrEmpty(html)) return html;
            RegexOptions o = RegexOptions.IgnoreCase | RegexOptions.Singleline;
            html = Regex.Replace(html, @"<\s*(script|iframe|object|embed|style)\b[^>]*>.*?<\s*/\s*\1\s*>", "", o);
            html = Regex.Replace(html, @"<\s*/?\s*(script|iframe|object|embed|style|link|meta)\b[^>]*>", "", o);
            html = Regex.Replace(html, @"\son\w+\s*=\s*(""[^""]*""|'[^']*'|[^\s>]+)", "", o);
            html = Regex.Replace(html, @"(href|src)\s*=\s*([""'])\s*javascript:[^""']*\2", "$1=$2#$2", o);
            return html.Trim();
        }

        /// <summary>Bỏ thẻ HTML, trả về văn bản thuần.</summary>
        public static string StripTags(string html)
        {
            if (string.IsNullOrEmpty(html)) return "";
            string t = Regex.Replace(html, @"<[^>]*>", " ");
            t = WebUtility.HtmlDecode(t);
            return Regex.Replace(t, @"\s+", " ").Trim();
        }
    }
}

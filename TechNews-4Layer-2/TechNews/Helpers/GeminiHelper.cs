using System;
using System.Collections;
using System.Collections.Generic;
using System.Configuration;
using System.IO;
using System.Net;
using System.Text;
using System.Text.RegularExpressions;
using System.Web;
using System.Web.Script.Serialization;

namespace TechNews.Helpers
{
    public static class GeminiHelper
    {
        // Gửi câu lệnh (prompt) lên Gemini, trả về câu trả lời dạng chữ. Lỗi thì ném Exception.
        public static string Ask(string prompt)
        {
            string key = ConfigurationManager.AppSettings["GeminiApiKey"];
            string model = ConfigurationManager.AppSettings["GeminiModel"];
            if (string.IsNullOrWhiteSpace(key)) throw new InvalidOperationException("Chưa có API key.");

            var json = new JavaScriptSerializer();
            string body = json.Serialize(new { contents = new[] { new { parts = new[] { new { text = prompt } } } } });
            byte[] data = Encoding.UTF8.GetBytes(body);

            var req = (HttpWebRequest)WebRequest.Create(
                "https://generativelanguage.googleapis.com/v1beta/models/" + model + ":generateContent");
            req.Method = "POST";
            req.ContentType = "application/json";
            req.Headers["x-goog-api-key"] = key;
            req.Timeout = 90000;   // chờ tối đa 90 giây

            using (Stream s = req.GetRequestStream()) s.Write(data, 0, data.Length);

            using (var res = req.GetResponse())
            using (var reader = new StreamReader(res.GetResponseStream(), Encoding.UTF8))
            {
                // Câu trả lời nằm ở: candidates[0].content.parts[].text
                var root = json.Deserialize<Dictionary<string, object>>(reader.ReadToEnd());
                var first = (Dictionary<string, object>)((IList)root["candidates"])[0];
                var content = (Dictionary<string, object>)first["content"];
                var answer = new StringBuilder();
                foreach (Dictionary<string, object> part in (IList)content["parts"])
                    if (part.ContainsKey("text")) answer.Append(part["text"]);
                return answer.ToString().Trim();
            }
        }

        // Lấy nội dung lỗi thật (kể cả phần Google trả về) để dễ sửa
        public static string ErrorText(Exception ex)
        {
            var web = ex as WebException;
            if (web != null && web.Response != null)
                using (var reader = new StreamReader(web.Response.GetResponseStream()))
                    return web.Message + " " + reader.ReadToEnd();
            return ex.GetType().Name + ": " + ex.Message;
        }

        // Bỏ thẻ HTML và cắt bớt cho ngắn trước khi gửi đi
        public static string PlainText(string html)
        {
            string text = HttpUtility.HtmlDecode(Regex.Replace(html ?? "", "<[^>]+>", " ")).Trim();
            return text.Length > 6000 ? text.Substring(0, 6000) : text;
        }

        // Đóng khung kết quả, mã hóa HTML để chống XSS
        public static string Box(string answer)
        {
            return "<div class=\"alert alert-info mt-2\" style=\"white-space:pre-line\">" + HttpUtility.HtmlEncode(answer)
                + "\n<small>Nội dung do AI tạo, có thể chưa chính xác.</small></div>";
        }
    }
}

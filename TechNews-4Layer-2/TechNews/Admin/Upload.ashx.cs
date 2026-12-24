using System.Web;
using System.Web.Script.Serialization;
using TechNews.Helpers;

namespace TechNews.Admin
{
    /// <summary>Nhận ảnh từ CKEditor 5 (SimpleUploadAdapter, trường "upload"), trả về {"url": "..."}.</summary>
    public class Upload : IHttpHandler
    {
        public bool IsReusable { get { return false; } }

        public void ProcessRequest(HttpContext ctx)
        {
            ctx.Response.ContentType = "application/json";
            ctx.Response.Cache.SetCacheability(HttpCacheability.NoCache);

            SessionUser u = AuthHelper.Current;
            if (u == null || !u.IsStaff) { Fail(ctx, "Bạn không có quyền tải ảnh lên."); return; }
            if (ctx.Request.HttpMethod != "POST" || ctx.Request.Headers["X-Requested-With"] != "XMLHttpRequest")
            { Fail(ctx, "Yêu cầu không hợp lệ."); return; }
            if (ctx.Request.Files.Count == 0) { Fail(ctx, "Không có tệp nào được gửi."); return; }

            string err;
            string rel = UploadHelper.SaveImage(ctx.Request.Files[0], "content", out err);
            if (rel == null) { Fail(ctx, err); return; }

            ctx.Response.Write(new JavaScriptSerializer().Serialize(new { url = VirtualPathUtility.ToAbsolute(rel) }));
        }

        // CKEditor đọc lỗi từ {"error":{"message":"..."}} (trả HTTP 200 để hiện đúng thông báo)
        private static void Fail(HttpContext ctx, string message)
        {
            ctx.Response.Write(new JavaScriptSerializer().Serialize(new { error = new { message = message } }));
        }
    }
}

using System;
using System.Web;
using System.Web.UI;

namespace TechNews.Helpers
{
    /// <summary>Lớp cơ sở cho mọi trang trong thư mục Admin: chặn truy cập trái phép theo vai trò.</summary>
    public class AdminBasePage : Page
    {
        /// <summary>Trang chỉ dành cho Admin (người dùng, banner, cấu hình).</summary>
        protected virtual bool AdminOnly { get { return false; } }

        protected SessionUser CurrentUser { get { return AuthHelper.Current; } }

        protected override void OnInit(EventArgs e)
        {
            SessionUser u = AuthHelper.Current;
            if (u == null || !u.IsStaff)
            {
                Response.Redirect("~/Login.aspx?ReturnUrl=" + Server.UrlEncode(Request.RawUrl), true);
                return;
            }
            if (AdminOnly && !u.IsAdmin)
            {
                Response.Redirect("~/Admin/Default.aspx?denied=1", true);
                return;
            }
            Response.Cache.SetCacheability(HttpCacheability.NoCache);   // không cho back-button xem lại sau khi đăng xuất
            Response.Cache.SetNoStore();
            base.OnInit(e);
        }
    }
}

using System;
using System.Web;
using System.Web.Security;
using TechNews.DTO;

namespace TechNews.Helpers
{
    public class SessionUser
    {
        public int UserId { get; set; }
        public string Username { get; set; }
        public string FullName { get; set; }
        public string Role { get; set; }
        public bool IsAdmin { get { return Role == "Admin"; } }
        public bool IsEditor { get { return Role == "Editor"; } }
        public bool IsStaff { get { return IsAdmin || IsEditor; } }
    }

    public static class AuthHelper
    {
        /// <summary>Người dùng đang đăng nhập (null nếu chưa đăng nhập).</summary>
        public static SessionUser Current
        {
            get
            {
                HttpContext ctx = HttpContext.Current;
                if (ctx == null || ctx.User == null) return null;
                FormsIdentity id = ctx.User.Identity as FormsIdentity;
                if (id == null || !id.IsAuthenticated || id.Ticket == null) return null;

                string[] p = (id.Ticket.UserData ?? "").Split(new[] { '|' }, 3);
                int uid;
                if (p.Length < 3 || !int.TryParse(p[0], out uid)) return null;
                return new SessionUser { UserId = uid, Username = id.Name, Role = p[1], FullName = p[2] };
            }
        }

        /// <summary>Tạo vé Forms Authentication, UserData = "UserId|Role|FullName".</summary>
        public static void SignIn(UserDTO u, bool remember)
        {
            string data = u.UserId + "|" + u.RoleName + "|" + u.FullName;
            DateTime expire = DateTime.Now.AddMinutes(remember ? 60 * 24 * 7 : 60);
            FormsAuthenticationTicket ticket = new FormsAuthenticationTicket(
                1, u.Username, DateTime.Now, expire, remember, data, FormsAuthentication.FormsCookiePath);

            HttpCookie cookie = new HttpCookie(FormsAuthentication.FormsCookieName, FormsAuthentication.Encrypt(ticket));
            cookie.HttpOnly = true;
            cookie.Secure = FormsAuthentication.RequireSSL;
            if (remember) cookie.Expires = expire;
            HttpContext.Current.Response.Cookies.Add(cookie);
        }

        public static void SignOut()
        {
            FormsAuthentication.SignOut();
            HttpContext.Current.Session.Abandon();
        }

        public static string SafeReturnUrl(string url, string fallback)
        {
            if (string.IsNullOrWhiteSpace(url)) return fallback;
            if (url.StartsWith("/") && !url.StartsWith("//") && !url.StartsWith("/\\")) return url;
            return fallback;
        }
    }
}

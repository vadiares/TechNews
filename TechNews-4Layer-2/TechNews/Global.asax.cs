using System;
using System.Diagnostics;
using System.Security.Principal;
using System.Web;
using System.Web.Security;

namespace TechNews
{
    public class Global : HttpApplication
    {
        /// <summary>
        /// Gắn vai trò (Admin / Editor / User) từ vé Forms Authentication vào HttpContext.User
        /// để dùng được User.IsInRole(...) và cấu hình authorization trong Web.config.
        /// </summary>
        protected void Application_AuthenticateRequest(object sender, EventArgs e)
        {
            HttpContext ctx = HttpContext.Current;
            FormsIdentity identity = ctx.User != null ? ctx.User.Identity as FormsIdentity : null;
            if (identity == null || !identity.IsAuthenticated || identity.Ticket == null) return;

            string[] parts = (identity.Ticket.UserData ?? "").Split(new[] { '|' }, 3);
            string role = parts.Length >= 2 ? parts[1] : "User";
            ctx.User = new GenericPrincipal(identity, new[] { role });
        }

        protected void Application_Error(object sender, EventArgs e)
        {
            Exception ex = Server.GetLastError();
            if (ex != null) Trace.TraceError(ex.ToString());
        }
    }
}

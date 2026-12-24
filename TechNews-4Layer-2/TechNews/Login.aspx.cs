using System;
using System.Web.UI;
using TechNews.BUS;
using TechNews.DTO;
using TechNews.Helpers;

namespace TechNews
{
    public partial class LoginPage : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack && AuthHelper.Current != null)
                Response.Redirect(TargetUrl(AuthHelper.Current.IsStaff));
        }

        private string TargetUrl(bool isStaff)
        {
            string fallback = ResolveUrl(isStaff ? "~/Admin/Default.aspx" : "~/Default.aspx");
            string url = AuthHelper.SafeReturnUrl(Request.QueryString["ReturnUrl"], fallback);
            // Người dùng thường bị chặn ở /Admin sẽ bị đẩy về đây: không quay lại Admin nữa (tránh vòng lặp chuyển hướng)
            if (!isStaff && url.IndexOf("/admin", StringComparison.OrdinalIgnoreCase) >= 0) return fallback;
            return url;
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            Page.Validate("Login");
            if (!Page.IsValid) return;

            string error;
            UserDTO u = UserBUS.Login(txtUsername.Text, txtPassword.Text, out error);
            if (u == null)
            {
                UiHelper.Alert(litMsg, error, "danger");
                return;
            }

            AuthHelper.SignIn(u, chkRemember.Checked);
            Response.Redirect(TargetUrl(u.RoleName == "Admin" || u.RoleName == "Editor"), false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}

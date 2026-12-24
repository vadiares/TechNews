using System;
using System.Text;
using System.Web;
using System.Web.UI;
using TechNews.Helpers;

namespace TechNews.Admin
{
    public partial class AdminMaster : MasterPage
    {
        private struct NavItem
        {
            public string File, Title, Icon; public bool AdminOnly; public string[] Also;
            public NavItem(string file, string title, string icon, bool adminOnly, params string[] also)
            { File = file; Title = title; Icon = icon; AdminOnly = adminOnly; Also = also; }
        }

        private static readonly NavItem[] ContentItems =
        {
            new NavItem("Default.aspx", "Dashboard", "bi-speedometer2", false),
            new NavItem("Articles.aspx", "Bài viết", "bi-journal-text", false, "ArticleEdit.aspx"),
            new NavItem("Categories.aspx", "Chuyên mục", "bi-folder2", false),
            new NavItem("Tags.aspx", "Tag", "bi-tags", false),
            new NavItem("Comments.aspx", "Bình luận", "bi-chat-left-text", false),
            new NavItem("Reports.aspx", "Báo cáo", "bi-bar-chart-line", false),
        };

        private static readonly NavItem[] SystemItems =
        {
            new NavItem("Users.aspx", "Người dùng &amp; phân quyền", "bi-people", true),
            new NavItem("Banners.aspx", "Banner", "bi-images", true),
            new NavItem("Settings.aspx", "Cấu hình site", "bi-gear", true),
        };

        protected void Page_Load(object sender, EventArgs e)
        {
            SessionUser u = AuthHelper.Current;
            if (u == null) return;

            StringBuilder sb = new StringBuilder();
            sb.Append("<div class=\"side-label\">NỘI DUNG</div><nav class=\"side-nav\">");
            foreach (NavItem n in ContentItems) sb.Append(Link(n));
            sb.Append("</nav>");
            if (u.IsAdmin)
            {
                sb.Append("<div class=\"side-label\">HỆ THỐNG (CHỈ ADMIN)</div><nav class=\"side-nav\">");
                foreach (NavItem n in SystemItems) sb.Append(Link(n));
                sb.Append("</nav>");
            }
            litNav.Text = sb.ToString();
            litUser.Text = "<b>" + HttpUtility.HtmlEncode(u.FullName) + "</b><span class=\"role-chip\">" + HttpUtility.HtmlEncode(u.Role) + "</span>";
        }

        protected void Page_PreRender(object sender, EventArgs e)
        {
            Page.Title = string.IsNullOrWhiteSpace(Page.Title) ? "Quản trị" : Page.Title + " - Quản trị";
        }

        private string Link(NavItem n)
        {
            string path = Request.Path;
            bool active = path.EndsWith("/" + n.File, StringComparison.OrdinalIgnoreCase);
            if (!active && n.Also != null)
                foreach (string a in n.Also) if (path.EndsWith("/" + a, StringComparison.OrdinalIgnoreCase)) active = true;
            return "<a class=\"side-link" + (active ? " active" : "") + "\" href=\"" + ResolveUrl("~/Admin/" + n.File) + "\"><i class=\"bi " + n.Icon + "\"></i> " + n.Title + "</a>";
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            AuthHelper.SignOut();
            Response.Redirect("~/Login.aspx");
        }
    }
}

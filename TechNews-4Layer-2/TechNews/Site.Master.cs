using System;
using System.Web;
using System.Web.UI;
using TechNews.BUS;
using TechNews.Helpers;

namespace TechNews
{
    public partial class SiteMaster : MasterPage
    {
        protected int HotSeconds = 30;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            try
            {
                var hot = ArticleBUS.GetTop(8);
                rptHot.DataSource = hot;
                rptHot.DataBind();
                rptHotCopy.DataSource = hot;     // bản sao thứ hai để chữ chạy nối liền, không bị ngắt quãng
                rptHotCopy.DataBind();
                HotSeconds = Math.Max(20, hot.Count * 7);   // càng nhiều tin càng chạy chậm lại cho dễ đọc
                var cats = CategoryBUS.GetAll(true);
                rptNav.DataSource = cats;
                rptNav.DataBind();
                rptFooterCats.DataSource = cats;
                rptFooterCats.DataBind();
                litYear.Text = DateTime.Now.Year.ToString();

                litFooterName.Text = HttpUtility.HtmlEncode(SettingBUS.Get("SiteName", "TechNews"));
                litSlogan.Text = HttpUtility.HtmlEncode(SettingBUS.Get("SiteSlogan", ""));
                string mail = SettingBUS.Get("ContactMail", "");
                litMail.Text = mail.Length == 0 ? "" : "<a href=\"mailto:" + HttpUtility.HtmlAttributeEncode(mail) + "\">" + HttpUtility.HtmlEncode(mail) + "</a>";
            }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.TraceError(ex.ToString());   // lỗi nạp menu không làm hỏng cả trang
            }

            SessionUser u = AuthHelper.Current;
            phGuest.Visible = u == null;
            phUser.Visible = u != null;
            if (u != null)
            {
                litUserName.Text = HttpUtility.HtmlEncode(u.FullName);
                phAdminLink.Visible = u.IsStaff;
            }

            string q = Request.QueryString["q"];
            if (!string.IsNullOrWhiteSpace(q)) txtSearch.Text = q;
        }

        protected void Page_PreRender(object sender, EventArgs e)
        {
            string name = SettingBUS.Get("SiteName", "TechNews");
            Page.Title = string.IsNullOrWhiteSpace(Page.Title) ? name : Page.Title + " - " + name;
        }

        /// <summary>Mục "Tất cả" sáng lên khi đang ở trang chủ (không lọc chuyên mục/tag/từ khóa).</summary>
        protected string AllActive()
        {
            bool filtered = !string.IsNullOrEmpty(Request.QueryString["cat"]) || !string.IsNullOrEmpty(Request.QueryString["tag"])
                         || !string.IsNullOrEmpty(Request.QueryString["q"]);
            string path = Request.Path;
            bool home = path.EndsWith("/") || path.EndsWith("/Default.aspx", StringComparison.OrdinalIgnoreCase);
            return home && !filtered ? "active" : "";
        }

        protected string NavActive(object slug)
        {
            return string.Equals(Request.QueryString["cat"], Convert.ToString(slug), StringComparison.OrdinalIgnoreCase) ? "active" : "";
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            string q = (txtSearch.Text ?? "").Trim();
            Response.Redirect(q.Length == 0 ? "~/Default.aspx" : "~/Default.aspx?q=" + Server.UrlEncode(q));
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            AuthHelper.SignOut();
            Response.Redirect("~/Default.aspx");
        }
    }
}

using System;
using System.Linq;
using TechNews.BUS;
using TechNews.DTO;
using TechNews.Helpers;

namespace TechNews.Admin
{
    public partial class DashboardPage : AdminBasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            if (Request.QueryString["denied"] == "1")
                UiHelper.Alert(litMsg, "Bạn không có quyền truy cập chức năng đó (chỉ dành cho Admin).", "warning");

            try
            {
                OverviewDTO o = ReportBUS.GetOverview(7);
                litViews.Text = o.Views.ToString("N0");
                litComments.Text = o.Comments.ToString("N0");
                litPublished.Text = o.Published.ToString("N0");
                litPublishedSub.Text = o.Categories + " chuyên mục · " + o.Drafts + " bản nháp";
                litUsers.Text = o.Users.ToString("N0");
                litUsersSub.Text = o.Staff + " Admin/Editor · còn lại User";

                rptArticles.DataSource = ArticleBUS.GetForAdmin(null, null).Take(6).ToList();
                rptArticles.DataBind();
                rptComments.DataSource = CommentBUS.GetLatest(6);
                rptComments.DataBind();
            }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.TraceError(ex.ToString());
                UiHelper.Alert(litMsg, "Không tải được số liệu tổng quan.", "danger");
            }
        }
    }
}

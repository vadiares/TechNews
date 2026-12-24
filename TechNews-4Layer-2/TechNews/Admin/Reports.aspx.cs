using System;
using System.Linq;
using System.Text;
using System.Web.Script.Serialization;
using System.Web.UI.WebControls;
using TechNews.BUS;
using TechNews.DTO;
using TechNews.Helpers;

namespace TechNews.Admin
{
    public partial class ReportsPage : AdminBasePage
    {
        private int Days
        {
            get { object o = ViewState["days"]; return o == null ? 14 : (int)o; }
            set { ViewState["days"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) Days = 14;
            RenderReport();
        }

        protected void lnkRange_Command(object sender, CommandEventArgs e)
        {
            int d;
            if (int.TryParse(Convert.ToString(e.CommandArgument), out d) && (d == 14 || d == 30 || d == 90))
            {
                Days = d;
                RenderReport();
            }
        }

        private void RenderReport()
        {
            int days = Days;
            try
            {
                lnk14.CssClass = "btn btn-outline-dark" + (days == 14 ? " active" : "");
                lnk30.CssClass = "btn btn-outline-dark" + (days == 30 ? " active" : "");
                lnk90.CssClass = "btn btn-outline-dark" + (days == 90 ? " active" : "");
                litRange.Text = days.ToString();
                litViewsDays.Text = days.ToString();

                OverviewDTO o = ReportBUS.GetOverview(days);
                litViews.Text = o.Views.ToString("N0");
                litComments.Text = o.Comments.ToString("N0");
                litCommentsAvg.Text = "trung bình " + (o.Comments / (double)days).ToString("0.0") + " mỗi ngày";
                litPublished.Text = o.Published.ToString("N0");
                litPublishedSub.Text = o.Categories + " chuyên mục · " + o.Drafts + " bản nháp";
                litUsers.Text = o.Users.ToString("N0");
                litUsersSub.Text = o.Staff + " Admin/Editor · còn lại User";

                var views = ReportBUS.ViewsByDay(days);
                var comments = ReportBUS.CommentsByDay(days);
                var top = ReportBUS.TopArticles(7);
                var cats = ReportBUS.ArticlesByCategory();

                StringBuilder tb = new StringBuilder("<table class=\"table table-sm\"><thead><tr><th>Ngày</th><th class=\"text-end\">Lượt xem</th></tr></thead><tbody>");
                foreach (DailyPoint p in views.AsEnumerable().Reverse())
                    tb.Append("<tr><td>" + p.Date.ToString("dd/MM/yyyy") + "</td><td class=\"text-end\">" + p.Value.ToString("N0") + "</td></tr>");
                tb.Append("</tbody></table>");
                litViewsTable.Text = tb.ToString();

                var payload = new
                {
                    views = new { labels = views.Select(p => p.Date.ToString("dd/MM")).ToArray(), values = views.Select(p => p.Value).ToArray() },
                    comments = new { labels = comments.Select(p => p.Date.ToString("dd/MM")).ToArray(), values = comments.Select(p => p.Value).ToArray() },
                    top = new { labels = top.Select(p => p.Label).ToArray(), values = top.Select(p => p.Value).ToArray() },
                    cats = new { labels = cats.Select(p => p.Label).ToArray(), values = cats.Select(p => p.Value).ToArray() }
                };
                string json = new JavaScriptSerializer().Serialize(payload);
                json = json.Replace("<", "\\u003c").Replace(">", "\\u003e");      // không để chuỗi "</script>" thoát khỏi thẻ script
                litData.Text = "<script>window.reportData = " + json + ";</script>";
            }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.TraceError(ex.ToString());
                UiHelper.Alert(litMsg, "Không tải được dữ liệu báo cáo.", "danger");
            }
        }
    }
}

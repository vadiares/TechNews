using System;
using System.Web.UI.WebControls;
using TechNews.BUS;
using TechNews.DTO;
using TechNews.Helpers;

namespace TechNews.Admin
{
    public partial class ArticlesPage : AdminBasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) BindGrid();
        }

        private void BindGrid()
        {
            try
            {
                int? status = null;
                int s;
                if (int.TryParse(ddlStatus.SelectedValue, out s)) status = s;
                var list = ArticleBUS.GetForAdmin(txtKeyword.Text, status);
                // Xóa bài cuối của trang cuối: lùi một trang để không hiện trang trống
                if (gvArticles.PageIndex > 0 && list.Count <= gvArticles.PageIndex * gvArticles.PageSize)
                    gvArticles.PageIndex = Math.Max(0, (list.Count - 1) / gvArticles.PageSize);
                gvArticles.DataSource = list;
                gvArticles.DataBind();
            }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.TraceError(ex.ToString());
                UiHelper.Alert(litMsg, "Không tải được danh sách bài viết.", "danger");
            }
        }

        protected void btnFilter_Click(object sender, EventArgs e)
        {
            gvArticles.PageIndex = 0;
            BindGrid();
        }

        protected void gvArticles_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvArticles.PageIndex = e.NewPageIndex;
            BindGrid();
        }

        protected void gvArticles_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int id;
            if (e.CommandName == "Del" && int.TryParse(Convert.ToString(e.CommandArgument), out id))
            {
                OperationResult r = ArticleBUS.Delete(id);
                UiHelper.Alert(litMsg, r.Message, r.Ok ? "success" : "danger");
                BindGrid();
            }
        }

        protected string StatusBadge(object status)
        {
            return Convert.ToInt32(status) == 1
                ? "<span class=\"badge text-bg-success\">Đã đăng</span>"
                : "<span class=\"badge text-bg-secondary\">Bản nháp</span>";
        }
    }
}

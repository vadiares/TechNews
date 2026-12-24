using System;
using System.Web.UI.WebControls;
using TechNews.BUS;
using TechNews.Helpers;

namespace TechNews.Admin
{
    public partial class CommentsPage : AdminBasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) BindGrid();
        }

        private void BindGrid()
        {
            bool? hidden = null;
            if (ddlState.SelectedValue == "1") hidden = true;
            else if (ddlState.SelectedValue == "0") hidden = false;

            var list = CommentBUS.GetForAdmin(hidden, txtKeyword.Text);
            if (gvComments.PageIndex > 0 && list.Count <= gvComments.PageIndex * gvComments.PageSize)
                gvComments.PageIndex = Math.Max(0, (list.Count - 1) / gvComments.PageSize);
            gvComments.DataSource = list;
            gvComments.DataBind();
        }

        protected void btnFilter_Click(object sender, EventArgs e)
        {
            gvComments.PageIndex = 0;
            BindGrid();
        }

        protected void gvComments_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvComments.PageIndex = e.NewPageIndex;
            BindGrid();
        }

        protected void gvComments_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            string arg = Convert.ToString(e.CommandArgument);
            try
            {
                if (e.CommandName == "Toggle")
                {
                    string[] p = arg.Split('|');
                    int id;
                    bool hidden;
                    if (p.Length == 2 && int.TryParse(p[0], out id) && bool.TryParse(p[1], out hidden))
                    {
                        CommentBUS.SetHidden(id, !hidden);
                        UiHelper.Alert(litMsg, hidden ? "Đã hiện bình luận." : "Đã ẩn bình luận.", "success");
                    }
                }
                else if (e.CommandName == "Del")
                {
                    int id;
                    if (int.TryParse(arg, out id))
                    {
                        CommentBUS.Delete(id);
                        UiHelper.Alert(litMsg, "Đã xóa bình luận.", "success");
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.TraceError(ex.ToString());
                UiHelper.Alert(litMsg, "Thao tác thất bại, vui lòng thử lại.", "danger");
            }
            BindGrid();
        }
    }
}

using System;
using System.Web.UI;
using System.Web.UI.WebControls;
using TechNews.BUS;
using TechNews.Helpers;

namespace TechNews
{
    public partial class BookmarksPage : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (AuthHelper.Current == null)
            {
                Response.Redirect("~/Login.aspx?ReturnUrl=" + Server.UrlEncode(Request.RawUrl), true);
                return;
            }
            if (!IsPostBack) BindList();
        }

        private void BindList()
        {
            var list = ArticleBUS.GetBookmarked(AuthHelper.Current.UserId);
            litEmpty.Text = list.Count == 0 ? "<div class=\"alert alert-secondary\">Bạn chưa lưu bài viết nào.</div>" : "";
            rptItems.DataSource = list;
            rptItems.DataBind();
        }

        protected void rptItems_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int id;
            if (e.CommandName == "remove" && int.TryParse(Convert.ToString(e.CommandArgument), out id))
            {
                ArticleBUS.ToggleBookmark(AuthHelper.Current.UserId, id);
                BindList();
            }
        }
    }
}

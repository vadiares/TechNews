using System;
using System.Web.UI;

namespace TechNews
{
    public partial class CategoryRedirect : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            string slug = Request.QueryString["slug"];
            Response.Redirect(string.IsNullOrWhiteSpace(slug) ? "~/Default.aspx" : "~/Default.aspx?cat=" + Server.UrlEncode(slug));
        }
    }
}

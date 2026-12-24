using System;
using System.Web.UI;

namespace TechNews
{
    public partial class ErrorPage : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            string code = Request.QueryString["code"];
            Response.TrySkipIisCustomErrors = true;
            if (code == "404")
            {
                Response.StatusCode = 404;
                litTitle.Text = "404 – Không tìm thấy trang";
                litText.Text = "Trang bạn tìm không tồn tại hoặc đã được chuyển đi.";
            }
            else if (code == "403")
            {
                Response.StatusCode = 403;
                litTitle.Text = "403 – Không có quyền truy cập";
                litText.Text = "Bạn không có quyền xem trang này.";
            }
            else
            {
                Response.StatusCode = 500;
                litTitle.Text = "Rất tiếc, đã có lỗi";
                litText.Text = "Hệ thống gặp sự cố. Vui lòng thử lại sau ít phút.";
            }
        }
    }
}

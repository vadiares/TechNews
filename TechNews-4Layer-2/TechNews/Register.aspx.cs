using System;
using System.Web.UI;
using TechNews.BUS;
using TechNews.DTO;
using TechNews.Helpers;

namespace TechNews
{
    public partial class RegisterPage : Page
    {
        protected void btnRegister_Click(object sender, EventArgs e)
        {
            Page.Validate("Reg");
            if (!Page.IsValid) return;

            OperationResult r = UserBUS.Register(txtUsername.Text, txtEmail.Text, txtFullName.Text, txtPassword.Text);
            if (!r.Ok)
            {
                UiHelper.Alert(litMsg, r.Message, "danger");
                return;
            }

            string error;
            UserDTO u = UserBUS.Login(txtUsername.Text, txtPassword.Text, out error);
            if (u != null) AuthHelper.SignIn(u, false);
            Response.Redirect("~/Default.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}

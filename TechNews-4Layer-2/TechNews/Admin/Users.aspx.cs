using System;
using System.Web.UI.WebControls;
using TechNews.BUS;
using TechNews.DTO;
using TechNews.Helpers;

namespace TechNews.Admin
{
    public partial class UsersPage : AdminBasePage
    {
        protected override bool AdminOnly { get { return true; } }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;
            ddlRole.DataSource = UserBUS.GetRoles();
            ddlRole.DataBind();
            BindGrid();
        }

        private void BindGrid()
        {
            gvUsers.DataSource = UserBUS.GetAll(txtKeyword.Text);
            gvUsers.DataBind();
        }

        private void ResetForm()
        {
            hfId.Value = "0";
            txtUsername.Text = ""; txtUsername.Enabled = true; rfvUser.Enabled = true;
            txtFullName.Text = ""; txtEmail.Text = ""; txtPassword.Text = "";
            ddlRole.SelectedValue = UserBUS.RoleUser.ToString();
            chkActive.Checked = true;
            litFormTitle.Text = "Thêm người dùng";
            litPassLabel.Text = "Mật khẩu *";
            litPassHelp.Text = "Tối thiểu 6 ký tự.";
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            Page.Validate("User");
            if (!Page.IsValid) return;

            int id, roleId;
            int.TryParse(hfId.Value, out id);
            int.TryParse(ddlRole.SelectedValue, out roleId);

            UserDTO u = new UserDTO
            {
                UserId = id, Username = txtUsername.Text, FullName = txtFullName.Text, Email = txtEmail.Text,
                RoleId = roleId, IsActive = chkActive.Checked
            };
            OperationResult r = UserBUS.Save(u, txtPassword.Text, CurrentUser.UserId);
            UiHelper.Alert(litMsg, r.Message, r.Ok ? "success" : "danger");
            if (r.Ok) ResetForm();
            BindGrid();
        }

        protected void btnCancel_Click(object sender, EventArgs e) { ResetForm(); }

        protected void btnSearch_Click(object sender, EventArgs e) { BindGrid(); }

        protected void gvUsers_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int id;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out id)) return;

            if (e.CommandName == "EditRow")
            {
                UserDTO u = UserBUS.GetById(id);
                if (u == null) return;
                hfId.Value = u.UserId.ToString();
                txtUsername.Text = u.Username;
                txtUsername.Enabled = false;          // không đổi tên đăng nhập sau khi tạo
                rfvUser.Enabled = false;
                txtFullName.Text = u.FullName;
                txtEmail.Text = u.Email;
                txtPassword.Text = "";
                ddlRole.SelectedValue = u.RoleId.ToString();
                chkActive.Checked = u.IsActive;
                litFormTitle.Text = "Sửa người dùng #" + u.UserId;
                litPassLabel.Text = "Mật khẩu mới";
                litPassHelp.Text = "Để trống nếu không đổi mật khẩu.";
            }
            else if (e.CommandName == "Del")
            {
                OperationResult r = UserBUS.Delete(id, CurrentUser.UserId);
                UiHelper.Alert(litMsg, r.Message, r.Ok ? "success" : "danger");
                if (r.Ok && hfId.Value == id.ToString()) ResetForm();
                BindGrid();
            }
        }
    }
}

using System;
using System.Web.UI.WebControls;
using TechNews.BUS;
using TechNews.DTO;
using TechNews.Helpers;

namespace TechNews.Admin
{
    public partial class CategoriesPage : AdminBasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) BindGrid();
        }

        private void BindGrid()
        {
            gvCategories.DataSource = CategoryBUS.GetAll(false);
            gvCategories.DataBind();
        }

        private void ResetForm()
        {
            hfId.Value = "0";
            txtName.Text = "";
            txtDesc.Text = "";
            txtSort.Text = "0";
            chkActive.Checked = true;
            litFormTitle.Text = "Thêm chuyên mục";
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            Page.Validate("Cat");
            if (!Page.IsValid) return;

            int id, sort;
            int.TryParse(hfId.Value, out id);
            int.TryParse(txtSort.Text, out sort);

            CategoryDTO c = new CategoryDTO
            {
                CategoryId = id, CategoryName = txtName.Text, Description = string.IsNullOrWhiteSpace(txtDesc.Text) ? null : txtDesc.Text.Trim(),
                SortOrder = sort, IsActive = chkActive.Checked
            };
            OperationResult r = CategoryBUS.Save(c);
            UiHelper.Alert(litMsg, r.Message, r.Ok ? "success" : "danger");
            if (r.Ok) ResetForm();
            BindGrid();
        }

        protected void btnCancel_Click(object sender, EventArgs e)
        {
            ResetForm();
        }

        protected void gvCategories_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int id;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out id)) return;

            if (e.CommandName == "EditRow")
            {
                CategoryDTO c = CategoryBUS.GetById(id);
                if (c == null) return;
                hfId.Value = c.CategoryId.ToString();
                txtName.Text = c.CategoryName;
                txtDesc.Text = c.Description;
                txtSort.Text = c.SortOrder.ToString();
                chkActive.Checked = c.IsActive;
                litFormTitle.Text = "Sửa chuyên mục #" + c.CategoryId;
            }
            else if (e.CommandName == "Del")
            {
                OperationResult r = CategoryBUS.Delete(id);
                UiHelper.Alert(litMsg, r.Message, r.Ok ? "success" : "danger");
                if (r.Ok && hfId.Value == id.ToString()) ResetForm();
                BindGrid();
            }
        }
    }
}

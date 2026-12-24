using System;
using System.Web.UI.WebControls;
using TechNews.BUS;
using TechNews.DTO;
using TechNews.Helpers;

namespace TechNews.Admin
{
    public partial class TagsPage : AdminBasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) BindGrid();
        }

        private void BindGrid()
        {
            gvTags.DataSource = TagBUS.GetAll();
            gvTags.DataBind();
        }

        private void ResetForm()
        {
            hfId.Value = "0";
            txtName.Text = "";
            litFormTitle.Text = "Thêm tag";
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            Page.Validate("Tag");
            if (!Page.IsValid) return;

            int id;
            int.TryParse(hfId.Value, out id);
            OperationResult r = TagBUS.Save(new TagDTO { TagId = id, TagName = txtName.Text });
            UiHelper.Alert(litMsg, r.Message, r.Ok ? "success" : "danger");
            if (r.Ok) ResetForm();
            BindGrid();
        }

        protected void btnCancel_Click(object sender, EventArgs e) { ResetForm(); }

        protected void gvTags_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int id;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out id)) return;

            if (e.CommandName == "EditRow")
            {
                TagDTO t = TagBUS.GetById(id);
                if (t == null) return;
                hfId.Value = t.TagId.ToString();
                txtName.Text = t.TagName;
                litFormTitle.Text = "Sửa tag #" + t.TagId;
            }
            else if (e.CommandName == "Del")
            {
                OperationResult r = TagBUS.Delete(id);
                UiHelper.Alert(litMsg, r.Message, r.Ok ? "success" : "danger");
                if (r.Ok && hfId.Value == id.ToString()) ResetForm();
                BindGrid();
            }
        }
    }
}

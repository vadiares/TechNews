using System;
using System.Web.UI.WebControls;
using TechNews.BUS;
using TechNews.DTO;
using TechNews.Helpers;

namespace TechNews.Admin
{
    public partial class BannersPage : AdminBasePage
    {
        protected override bool AdminOnly { get { return true; } }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) BindGrid();
        }

        private void BindGrid()
        {
            gvBanners.DataSource = BannerBUS.GetAll(false);
            gvBanners.DataBind();
        }

        private void ResetForm()
        {
            hfId.Value = "0";
            txtTitle.Text = ""; txtImage.Text = ""; txtLink.Text = ""; txtSort.Text = "0";
            chkActive.Checked = true;
            litFormTitle.Text = "Thêm banner";
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            Page.Validate("Banner");
            if (!Page.IsValid) return;

            int id, sort;
            int.TryParse(hfId.Value, out id);
            int.TryParse(txtSort.Text, out sort);

            BannerDTO b = new BannerDTO
            {
                BannerId = id, Title = txtTitle.Text, ImageUrl = txtImage.Text, LinkUrl = txtLink.Text, SortOrder = sort, IsActive = chkActive.Checked
            };

            if (fuImage.HasFile)
            {
                string err;
                string url = UploadHelper.SaveImage(fuImage.PostedFile, "banners", out err);
                if (url == null) { UiHelper.Alert(litMsg, err, "danger"); return; }
                b.ImageUrl = url;
            }

            OperationResult r = BannerBUS.Save(b);
            UiHelper.Alert(litMsg, r.Message, r.Ok ? "success" : "danger");
            if (r.Ok) ResetForm();
            BindGrid();
        }

        protected void btnCancel_Click(object sender, EventArgs e) { ResetForm(); }

        protected void gvBanners_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int id;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out id)) return;

            if (e.CommandName == "EditRow")
            {
                BannerDTO b = BannerBUS.GetById(id);
                if (b == null) return;
                hfId.Value = b.BannerId.ToString();
                txtTitle.Text = b.Title;
                txtImage.Text = b.ImageUrl;
                txtLink.Text = b.LinkUrl;
                txtSort.Text = b.SortOrder.ToString();
                chkActive.Checked = b.IsActive;
                litFormTitle.Text = "Sửa banner #" + b.BannerId;
            }
            else if (e.CommandName == "Del")
            {
                OperationResult r = BannerBUS.Delete(id);
                UiHelper.Alert(litMsg, r.Message, r.Ok ? "success" : "danger");
                if (r.Ok && hfId.Value == id.ToString()) ResetForm();
                BindGrid();
            }
        }
    }
}

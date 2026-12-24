using System;
using System.Web.UI;
using TechNews.BUS;
using TechNews.DTO;
using TechNews.Helpers;

namespace TechNews.Admin
{
    public partial class ArticleEditPage : AdminBasePage
    {
        private int ArticleId
        {
            get { int id; return int.TryParse(Request.QueryString["id"], out id) && id > 0 ? id : 0; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            ddlCategory.DataSource = CategoryBUS.GetAll(false);
            ddlCategory.DataBind();

            if (ArticleId > 0) LoadArticle();
            else
            {
                litCrumb.Text = "Thêm mới";
                litStatus.Text = "<span class=\"badge text-bg-light border\">Chưa lưu</span>";
            }

            string saved = Request.QueryString["saved"];
            if (saved == "0") UiHelper.Alert(litMsg, "Đã lưu bản nháp.", "success");
            else if (saved == "1") UiHelper.Alert(litMsg, "Đã đăng bài viết.", "success");
        }

        private void LoadArticle()
        {
            ArticleDTO a = ArticleBUS.GetById(ArticleId);
            if (a == null)
            {
                UiHelper.Alert(litMsg, "Không tìm thấy bài viết.", "danger");
                btnDraft.Enabled = false;
                btnPublish.Enabled = false;
                litCrumb.Text = "Không tìm thấy";
                return;
            }

            litCrumb.Text = "Sửa #" + a.ArticleId.ToString("0000");
            txtTitle.Text = a.Title;
            ddlCategory.SelectedValue = a.CategoryId.ToString();
            txtTags.Text = string.Join(", ", a.TagNames);
            txtSummary.Text = a.Summary;
            txtContent.Text = a.Content;
            txtThumb.Text = a.ThumbnailUrl;
            chkFeatured.Checked = a.IsFeatured;
            litStatus.Text = a.Status == 1
                ? "<span class=\"badge text-bg-success\">Đã đăng</span>"
                : "<span class=\"badge text-bg-secondary\">Bản nháp</span>";

            string thumb = UiHelper.Url(a.ThumbnailUrl);
            imgThumb.Visible = thumb.Length > 0;
            imgThumb.ImageUrl = thumb;
        }

        protected void btnAi_Click(object sender, EventArgs e)
        {
            string text = GeminiHelper.PlainText(txtContent.Text);
            if (text.Length < 50)
            {
                UiHelper.Alert(litAi, "Hãy nhập nội dung bài trước.", "warning");
                return;
            }
            try
            {
                litAi.Text = GeminiHelper.Box(GeminiHelper.Ask(
                    "Đọc bài báo sau, trả lời bằng tiếng Việt, không dùng markdown. Đưa ra 3 tiêu đề gợi ý và một dòng 'Tag:' gồm tối đa 5 tag cách nhau bằng dấu phẩy.\n" + text));
            }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.TraceError(ex.ToString());
                UiHelper.Alert(litAi, "Lỗi AI: " + GeminiHelper.ErrorText(ex), "warning");
            }
        }

        protected void btnDraft_Click(object sender, EventArgs e) { Save(0); }
        protected void btnPublish_Click(object sender, EventArgs e) { Save(1); }

        private void Save(int status)
        {
            Page.Validate("Art");
            if (!Page.IsValid) return;

            int categoryId;
            int.TryParse(ddlCategory.SelectedValue, out categoryId);

            ArticleDTO a = new ArticleDTO
            {
                ArticleId = ArticleId,
                Title = txtTitle.Text,
                CategoryId = categoryId,
                Summary = txtSummary.Text,
                Content = txtContent.Text,
                ThumbnailUrl = txtThumb.Text,
                Status = status,
                IsFeatured = chkFeatured.Checked,
                AuthorId = CurrentUser.UserId
            };

            if (fuThumb.HasFile)
            {
                string err;
                string url = UploadHelper.SaveImage(fuThumb.PostedFile, "articles", out err);
                if (url == null) { UiHelper.Alert(litMsg, err, "danger"); return; }
                a.ThumbnailUrl = url;
            }

            OperationResult r = ArticleBUS.Save(a, txtTags.Text);
            if (r.Ok) Response.Redirect("ArticleEdit.aspx?id=" + r.Id + "&saved=" + status);
            else UiHelper.Alert(litMsg, r.Message, "danger");
        }
    }
}

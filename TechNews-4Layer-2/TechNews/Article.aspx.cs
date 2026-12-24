using System;
using System.Text;
using System.Web;
using System.Web.UI;
using TechNews.BUS;
using TechNews.DTO;
using TechNews.Helpers;

namespace TechNews
{
    public partial class ArticlePage : Page
    {
        private ArticleDTO _article;

        protected void Page_Load(object sender, EventArgs e)
        {
            try
            {
                _article = ArticleBUS.GetPublishedBySlug(Request.QueryString["slug"]);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.TraceError(ex.ToString());
                _article = null;
            }

            if (_article == null)
            {
                Response.StatusCode = 404;
                Page.Title = "Không tìm thấy bài viết";
                phArticle.Visible = false;
                phMissing.Visible = true;
                return;
            }

            Page.Title = _article.Title;

            if (!IsPostBack)
            {
                // Mỗi phiên chỉ tính 1 lượt xem cho mỗi bài
                string key = "viewed_" + _article.ArticleId;
                if (Session[key] == null)
                {
                    ArticleBUS.IncreaseView(_article.ArticleId);
                    Session[key] = true;
                    _article.ViewCount++;
                }
            }

            BindArticle();
            BindComments();
        }

        private void BindArticle()
        {
            ArticleDTO a = _article;
            litCategory.Text = "<a class=\"news-cat\" style=\"color:" + UiHelper.CatColor(a.CategoryId) + "\" href=\""
                + ResolveUrl("~/Default.aspx") + "?cat=" + Server.UrlEncode(a.CategorySlug) + "\">" + HttpUtility.HtmlEncode(a.CategoryName) + "</a>";
            litTitle.Text = HttpUtility.HtmlEncode(a.Title);
            litAuthor.Text = HttpUtility.HtmlEncode(a.AuthorName);
            litDate.Text = a.CreatedAt.ToString("dd/MM/yyyy");
            litRead.Text = "~" + a.ReadMinutes + " phút";
            litViews.Text = a.ViewCount.ToString("N0");

            phSummary.Visible = !string.IsNullOrWhiteSpace(a.Summary);
            litSummary.Text = a.Summary;             // HTML từ CKEditor, đã được HtmlSanitizer làm sạch khi lưu
            litContent.Text = a.Content;

            string thumb = UiHelper.Url(a.ThumbnailUrl);
            litThumb.Text = thumb.Length == 0 ? "" : "<img src=\"" + HttpUtility.HtmlAttributeEncode(thumb) + "\" alt=\"" + HttpUtility.HtmlAttributeEncode(a.Title) + "\" />";

            StringBuilder tags = new StringBuilder();
            for (int i = 0; i < a.TagNames.Count && i < a.TagSlugs.Count; i++)
                tags.Append("<a class=\"tag-chip\" href=\"" + ResolveUrl("~/Default.aspx") + "?tag=" + Server.UrlEncode(a.TagSlugs[i]) + "\">" + HttpUtility.HtmlEncode(a.TagSlugs[i]) + "</a>");
            litTags.Text = tags.ToString();

            SessionUser u = AuthHelper.Current;
            pnlComment.Visible = u != null;
            phLoginHint.Visible = u == null;
            btnBookmark.Visible = u != null;
            lnkLogin.NavigateUrl = "~/Login.aspx?ReturnUrl=" + Server.UrlEncode(Request.RawUrl);
            if (u != null) SetBookmarkText(ArticleBUS.IsBookmarked(u.UserId, a.ArticleId));
        }

        private void BindComments()
        {
            var comments = CommentBUS.GetVisibleByArticle(_article.ArticleId);
            litCommentCount.Text = comments.Count.ToString();
            rptComments.DataSource = comments;
            rptComments.DataBind();
        }

        private void SetBookmarkText(bool saved)
        {
            btnBookmark.Text = saved ? "<i class=\"bi bi-bookmark-fill\"></i> Bỏ lưu" : "<i class=\"bi bi-bookmark\"></i> Lưu bài";
        }

        protected void btnSummary_Click(object sender, EventArgs e)
        {
            if (_article == null) return;
            try
            {
                // Nhớ kết quả để nhiều người bấm cũng chỉ gọi AI một lần
                string key = "ai_" + _article.ArticleId + "_" + _article.Content.GetHashCode();
                string answer = Cache[key] as string;
                if (answer == null)
                {
                    answer = GeminiHelper.Ask("Tóm tắt bài báo sau bằng tiếng Việt, 3 gạch đầu dòng ngắn, không thêm thông tin ngoài bài:\n"
                        + _article.Title + "\n" + GeminiHelper.PlainText(_article.Content));
                    Cache[key] = answer;
                }
                litAi.Text = GeminiHelper.Box(answer);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.TraceError(ex.ToString());
                UiHelper.Alert(litAi, "Lỗi AI: " + GeminiHelper.ErrorText(ex), "warning");
            }
        }

        protected void btnSend_Click(object sender, EventArgs e)
        {
            SessionUser u = AuthHelper.Current;
            if (u == null)
            {
                Response.Redirect("~/Login.aspx?ReturnUrl=" + Server.UrlEncode(Request.RawUrl));
                return;
            }
            Page.Validate("Comment");
            if (!Page.IsValid) return;

            OperationResult r = CommentBUS.Add(_article.ArticleId, u.UserId, txtComment.Text);
            if (r.Ok)
            {
                Response.Redirect(Request.RawUrl.Split('#')[0] + "#comments");   // Post/Redirect/Get: tránh gửi lặp khi F5
                return;
            }
            UiHelper.Alert(litMsg, r.Message, "danger");
        }

        protected void btnBookmark_Click(object sender, EventArgs e)
        {
            SessionUser u = AuthHelper.Current;
            if (u == null) return;
            bool saved = ArticleBUS.ToggleBookmark(u.UserId, _article.ArticleId);
            SetBookmarkText(saved);
        }
    }
}

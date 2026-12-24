using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Text;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using TechNews.BUS;
using TechNews.DTO;
using TechNews.Helpers;

namespace TechNews
{
    public partial class DefaultPage : Page
    {
        public class WeekGroup
        {
            public string Label { get; set; }
            public string Range { get; set; }
            public int Count { get { return Items.Count; } }
            public List<ArticleDTO> Items { get; set; }
        }

        private int _maxViews = 1;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;
            try
            {
                BindPage();
            }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.TraceError(ex.ToString());
                litEmpty.Text = "<div class=\"alert alert-danger\">Không tải được danh sách bài viết. Vui lòng thử lại sau.</div>";
            }
        }

        private void BindPage()
        {
            string catSlug = Request.QueryString["cat"];
            string tagSlug = Request.QueryString["tag"];
            string q = (Request.QueryString["q"] ?? "").Trim();
            int page;
            if (!int.TryParse(Request.QueryString["page"], out page) || page < 1) page = 1;

            int? catId = null, tagId = null;
            litKicker.Text = "$ git log --oneline --all-categories";
            litHeading.Text = "Tin công nghệ, ghi theo từng bản phát hành.";

            if (!string.IsNullOrEmpty(catSlug))
            {
                CategoryDTO c = CategoryBUS.GetBySlug(catSlug);
                if (c == null) { NotFound("Không tìm thấy chuyên mục."); return; }
                catId = c.CategoryId;
                litKicker.Text = "$ git log --oneline " + HttpUtility.HtmlEncode(c.Slug);
                litHeading.Text = HttpUtility.HtmlEncode(c.CategoryName);
                Page.Title = c.CategoryName;
            }
            else if (!string.IsNullOrEmpty(tagSlug))
            {
                TagDTO t = TagBUS.GetBySlug(tagSlug);
                if (t == null) { NotFound("Không tìm thấy thẻ."); return; }
                tagId = t.TagId;
                litKicker.Text = "$ git log --grep #" + HttpUtility.HtmlEncode(t.Slug);
                litHeading.Text = "Thẻ: " + HttpUtility.HtmlEncode(t.TagName);
                Page.Title = "Thẻ " + t.TagName;
            }
            else if (q.Length > 0)
            {
                litKicker.Text = "$ git log --grep";
                litHeading.Text = "Kết quả cho “" + HttpUtility.HtmlEncode(q) + "”";
                Page.Title = "Tìm: " + q;
            }

            int pageSize = SettingBUS.GetInt("PageSize", 8);
            int total;
            List<ArticleDTO> list = ArticleBUS.GetPublished(page, pageSize, catId, tagId, q, out total);

            if (list.Count == 0)
            {
                litEmpty.Text = "<div class=\"alert alert-secondary\">Chưa có bài viết nào phù hợp.</div>";
            }

            // Gom bài theo tuần phát hành
            List<WeekGroup> groups = list
                .GroupBy(a => WeekStart(a.CreatedAt))
                .OrderByDescending(g => g.Key)
                .Select(g => new WeekGroup
                {
                    Label = "Tuần " + CultureInfo.InvariantCulture.Calendar.GetWeekOfYear(g.Key, CalendarWeekRule.FirstFourDayWeek, DayOfWeek.Monday),
                    Range = g.Key.ToString("dd/MM") + " – " + g.Key.AddDays(6).ToString("dd/MM/yyyy"),
                    Items = g.ToList()
                }).ToList();
            rptWeeks.DataSource = groups;
            rptWeeks.DataBind();

            BuildPager(page, pageSize, total);

            // Sidebar
            List<ArticleDTO> top = ArticleBUS.GetTop(5);
            _maxViews = Math.Max(1, top.Count == 0 ? 1 : top.Max(a => a.ViewCount));
            rptTop.DataSource = top;
            rptTop.DataBind();
            rptTags.DataSource = TagBUS.GetPopular(14);
            rptTags.DataBind();
            phCta.Visible = AuthHelper.Current == null;

            // Banner chỉ hiện ở trang chủ
            bool isHome = string.IsNullOrEmpty(catSlug) && string.IsNullOrEmpty(tagSlug) && q.Length == 0 && page == 1;
            List<BannerDTO> banners = isHome ? BannerBUS.GetAll(true) : new List<BannerDTO>();
            phBanner.Visible = banners.Count > 0;
            rptBanner.DataSource = banners;
            rptBanner.DataBind();
            litBannerNav.Text = BannerNavHtml(banners.Count);
        }

        /// <summary>Nút Trước/Sau và chấm chỉ vị trí cho carousel (chỉ khi có từ 2 banner trở lên).</summary>
        private static string BannerNavHtml(int count)
        {
            if (count < 2) return "";
            StringBuilder sb = new StringBuilder();
            sb.Append("<div class=\"carousel-indicators banner-dots\">");
            for (int i = 0; i < count; i++)
                sb.Append("<button type=\"button\" data-bs-target=\"#bannerCarousel\" data-bs-slide-to=\"" + i + "\""
                          + (i == 0 ? " class=\"active\" aria-current=\"true\"" : "") + " aria-label=\"Banner " + (i + 1) + "\"></button>");
            sb.Append("</div>");
            sb.Append("<div class=\"banner-arrows\">"
                    + "<button class=\"banner-btn\" type=\"button\" data-bs-target=\"#bannerCarousel\" data-bs-slide=\"prev\" aria-label=\"Banner trước\"><i class=\"bi bi-chevron-left\"></i></button>"
                    + "<button class=\"banner-btn\" type=\"button\" data-bs-target=\"#bannerCarousel\" data-bs-slide=\"next\" aria-label=\"Banner sau\"><i class=\"bi bi-chevron-right\"></i></button>"
                    + "</div>");
            return sb.ToString();
        }

        private void NotFound(string message)
        {
            Response.StatusCode = 404;
            litHeading.Text = "Không tìm thấy";
            litEmpty.Text = "<div class=\"alert alert-warning\">" + HttpUtility.HtmlEncode(message) + " <a href=\"" + ResolveUrl("~/Default.aspx") + "\">Về trang chủ</a></div>";
        }

        private static DateTime WeekStart(DateTime d)
        {
            return d.Date.AddDays(-(((int)d.DayOfWeek + 6) % 7));   // Thứ Hai đầu tuần
        }

        private void BuildPager(int page, int pageSize, int total)
        {
            int pages = (int)Math.Ceiling(total / (double)pageSize);
            if (pages <= 1) { litPager.Text = ""; return; }

            StringBuilder sb = new StringBuilder("<ul class=\"pagination justify-content-center\">");
            sb.Append(PagerItem("«", page - 1, page > 1, false));
            for (int i = 1; i <= pages; i++) sb.Append(PagerItem(i.ToString(), i, true, i == page));
            sb.Append(PagerItem("»", page + 1, page < pages, false));
            sb.Append("</ul>");
            litPager.Text = sb.ToString();
        }

        private string PagerItem(string text, int target, bool enabled, bool active)
        {
            string cls = "page-item" + (active ? " active" : "") + (enabled ? "" : " disabled");
            return "<li class=\"" + cls + "\"><a class=\"page-link\" href=\"" + HttpUtility.HtmlAttributeEncode(PageUrl(target)) + "\">" + text + "</a></li>";
        }

        private string PageUrl(int page)
        {
            List<string> p = new List<string>();
            foreach (string k in new[] { "cat", "tag", "q" })
            {
                string v = Request.QueryString[k];
                if (!string.IsNullOrEmpty(v)) p.Add(k + "=" + Server.UrlEncode(v));
            }
            if (page > 1) p.Add("page=" + page);
            return ResolveUrl("~/Default.aspx") + (p.Count > 0 ? "?" + string.Join("&", p) : "");
        }

        protected void rptWeeks_ItemDataBound(object sender, RepeaterItemEventArgs e)
        {
            if (e.Item.ItemType != ListItemType.Item && e.Item.ItemType != ListItemType.AlternatingItem) return;
            WeekGroup g = (WeekGroup)e.Item.DataItem;
            Repeater inner = (Repeater)e.Item.FindControl("rptItems");
            inner.DataSource = g.Items;
            inner.DataBind();
        }

        // ---------- Hàm hỗ trợ cho markup ----------
        protected string PlainSummary(object summary)
        {
            return UiHelper.Truncate(HtmlSanitizer.StripTags(summary as string), 170);
        }

        protected string RenderTags(object dataItem)
        {
            ArticleDTO a = dataItem as ArticleDTO;
            if (a == null) return "";
            StringBuilder sb = new StringBuilder();
            for (int i = 0; i < a.TagNames.Count && i < a.TagSlugs.Count; i++)
                sb.Append("<a class=\"tag-chip\" href=\"" + ResolveUrl("~/Default.aspx") + "?tag=" + Server.UrlEncode(a.TagSlugs[i]) + "\">"
                          + HttpUtility.HtmlEncode(a.TagSlugs[i]) + "</a>");
            return sb.ToString();
        }

        protected int TopBarWidth(object views)
        {
            int v = Convert.ToInt32(views);
            return Math.Max(4, (int)(v * 100.0 / _maxViews));
        }

        protected string BannerLink(object link)
        {
            string l = link as string;
            if (string.IsNullOrWhiteSpace(l)) return "#";
            return HttpUtility.HtmlAttributeEncode(UiHelper.Url(l));
        }
    }
}

<%@ Page Title="Trang chủ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="TechNews.DefaultPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container-xl py-4">

        <asp:PlaceHolder ID="phBanner" runat="server">
            <div id="bannerCarousel" class="carousel slide banner-carousel mb-4" data-bs-ride="carousel">
                <div class="carousel-inner">
                    <asp:Repeater ID="rptBanner" runat="server">
                        <ItemTemplate>
                            <div class="carousel-item <%# Container.ItemIndex == 0 ? "active" : "" %>">
                                <a href="<%# BannerLink(Eval("LinkUrl")) %>"><img src="<%# UiHelper.Url(Eval("ImageUrl") as string) %>" class="d-block w-100" alt="<%#: Eval("Title") %>" /></a>
                                <div class="carousel-caption"><span><%#: Eval("Title") %></span></div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
                <asp:Literal ID="litBannerNav" runat="server" />
            </div>
        </asp:PlaceHolder>

        <div class="hero">
            <div class="hero-kicker"><asp:Literal ID="litKicker" runat="server" /></div>
            <h1 class="hero-title"><asp:Literal ID="litHeading" runat="server" /></h1>
        </div>

        <div class="row g-4">
            <div class="col-lg-8">
                <asp:Literal ID="litEmpty" runat="server" />
                <asp:Repeater ID="rptWeeks" runat="server" OnItemDataBound="rptWeeks_ItemDataBound">
                    <ItemTemplate>
                        <div class="week-head">
                            <span class="week-badge"><%#: Eval("Label") %></span>
                            <span class="week-range"><%#: Eval("Range") %></span>
                            <span class="week-count ms-auto"><%# Eval("Count") %> bài</span>
                        </div>
                        <asp:Repeater ID="rptItems" runat="server">
                            <ItemTemplate>
                                <article class="news-item">
                                    <div class="news-no" style="color:<%# UiHelper.CatColor(Eval("CategoryId")) %>">#<%# ((int)Eval("ArticleId")).ToString("0000") %></div>
                                    <div class="news-body">
                                        <a class="news-cat" style="color:<%# UiHelper.CatColor(Eval("CategoryId")) %>" href="<%# ResolveUrl("~/Default.aspx") %>?cat=<%# Eval("CategorySlug") %>"><%#: Eval("CategoryName") %></a>
                                        <h2 class="news-title"><a href="<%# ResolveUrl("~/Article.aspx") %>?slug=<%# Eval("Slug") %>"><%#: Eval("Title") %></a></h2>
                                        <p class="news-sum"><%#: PlainSummary(Eval("Summary")) %></p>
                                        <div class="news-meta">
                                            <%# RenderTags(Container.DataItem) %>
                                            <span><%#: Eval("AuthorName") %></span>
                                            <span><%# ((DateTime)Eval("CreatedAt")).ToString("dd/MM") %></span>
                                            <span><%# Eval("ViewCount") %> lượt xem</span>
                                            <span>~<%# Eval("ReadMinutes") %> phút đọc</span>
                                        </div>
                                    </div>
                                    <a class="news-thumb" href="<%# ResolveUrl("~/Article.aspx") %>?slug=<%# Eval("Slug") %>"><%# UiHelper.Thumb(Eval("ThumbnailUrl"), Eval("Title")) %></a>
                                </article>
                            </ItemTemplate>
                        </asp:Repeater>
                    </ItemTemplate>
                </asp:Repeater>

                <nav class="pager-wrap"><asp:Literal ID="litPager" runat="server" /></nav>
            </div>

            <aside class="col-lg-4">
                <div class="side-box">
                    <h3 class="side-title">XEM NHIỀU NHẤT</h3>
                    <asp:Repeater ID="rptTop" runat="server">
                        <ItemTemplate>
                            <div class="top-item">
                                <span class="top-no"><%# (Container.ItemIndex + 1).ToString("00") %></span>
                                <div class="flex-grow-1">
                                    <a href="<%# ResolveUrl("~/Article.aspx") %>?slug=<%# Eval("Slug") %>"><%#: Eval("Title") %></a>
                                    <div class="top-meter"><div class="top-bar"><span style="width:<%# TopBarWidth(Eval("ViewCount")) %>%"></span></div><em><%# Eval("ViewCount") %> lượt xem</em></div>
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>

                <div class="side-box">
                    <h3 class="side-title">NHÃN (TAG)</h3>
                    <div class="tag-cloud">
                        <asp:Repeater ID="rptTags" runat="server">
                            <ItemTemplate><a class="tag-chip" href="<%# ResolveUrl("~/Default.aspx") %>?tag=<%# Eval("Slug") %>"><%#: Eval("Slug") %></a></ItemTemplate>
                        </asp:Repeater>
                    </div>
                </div>

                <asp:PlaceHolder ID="phCta" runat="server">
                    <div class="side-box side-cta">
                        <h3 class="side-title text-warning">MUỐN BÌNH LUẬN?</h3>
                        <p>Đăng nhập để ghi chú bên lề bài viết và lưu bài đọc sau.</p>
                        <a class="btn btn-light btn-sm" href="~/Login.aspx" runat="server">Đăng nhập</a>
                    </div>
                </asp:PlaceHolder>
            </aside>
        </div>
    </div>
</asp:Content>

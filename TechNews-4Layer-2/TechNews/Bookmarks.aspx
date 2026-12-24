<%@ Page Title="Bài đã lưu" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Bookmarks.aspx.cs" Inherits="TechNews.BookmarksPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container-xl py-4">
        <div class="hero"><h1 class="hero-title">Bài đã lưu</h1></div>
        <asp:Literal ID="litEmpty" runat="server" />
        <asp:Repeater ID="rptItems" runat="server" OnItemCommand="rptItems_ItemCommand">
            <ItemTemplate>
                <article class="news-item">
                    <div class="news-body">
                        <a class="news-cat" style="color:<%# UiHelper.CatColor(Eval("CategoryId")) %>" href="<%# ResolveUrl("~/Default.aspx") %>?cat=<%# Eval("CategorySlug") %>"><%#: Eval("CategoryName") %></a>
                        <h2 class="news-title"><a href="<%# ResolveUrl("~/Article.aspx") %>?slug=<%# Eval("Slug") %>"><%#: Eval("Title") %></a></h2>
                        <div class="news-meta">
                            <span><%#: Eval("AuthorName") %></span>
                            <span><%# ((DateTime)Eval("CreatedAt")).ToString("dd/MM/yyyy") %></span>
                            <asp:LinkButton runat="server" CommandName="remove" CommandArgument='<%# Eval("ArticleId") %>' CssClass="btn btn-sm btn-outline-danger" CausesValidation="false">Bỏ lưu</asp:LinkButton>
                        </div>
                    </div>
                    <a class="news-thumb" href="<%# ResolveUrl("~/Article.aspx") %>?slug=<%# Eval("Slug") %>"><%# UiHelper.Thumb(Eval("ThumbnailUrl"), Eval("Title")) %></a>
                </article>
            </ItemTemplate>
        </asp:Repeater>
    </div>
</asp:Content>

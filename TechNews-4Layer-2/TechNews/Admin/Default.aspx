<%@ Page Title="Dashboard" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="TechNews.Admin.DashboardPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-head">
        <div><div class="crumb">Quản trị / Tổng quan</div><h1>Dashboard</h1></div>
        <a class="btn btn-dark" href="ArticleEdit.aspx"><i class="bi bi-plus-lg"></i> Viết bài mới</a>
    </div>
    <asp:Literal ID="litMsg" runat="server" EnableViewState="false" />

    <div class="row g-3 mb-4">
        <div class="col-6 col-xl-3"><div class="kpi"><small>LƯỢT XEM</small><b><asp:Literal ID="litViews" runat="server" /></b><span>trong 7 ngày</span></div></div>
        <div class="col-6 col-xl-3"><div class="kpi"><small>BÌNH LUẬN</small><b><asp:Literal ID="litComments" runat="server" /></b><span>trong 7 ngày</span></div></div>
        <div class="col-6 col-xl-3"><div class="kpi"><small>BÀI ĐANG ĐĂNG</small><b><asp:Literal ID="litPublished" runat="server" /></b><span><asp:Literal ID="litPublishedSub" runat="server" /></span></div></div>
        <div class="col-6 col-xl-3"><div class="kpi"><small>NGƯỜI DÙNG</small><b><asp:Literal ID="litUsers" runat="server" /></b><span><asp:Literal ID="litUsersSub" runat="server" /></span></div></div>
    </div>

    <div class="row g-4">
        <div class="col-lg-7">
            <div class="card-box p-0">
                <div class="card-head">Bài viết mới nhất <a href="Articles.aspx" class="small">Xem tất cả</a></div>
                <asp:Repeater ID="rptArticles" runat="server">
                    <HeaderTemplate><div class="list-group list-group-flush"></HeaderTemplate>
                    <ItemTemplate>
                        <a class="list-group-item list-group-item-action d-flex justify-content-between align-items-center gap-3" href="ArticleEdit.aspx?id=<%# Eval("ArticleId") %>">
                            <span><b><%#: Eval("Title") %></b><br /><small class="text-muted"><%#: Eval("CategoryName") %> · <%# ((DateTime)Eval("CreatedAt")).ToString("dd/MM/yyyy") %></small></span>
                            <%# (int)Eval("Status") == 1 ? "<span class=\"badge text-bg-success\">Đã đăng</span>" : "<span class=\"badge text-bg-secondary\">Nháp</span>" %>
                        </a>
                    </ItemTemplate>
                    <FooterTemplate></div></FooterTemplate>
                </asp:Repeater>
            </div>
        </div>
        <div class="col-lg-5">
            <div class="card-box p-0">
                <div class="card-head">Bình luận mới <a href="Comments.aspx" class="small">Quản lý</a></div>
                <asp:Repeater ID="rptComments" runat="server">
                    <HeaderTemplate><div class="list-group list-group-flush"></HeaderTemplate>
                    <ItemTemplate>
                        <div class="list-group-item">
                            <div class="small text-muted"><%#: Eval("UserName") %> · <%#: Eval("ArticleTitle") %></div>
                            <div><%#: UiHelper.Truncate(Eval("Content") as string, 120) %></div>
                        </div>
                    </ItemTemplate>
                    <FooterTemplate></div></FooterTemplate>
                </asp:Repeater>
            </div>
        </div>
    </div>
</asp:Content>

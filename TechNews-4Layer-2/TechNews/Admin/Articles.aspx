<%@ Page Title="Quản lý bài viết" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="Articles.aspx.cs" Inherits="TechNews.Admin.ArticlesPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-head">
        <div><div class="crumb">Nội dung / Bài viết</div><h1>Quản lý bài viết</h1></div>
        <a class="btn btn-dark" href="ArticleEdit.aspx"><i class="bi bi-plus-lg"></i> Thêm bài viết</a>
    </div>
    <asp:Literal ID="litMsg" runat="server" EnableViewState="false" />

    <asp:Panel ID="pnlFilter" runat="server" DefaultButton="btnFilter" CssClass="row g-2 mb-3">
        <div class="col-md-5"><asp:TextBox ID="txtKeyword" runat="server" CssClass="form-control" placeholder="Tìm theo tiêu đề..." MaxLength="100" /></div>
        <div class="col-md-3">
            <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-select">
                <asp:ListItem Value="" Text="Tất cả trạng thái" />
                <asp:ListItem Value="1" Text="Đã đăng" />
                <asp:ListItem Value="0" Text="Bản nháp" />
            </asp:DropDownList>
        </div>
        <div class="col-md-2"><asp:Button ID="btnFilter" runat="server" Text="Lọc" CssClass="btn btn-outline-dark w-100" CausesValidation="false" OnClick="btnFilter_Click" /></div>
    </asp:Panel>

    <div class="card-box p-0">
        <asp:GridView ID="gvArticles" runat="server" AutoGenerateColumns="false" GridLines="None" CssClass="table table-hover align-middle admin-table mb-0"
            AllowPaging="true" PageSize="10" DataKeyNames="ArticleId" OnPageIndexChanging="gvArticles_PageIndexChanging" OnRowCommand="gvArticles_RowCommand"
            EmptyDataText="Chưa có bài viết nào." PagerStyle-CssClass="grid-pager">
            <Columns>
                <asp:TemplateField HeaderText="#">
                    <ItemTemplate><span class="text-muted"><%# ((int)Eval("ArticleId")).ToString("0000") %></span></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Bài viết">
                    <ItemTemplate>
                        <a class="fw-semibold text-decoration-none" href="ArticleEdit.aspx?id=<%# Eval("ArticleId") %>"><%#: Eval("Title") %></a>
                        <div class="small text-muted"><%#: Eval("CategoryName") %> · <%#: Eval("AuthorName") %></div>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate><%# StatusBadge(Eval("Status")) %></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Lượt xem">
                    <ItemTemplate><%# Eval("ViewCount") %></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Ngày tạo">
                    <ItemTemplate><%# ((DateTime)Eval("CreatedAt")).ToString("dd/MM/yyyy") %></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Thao tác" ItemStyle-CssClass="text-nowrap">
                    <ItemTemplate>
                        <a class="btn btn-sm btn-outline-dark" href="ArticleEdit.aspx?id=<%# Eval("ArticleId") %>" title="Sửa"><i class="bi bi-pencil"></i></a>
                        <asp:LinkButton runat="server" CssClass="btn btn-sm btn-outline-danger" CommandName="Del" CommandArgument='<%# Eval("ArticleId") %>'
                            CausesValidation="false" OnClientClick="return confirm('Xóa bài viết này? Bình luận và tag gắn với bài cũng bị xóa.');" ToolTip="Xóa"><i class="bi bi-trash"></i></asp:LinkButton>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>
</asp:Content>

<%@ Page Title="Bình luận" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="Comments.aspx.cs" Inherits="TechNews.Admin.CommentsPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-head"><div><div class="crumb">Nội dung / Bình luận</div><h1>Quản lý bình luận</h1></div></div>
    <asp:Literal ID="litMsg" runat="server" EnableViewState="false" />

    <asp:Panel ID="pnlFilter" runat="server" DefaultButton="btnFilter" CssClass="row g-2 mb-3">
        <div class="col-md-5"><asp:TextBox ID="txtKeyword" runat="server" CssClass="form-control" placeholder="Tìm theo nội dung, bài viết, người gửi..." MaxLength="100" /></div>
        <div class="col-md-3">
            <asp:DropDownList ID="ddlState" runat="server" CssClass="form-select">
                <asp:ListItem Value="" Text="Tất cả" />
                <asp:ListItem Value="0" Text="Đang hiển thị" />
                <asp:ListItem Value="1" Text="Đang ẩn" />
            </asp:DropDownList>
        </div>
        <div class="col-md-2"><asp:Button ID="btnFilter" runat="server" Text="Lọc" CssClass="btn btn-outline-dark w-100" CausesValidation="false" OnClick="btnFilter_Click" /></div>
    </asp:Panel>

    <div class="card-box p-0">
        <asp:GridView ID="gvComments" runat="server" AutoGenerateColumns="false" GridLines="None" CssClass="table table-hover align-middle admin-table mb-0"
            AllowPaging="true" PageSize="10" DataKeyNames="CommentId" OnPageIndexChanging="gvComments_PageIndexChanging" OnRowCommand="gvComments_RowCommand"
            EmptyDataText="Không có bình luận.">
            <Columns>
                <asp:TemplateField HeaderText="Bình luận">
                    <ItemTemplate>
                        <div><%#: Eval("Content") %></div>
                        <div class="small text-muted"><%#: Eval("UserName") %> · <%# ((DateTime)Eval("CreatedAt")).ToString("dd/MM/yyyy HH:mm") %></div>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Bài viết">
                    <ItemTemplate><a href="<%# ResolveUrl("~/Article.aspx") %>?slug=<%# Eval("ArticleSlug") %>" target="_blank"><%#: UiHelper.Truncate(Eval("ArticleTitle") as string, 60) %></a></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate><%# (bool)Eval("IsHidden") ? "<span class=\"badge text-bg-secondary\">Đang ẩn</span>" : "<span class=\"badge text-bg-success\">Hiển thị</span>" %></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Thao tác" ItemStyle-CssClass="text-nowrap">
                    <ItemTemplate>
                        <asp:LinkButton runat="server" CssClass="btn btn-sm btn-outline-dark" CommandName="Toggle" CommandArgument='<%# Eval("CommentId") + "|" + Eval("IsHidden") %>' CausesValidation="false"
                            ToolTip="Ẩn / hiện"><i class="bi bi-eye-slash"></i></asp:LinkButton>
                        <asp:LinkButton runat="server" CssClass="btn btn-sm btn-outline-danger" CommandName="Del" CommandArgument='<%# Eval("CommentId") %>' CausesValidation="false"
                            OnClientClick="return confirm('Xóa bình luận này?');" ToolTip="Xóa"><i class="bi bi-trash"></i></asp:LinkButton>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>
</asp:Content>

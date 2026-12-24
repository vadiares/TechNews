<%@ Page Title="Tag" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="Tags.aspx.cs" Inherits="TechNews.Admin.TagsPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-head"><div><div class="crumb">Nội dung / Tag</div><h1>Quản lý tag</h1></div></div>
    <asp:Literal ID="litMsg" runat="server" EnableViewState="false" />
    <div class="row g-4">
        <div class="col-lg-4">
            <div class="card-box">
                <h2 class="card-title-lg"><asp:Literal ID="litFormTitle" runat="server" Text="Thêm tag" /></h2>
                <asp:HiddenField ID="hfId" runat="server" Value="0" />
                <asp:Panel ID="pnlForm" runat="server" DefaultButton="btnSave">
                    <div class="mb-3">
                        <label class="form-label" for="<%= txtName.ClientID %>">Tên tag *</label>
                        <asp:TextBox ID="txtName" runat="server" CssClass="form-control" MaxLength="50" />
                        <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtName" Display="Dynamic"
                            ErrorMessage="Hãy nhập tên tag." CssClass="text-danger small" ValidationGroup="Tag" />
                    </div>
                    <asp:Button ID="btnSave" runat="server" Text="Lưu" CssClass="btn btn-dark" ValidationGroup="Tag" OnClick="btnSave_Click" />
                    <asp:Button ID="btnCancel" runat="server" Text="Hủy" CssClass="btn btn-outline-secondary" CausesValidation="false" OnClick="btnCancel_Click" />
                </asp:Panel>
            </div>
        </div>
        <div class="col-lg-8">
            <div class="card-box p-0">
                <asp:GridView ID="gvTags" runat="server" AutoGenerateColumns="false" GridLines="None" CssClass="table table-hover align-middle admin-table mb-0"
                    DataKeyNames="TagId" OnRowCommand="gvTags_RowCommand" EmptyDataText="Chưa có tag.">
                    <Columns>
                        <asp:TemplateField HeaderText="Tag"><ItemTemplate><b><%#: Eval("TagName") %></b> <span class="tag-chip"><%#: Eval("Slug") %></span></ItemTemplate></asp:TemplateField>
                        <asp:TemplateField HeaderText="Số bài"><ItemTemplate><%# Eval("ArticleCount") %></ItemTemplate></asp:TemplateField>
                        <asp:TemplateField HeaderText="Thao tác" ItemStyle-CssClass="text-nowrap">
                            <ItemTemplate>
                                <asp:LinkButton runat="server" CssClass="btn btn-sm btn-outline-dark" CommandName="EditRow" CommandArgument='<%# Eval("TagId") %>' CausesValidation="false" ToolTip="Sửa"><i class="bi bi-pencil"></i></asp:LinkButton>
                                <asp:LinkButton runat="server" CssClass="btn btn-sm btn-outline-danger" CommandName="Del" CommandArgument='<%# Eval("TagId") %>' CausesValidation="false"
                                    OnClientClick="return confirm('Xóa tag này? Tag sẽ được gỡ khỏi các bài viết.');" ToolTip="Xóa"><i class="bi bi-trash"></i></asp:LinkButton>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </div>
</asp:Content>

<%@ Page Title="Chuyên mục" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="Categories.aspx.cs" Inherits="TechNews.Admin.CategoriesPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-head"><div><div class="crumb">Nội dung / Chuyên mục</div><h1>Quản lý chuyên mục</h1></div></div>
    <asp:Literal ID="litMsg" runat="server" EnableViewState="false" />
    <div class="row g-4">
        <div class="col-lg-4">
            <div class="card-box">
                <h2 class="card-title-lg"><asp:Literal ID="litFormTitle" runat="server" Text="Thêm chuyên mục" /></h2>
                <asp:HiddenField ID="hfId" runat="server" Value="0" />
                <asp:Panel ID="pnlForm" runat="server" DefaultButton="btnSave">
                    <div class="mb-3">
                        <label class="form-label" for="<%= txtName.ClientID %>">Tên chuyên mục *</label>
                        <asp:TextBox ID="txtName" runat="server" CssClass="form-control" MaxLength="100" />
                        <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtName" Display="Dynamic"
                            ErrorMessage="Hãy nhập tên chuyên mục." CssClass="text-danger small" ValidationGroup="Cat" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label" for="<%= txtDesc.ClientID %>">Mô tả</label>
                        <asp:TextBox ID="txtDesc" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="3" MaxLength="300" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label" for="<%= txtSort.ClientID %>">Thứ tự hiển thị</label>
                        <asp:TextBox ID="txtSort" runat="server" CssClass="form-control" Text="0" MaxLength="5" />
                        <asp:CompareValidator ID="cmpSort" runat="server" ControlToValidate="txtSort" Operator="DataTypeCheck" Type="Integer"
                            Display="Dynamic" ErrorMessage="Thứ tự phải là số nguyên." CssClass="text-danger small" ValidationGroup="Cat" />
                    </div>
                    <div class="form-check mb-3">
                        <asp:CheckBox ID="chkActive" runat="server" CssClass="form-check-input" Checked="true" />
                        <label class="form-check-label" for="<%= chkActive.ClientID %>">Hiển thị trên trang người dùng</label>
                    </div>
                    <asp:Button ID="btnSave" runat="server" Text="Lưu" CssClass="btn btn-dark" ValidationGroup="Cat" OnClick="btnSave_Click" />
                    <asp:Button ID="btnCancel" runat="server" Text="Hủy" CssClass="btn btn-outline-secondary" CausesValidation="false" OnClick="btnCancel_Click" />
                </asp:Panel>
            </div>
        </div>
        <div class="col-lg-8">
            <div class="card-box p-0">
                <asp:GridView ID="gvCategories" runat="server" AutoGenerateColumns="false" GridLines="None" CssClass="table table-hover align-middle admin-table mb-0"
                    DataKeyNames="CategoryId" OnRowCommand="gvCategories_RowCommand" EmptyDataText="Chưa có chuyên mục.">
                    <Columns>
                        <asp:TemplateField HeaderText="Chuyên mục">
                            <ItemTemplate>
                                <span class="cat-dot" style="background:<%# UiHelper.CatColor(Eval("CategoryId")) %>"></span><b><%#: Eval("CategoryName") %></b>
                                <div class="small text-muted"><%#: Eval("Slug") %></div>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Số bài"><ItemTemplate><%# Eval("ArticleCount") %></ItemTemplate></asp:TemplateField>
                        <asp:TemplateField HeaderText="Thứ tự"><ItemTemplate><%# Eval("SortOrder") %></ItemTemplate></asp:TemplateField>
                        <asp:TemplateField HeaderText="Hiển thị">
                            <ItemTemplate><%# (bool)Eval("IsActive") ? "<span class=\"badge text-bg-success\">Hiện</span>" : "<span class=\"badge text-bg-secondary\">Ẩn</span>" %></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Thao tác" ItemStyle-CssClass="text-nowrap">
                            <ItemTemplate>
                                <asp:LinkButton runat="server" CssClass="btn btn-sm btn-outline-dark" CommandName="EditRow" CommandArgument='<%# Eval("CategoryId") %>' CausesValidation="false" ToolTip="Sửa"><i class="bi bi-pencil"></i></asp:LinkButton>
                                <asp:LinkButton runat="server" CssClass="btn btn-sm btn-outline-danger" CommandName="Del" CommandArgument='<%# Eval("CategoryId") %>' CausesValidation="false"
                                    OnClientClick="return confirm('Xóa chuyên mục này?');" ToolTip="Xóa"><i class="bi bi-trash"></i></asp:LinkButton>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </div>
</asp:Content>

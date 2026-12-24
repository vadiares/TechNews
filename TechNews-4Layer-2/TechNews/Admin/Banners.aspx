<%@ Page Title="Banner" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="Banners.aspx.cs" Inherits="TechNews.Admin.BannersPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-head"><div><div class="crumb">Hệ thống / Banner</div><h1>Quản lý banner</h1></div></div>
    <asp:Literal ID="litMsg" runat="server" EnableViewState="false" />
    <div class="row g-4">
        <div class="col-lg-4">
            <div class="card-box">
                <h2 class="card-title-lg"><asp:Literal ID="litFormTitle" runat="server" Text="Thêm banner" /></h2>
                <asp:HiddenField ID="hfId" runat="server" Value="0" />
                <asp:Panel ID="pnlForm" runat="server" DefaultButton="btnSave">
                    <div class="mb-3">
                        <label class="form-label" for="<%= txtTitle.ClientID %>">Tiêu đề *</label>
                        <asp:TextBox ID="txtTitle" runat="server" CssClass="form-control" MaxLength="150" />
                        <asp:RequiredFieldValidator ID="rfvTitle" runat="server" ControlToValidate="txtTitle" Display="Dynamic"
                            ErrorMessage="Hãy nhập tiêu đề." CssClass="text-danger small" ValidationGroup="Banner" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label" for="<%= txtImage.ClientID %>">Đường dẫn ảnh</label>
                        <asp:TextBox ID="txtImage" runat="server" CssClass="form-control mb-2" MaxLength="500" placeholder="https://... hoặc /Content/..." />
                        <label class="form-label" for="<%= fuImage.ClientID %>">Hoặc tải ảnh lên</label>
                        <asp:FileUpload ID="fuImage" runat="server" CssClass="form-control" accept=".jpg,.jpeg,.png,.gif,.webp" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label" for="<%= txtLink.ClientID %>">Liên kết khi bấm vào</label>
                        <asp:TextBox ID="txtLink" runat="server" CssClass="form-control" MaxLength="500" placeholder="/Default.aspx?cat=tri-tue-nhan-tao" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label" for="<%= txtSort.ClientID %>">Thứ tự</label>
                        <asp:TextBox ID="txtSort" runat="server" CssClass="form-control" Text="0" MaxLength="5" />
                        <asp:CompareValidator ID="cmpSort" runat="server" ControlToValidate="txtSort" Operator="DataTypeCheck" Type="Integer"
                            Display="Dynamic" ErrorMessage="Thứ tự phải là số nguyên." CssClass="text-danger small" ValidationGroup="Banner" />
                    </div>
                    <div class="form-check mb-3">
                        <asp:CheckBox ID="chkActive" runat="server" CssClass="form-check-input" Checked="true" />
                        <label class="form-check-label" for="<%= chkActive.ClientID %>">Đang hiển thị</label>
                    </div>
                    <asp:Button ID="btnSave" runat="server" Text="Lưu" CssClass="btn btn-dark" ValidationGroup="Banner" OnClick="btnSave_Click" />
                    <asp:Button ID="btnCancel" runat="server" Text="Hủy" CssClass="btn btn-outline-secondary" CausesValidation="false" OnClick="btnCancel_Click" />
                </asp:Panel>
            </div>
        </div>
        <div class="col-lg-8">
            <div class="card-box p-0">
                <asp:GridView ID="gvBanners" runat="server" AutoGenerateColumns="false" GridLines="None" CssClass="table table-hover align-middle admin-table mb-0"
                    DataKeyNames="BannerId" OnRowCommand="gvBanners_RowCommand" EmptyDataText="Chưa có banner.">
                    <Columns>
                        <asp:TemplateField HeaderText="Ảnh"><ItemTemplate><img class="banner-thumb" src="<%# UiHelper.Url(Eval("ImageUrl") as string) %>" alt="" /></ItemTemplate></asp:TemplateField>
                        <asp:TemplateField HeaderText="Banner"><ItemTemplate><b><%#: Eval("Title") %></b><div class="small text-muted"><%#: Eval("LinkUrl") %></div></ItemTemplate></asp:TemplateField>
                        <asp:TemplateField HeaderText="Thứ tự"><ItemTemplate><%# Eval("SortOrder") %></ItemTemplate></asp:TemplateField>
                        <asp:TemplateField HeaderText="Trạng thái">
                            <ItemTemplate><%# (bool)Eval("IsActive") ? "<span class=\"badge text-bg-success\">Hiện</span>" : "<span class=\"badge text-bg-secondary\">Ẩn</span>" %></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Thao tác" ItemStyle-CssClass="text-nowrap">
                            <ItemTemplate>
                                <asp:LinkButton runat="server" CssClass="btn btn-sm btn-outline-dark" CommandName="EditRow" CommandArgument='<%# Eval("BannerId") %>' CausesValidation="false" ToolTip="Sửa"><i class="bi bi-pencil"></i></asp:LinkButton>
                                <asp:LinkButton runat="server" CssClass="btn btn-sm btn-outline-danger" CommandName="Del" CommandArgument='<%# Eval("BannerId") %>' CausesValidation="false"
                                    OnClientClick="return confirm('Xóa banner này?');" ToolTip="Xóa"><i class="bi bi-trash"></i></asp:LinkButton>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </div>
</asp:Content>

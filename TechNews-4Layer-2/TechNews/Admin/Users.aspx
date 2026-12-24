<%@ Page Title="Người dùng" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="Users.aspx.cs" Inherits="TechNews.Admin.UsersPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-head"><div><div class="crumb">Hệ thống / Người dùng &amp; phân quyền</div><h1>Người dùng &amp; phân quyền</h1></div></div>
    <asp:Literal ID="litMsg" runat="server" EnableViewState="false" />
    <div class="row g-4">
        <div class="col-lg-4">
            <div class="card-box">
                <h2 class="card-title-lg"><asp:Literal ID="litFormTitle" runat="server" Text="Thêm người dùng" /></h2>
                <asp:HiddenField ID="hfId" runat="server" Value="0" />
                <asp:Panel ID="pnlForm" runat="server" DefaultButton="btnSave">
                    <div class="mb-3">
                        <label class="form-label" for="<%= txtUsername.ClientID %>">Tên đăng nhập *</label>
                        <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" MaxLength="50" />
                        <asp:RequiredFieldValidator ID="rfvUser" runat="server" ControlToValidate="txtUsername" Display="Dynamic"
                            ErrorMessage="Hãy nhập tên đăng nhập." CssClass="text-danger small" ValidationGroup="User" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label" for="<%= txtFullName.ClientID %>">Họ và tên *</label>
                        <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control" MaxLength="100" />
                        <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtFullName" Display="Dynamic"
                            ErrorMessage="Hãy nhập họ tên." CssClass="text-danger small" ValidationGroup="User" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label" for="<%= txtEmail.ClientID %>">Email *</label>
                        <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" MaxLength="100" />
                        <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmail" Display="Dynamic"
                            ErrorMessage="Hãy nhập email." CssClass="text-danger small" ValidationGroup="User" />
                        <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmail" Display="Dynamic"
                            ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$" ErrorMessage="Email không hợp lệ." CssClass="text-danger small" ValidationGroup="User" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label" for="<%= txtPassword.ClientID %>"><asp:Literal ID="litPassLabel" runat="server" Text="Mật khẩu *" /></label>
                        <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" CssClass="form-control" MaxLength="100" autocomplete="new-password" />
                        <div class="form-text"><asp:Literal ID="litPassHelp" runat="server" Text="Tối thiểu 6 ký tự." /></div>
                    </div>
                    <div class="mb-3">
                        <label class="form-label" for="<%= ddlRole.ClientID %>">Vai trò</label>
                        <asp:DropDownList ID="ddlRole" runat="server" CssClass="form-select" DataTextField="RoleName" DataValueField="RoleId" />
                        <div class="form-text">Admin: toàn quyền · Editor: quản lý nội dung · User: đọc &amp; bình luận.</div>
                    </div>
                    <div class="form-check mb-3">
                        <asp:CheckBox ID="chkActive" runat="server" CssClass="form-check-input" Checked="true" />
                        <label class="form-check-label" for="<%= chkActive.ClientID %>">Tài khoản đang hoạt động</label>
                    </div>
                    <asp:Button ID="btnSave" runat="server" Text="Lưu" CssClass="btn btn-dark" ValidationGroup="User" OnClick="btnSave_Click" />
                    <asp:Button ID="btnCancel" runat="server" Text="Hủy" CssClass="btn btn-outline-secondary" CausesValidation="false" OnClick="btnCancel_Click" />
                </asp:Panel>
            </div>
        </div>
        <div class="col-lg-8">
            <asp:Panel ID="pnlSearch" runat="server" DefaultButton="btnSearch" CssClass="row g-2 mb-3">
                <div class="col-md-8"><asp:TextBox ID="txtKeyword" runat="server" CssClass="form-control" placeholder="Tìm theo tên đăng nhập, họ tên, email..." MaxLength="100" /></div>
                <div class="col-md-4"><asp:Button ID="btnSearch" runat="server" Text="Tìm" CssClass="btn btn-outline-dark w-100" CausesValidation="false" OnClick="btnSearch_Click" /></div>
            </asp:Panel>
            <div class="card-box p-0">
                <asp:GridView ID="gvUsers" runat="server" AutoGenerateColumns="false" GridLines="None" CssClass="table table-hover align-middle admin-table mb-0"
                    DataKeyNames="UserId" OnRowCommand="gvUsers_RowCommand" EmptyDataText="Không có người dùng.">
                    <Columns>
                        <asp:TemplateField HeaderText="Người dùng">
                            <ItemTemplate><b><%#: Eval("FullName") %></b><div class="small text-muted"><%#: Eval("Username") %> · <%#: Eval("Email") %></div></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Vai trò"><ItemTemplate><span class="role-chip dark"><%#: Eval("RoleName") %></span></ItemTemplate></asp:TemplateField>
                        <asp:TemplateField HeaderText="Trạng thái">
                            <ItemTemplate><%# (bool)Eval("IsActive") ? "<span class=\"badge text-bg-success\">Hoạt động</span>" : "<span class=\"badge text-bg-danger\">Đã khóa</span>" %></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Thao tác" ItemStyle-CssClass="text-nowrap">
                            <ItemTemplate>
                                <asp:LinkButton runat="server" CssClass="btn btn-sm btn-outline-dark" CommandName="EditRow" CommandArgument='<%# Eval("UserId") %>' CausesValidation="false" ToolTip="Sửa"><i class="bi bi-pencil"></i></asp:LinkButton>
                                <asp:LinkButton runat="server" CssClass="btn btn-sm btn-outline-danger" CommandName="Del" CommandArgument='<%# Eval("UserId") %>' CausesValidation="false"
                                    OnClientClick="return confirm('Xóa người dùng này? (Nếu đã có bài viết/bình luận thì hãy khóa tài khoản thay vì xóa.)');" ToolTip="Xóa"><i class="bi bi-trash"></i></asp:LinkButton>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </div>
</asp:Content>

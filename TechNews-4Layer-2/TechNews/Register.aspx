<%@ Page Title="Đăng ký" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="TechNews.RegisterPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="auth-wrap">
        <div class="auth-card">
            <h1>Đăng ký</h1>
            <p class="text-muted">Tạo tài khoản để bình luận và lưu bài viết.</p>
            <asp:Literal ID="litMsg" runat="server" EnableViewState="false" />
            <asp:Panel ID="pnlRegister" runat="server" DefaultButton="btnRegister">
                <div class="mb-3">
                    <label class="form-label" for="<%= txtUsername.ClientID %>">Tên đăng nhập</label>
                    <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" MaxLength="50" />
                    <asp:RequiredFieldValidator ID="rfvUser" runat="server" ControlToValidate="txtUsername" Display="Dynamic"
                        ErrorMessage="Nhập tên đăng nhập." CssClass="text-danger small" ValidationGroup="Reg" />
                    <asp:RegularExpressionValidator ID="revUser" runat="server" ControlToValidate="txtUsername" Display="Dynamic"
                        ValidationExpression="^[A-Za-z0-9_.]{3,50}$" ErrorMessage="3-50 ký tự: chữ, số, dấu chấm, gạch dưới."
                        CssClass="text-danger small" ValidationGroup="Reg" />
                </div>
                <div class="mb-3">
                    <label class="form-label" for="<%= txtFullName.ClientID %>">Họ và tên</label>
                    <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control" MaxLength="100" />
                    <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtFullName" Display="Dynamic"
                        ErrorMessage="Nhập họ tên." CssClass="text-danger small" ValidationGroup="Reg" />
                </div>
                <div class="mb-3">
                    <label class="form-label" for="<%= txtEmail.ClientID %>">Email</label>
                    <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" MaxLength="100" TextMode="Email" />
                    <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmail" Display="Dynamic"
                        ErrorMessage="Nhập email." CssClass="text-danger small" ValidationGroup="Reg" />
                    <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmail" Display="Dynamic"
                        ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$" ErrorMessage="Email không hợp lệ."
                        CssClass="text-danger small" ValidationGroup="Reg" />
                </div>
                <div class="mb-3">
                    <label class="form-label" for="<%= txtPassword.ClientID %>">Mật khẩu</label>
                    <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" CssClass="form-control" MaxLength="100" />
                    <asp:RequiredFieldValidator ID="rfvPass" runat="server" ControlToValidate="txtPassword" Display="Dynamic"
                        ErrorMessage="Nhập mật khẩu." CssClass="text-danger small" ValidationGroup="Reg" />
                    <asp:RegularExpressionValidator ID="revPass" runat="server" ControlToValidate="txtPassword" Display="Dynamic"
                        ValidationExpression="^.{6,100}$" ErrorMessage="Mật khẩu tối thiểu 6 ký tự."
                        CssClass="text-danger small" ValidationGroup="Reg" />
                </div>
                <div class="mb-3">
                    <label class="form-label" for="<%= txtConfirm.ClientID %>">Nhập lại mật khẩu</label>
                    <asp:TextBox ID="txtConfirm" runat="server" TextMode="Password" CssClass="form-control" MaxLength="100" />
                    <asp:CompareValidator ID="cmpPass" runat="server" ControlToValidate="txtConfirm" ControlToCompare="txtPassword"
                        Display="Dynamic" ErrorMessage="Mật khẩu nhập lại không khớp." CssClass="text-danger small" ValidationGroup="Reg" />
                </div>
                <asp:Button ID="btnRegister" runat="server" Text="Tạo tài khoản" CssClass="btn btn-dark w-100" ValidationGroup="Reg" OnClick="btnRegister_Click" />
            </asp:Panel>
            <p class="mt-3 mb-0 small">Đã có tài khoản? <a href="~/Login.aspx" runat="server">Đăng nhập</a></p>
        </div>
    </div>
</asp:Content>

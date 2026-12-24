<%@ Page Title="Đăng nhập" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="TechNews.LoginPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="auth-wrap">
        <div class="auth-card">
            <h1>Đăng nhập</h1>
            <p class="text-muted">Đăng nhập để bình luận và lưu bài viết.</p>
            <asp:Literal ID="litMsg" runat="server" EnableViewState="false" />
            <asp:Panel ID="pnlLogin" runat="server" DefaultButton="btnLogin">
                <div class="mb-3">
                    <label class="form-label" for="<%= txtUsername.ClientID %>">Tên đăng nhập</label>
                    <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" MaxLength="50" autocomplete="username" />
                    <asp:RequiredFieldValidator ID="rfvUser" runat="server" ControlToValidate="txtUsername" Display="Dynamic"
                        ErrorMessage="Nhập tên đăng nhập." CssClass="text-danger small" ValidationGroup="Login" />
                </div>
                <div class="mb-3">
                    <label class="form-label" for="<%= txtPassword.ClientID %>">Mật khẩu</label>
                    <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" CssClass="form-control" MaxLength="100" autocomplete="current-password" />
                    <asp:RequiredFieldValidator ID="rfvPass" runat="server" ControlToValidate="txtPassword" Display="Dynamic"
                        ErrorMessage="Nhập mật khẩu." CssClass="text-danger small" ValidationGroup="Login" />
                </div>
                <div class="form-check mb-3">
                    <asp:CheckBox ID="chkRemember" runat="server" CssClass="form-check-input" />
                    <label class="form-check-label" for="<%= chkRemember.ClientID %>">Ghi nhớ đăng nhập</label>
                </div>
                <asp:Button ID="btnLogin" runat="server" Text="Đăng nhập" CssClass="btn btn-dark w-100" ValidationGroup="Login" OnClick="btnLogin_Click" />
            </asp:Panel>
            <p class="mt-3 mb-0 small">Chưa có tài khoản? <a href="~/Register.aspx" runat="server">Đăng ký</a></p>
        </div>
    </div>
</asp:Content>

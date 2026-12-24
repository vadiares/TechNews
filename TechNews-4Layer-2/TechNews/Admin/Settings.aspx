<%@ Page Title="Cấu hình" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="Settings.aspx.cs" Inherits="TechNews.Admin.SettingsPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-head">
        <div><div class="crumb">Hệ thống / Cấu hình</div><h1>Cấu hình site</h1></div>
        <asp:Button ID="btnSave" runat="server" Text="Lưu cấu hình" CssClass="btn btn-dark" OnClick="btnSave_Click" />
    </div>
    <asp:Literal ID="litMsg" runat="server" EnableViewState="false" />
    <div class="card-box">
        <asp:Repeater ID="rptSettings" runat="server">
            <ItemTemplate>
                <div class="row g-2 mb-3 align-items-center">
                    <div class="col-md-3"><b><%#: Eval("SettingKey") %></b><div class="small text-muted"><%#: Eval("Description") %></div></div>
                    <div class="col-md-9">
                        <asp:HiddenField ID="hfKey" runat="server" Value='<%# Eval("SettingKey") %>' />
                        <asp:TextBox ID="txtValue" runat="server" CssClass="form-control" MaxLength="500" Text='<%# Eval("SettingValue") %>' />
                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>
</asp:Content>

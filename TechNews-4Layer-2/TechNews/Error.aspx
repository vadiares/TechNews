<%@ Page Title="Có lỗi xảy ra" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Error.aspx.cs" Inherits="TechNews.ErrorPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container-xl py-5 text-center">
        <div class="hero-kicker">$ echo $?</div>
        <h1 class="hero-title"><asp:Literal ID="litTitle" runat="server" /></h1>
        <p class="lead"><asp:Literal ID="litText" runat="server" /></p>
        <a class="btn btn-dark" href="~/Default.aspx" runat="server">Về trang chủ</a>
    </div>
</asp:Content>

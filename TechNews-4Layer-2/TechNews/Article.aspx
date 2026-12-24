<%@ Page Title="" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Article.aspx.cs" Inherits="TechNews.ArticlePage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="read-progress"><span id="readBar"></span></div>

    <asp:PlaceHolder ID="phMissing" runat="server" Visible="false">
        <div class="container-xl py-5">
            <div class="alert alert-warning">Không tìm thấy bài viết (có thể đã bị gỡ). <a href="~/Default.aspx" runat="server">Về trang chủ</a></div>
        </div>
    </asp:PlaceHolder>

    <asp:PlaceHolder ID="phArticle" runat="server">
        <div class="container-xl py-4">
            <div class="row g-4">
                <!-- Mục lục (tự sinh từ các thẻ h2 do CKEditor tạo) -->
                <aside class="col-lg-3 order-2 order-lg-1">
                    <div class="toc-box" id="tocBox">
                        <h4 class="side-title">MỤC LỤC</h4>
                        <ol id="tocList"></ol>
                    </div>
                    <p class="toc-note">Mục lục tự sinh từ các thẻ &lt;h2&gt; trong nội dung CKEditor.</p>
                </aside>

                <article class="col-lg-6 order-1 order-lg-2">
                    <div class="mb-2"><asp:Literal ID="litCategory" runat="server" /></div>
                    <h1 class="article-title"><asp:Literal ID="litTitle" runat="server" /></h1>

                    <div class="meta-grid">
                        <div><small>TÁC GIẢ</small><b><asp:Literal ID="litAuthor" runat="server" /></b></div>
                        <div><small>NGÀY ĐĂNG</small><b><asp:Literal ID="litDate" runat="server" /></b></div>
                        <div><small>THỜI GIAN ĐỌC</small><b><asp:Literal ID="litRead" runat="server" /></b></div>
                        <div><small>LƯỢT XEM</small><b><asp:Literal ID="litViews" runat="server" /></b></div>
                    </div>

                    <asp:PlaceHolder ID="phSummary" runat="server">
                        <div class="tldr"><b>TL;DR · Summary</b><div class="tldr-body"><asp:Literal ID="litSummary" runat="server" Mode="PassThrough" /></div></div>
                    </asp:PlaceHolder>

                    <div class="mb-3">
                        <asp:Button ID="btnSummary" runat="server" Text="AI tóm tắt bài này" CssClass="btn btn-outline-primary btn-sm" CausesValidation="false" OnClick="btnSummary_Click" />
                        <asp:Literal ID="litAi" runat="server" EnableViewState="false" />
                    </div>

                    <div class="article-cover"><asp:Literal ID="litThumb" runat="server" /></div>

                    <div class="article-content" id="articleContent"><asp:Literal ID="litContent" runat="server" Mode="PassThrough" /></div>

                    <div class="article-tags"><asp:Literal ID="litTags" runat="server" /></div>

                    <div class="mt-3">
                        <asp:LinkButton ID="btnBookmark" runat="server" CssClass="btn btn-outline-dark btn-sm" CausesValidation="false" OnClick="btnBookmark_Click" />
                        <asp:HyperLink ID="lnkBack" runat="server" NavigateUrl="~/Default.aspx" CssClass="btn btn-link btn-sm">← về danh sách</asp:HyperLink>
                    </div>
                </article>

                <!-- Bình luận = "ghi chú bên lề" -->
                <aside class="col-lg-3 order-3" id="comments">
                    <h4 class="side-title">GHI CHÚ BÊN LỀ · <asp:Literal ID="litCommentCount" runat="server" /></h4>
                    <asp:Repeater ID="rptComments" runat="server" EnableViewState="false">
                        <ItemTemplate>
                            <div class="sticky-note">
                                <p><%#: Eval("Content") %></p>
                                <small><%#: Eval("UserName") %> · <%# ((DateTime)Eval("CreatedAt")).ToString("dd/MM") %></small>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>

                    <div class="comment-form">
                        <asp:Literal ID="litMsg" runat="server" EnableViewState="false" />
                        <asp:Panel ID="pnlComment" runat="server" DefaultButton="btnSend">
                            <label class="form-label fw-semibold" for="<%= txtComment.ClientID %>">Viết ghi chú</label>
                            <asp:TextBox ID="txtComment" runat="server" TextMode="MultiLine" Rows="4" MaxLength="1000" CssClass="form-control" />
                            <asp:RequiredFieldValidator ID="rfvComment" runat="server" ControlToValidate="txtComment" Display="Dynamic"
                                ErrorMessage="Hãy nhập nội dung bình luận." CssClass="text-danger small" ValidationGroup="Comment" />
                            <asp:RegularExpressionValidator ID="revComment" runat="server" ControlToValidate="txtComment" Display="Dynamic"
                                ValidationExpression="^[\s\S]{0,1000}$" ErrorMessage="Bình luận tối đa 1000 ký tự." CssClass="text-danger small" ValidationGroup="Comment" />
                            <asp:Button ID="btnSend" runat="server" Text="Gửi bình luận" CssClass="btn btn-dark btn-sm mt-2" ValidationGroup="Comment" OnClick="btnSend_Click" />
                        </asp:Panel>
                        <asp:PlaceHolder ID="phLoginHint" runat="server">
                            <p class="mb-2">Viết ghi chú (cần đăng nhập)</p>
                            <asp:HyperLink ID="lnkLogin" runat="server" CssClass="btn btn-dark btn-sm">Đăng nhập để bình luận</asp:HyperLink>
                        </asp:PlaceHolder>
                    </div>
                </aside>
            </div>
        </div>
    </asp:PlaceHolder>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ScriptContent" runat="server">
    <script>
        (function () {
            var box = document.getElementById('articleContent');
            var list = document.getElementById('tocList');
            var tocBox = document.getElementById('tocBox');
            if (!box || !list) return;
            var heads = box.querySelectorAll('h2');
            if (!heads.length) { if (tocBox) tocBox.style.display = 'none'; var n = document.querySelector('.toc-note'); if (n) n.style.display = 'none'; }
            heads.forEach(function (h, i) {
                h.id = 'muc-' + (i + 1);
                var li = document.createElement('li');
                var a = document.createElement('a');
                a.href = '#muc-' + (i + 1);
                a.textContent = h.textContent;
                li.appendChild(a); list.appendChild(li);
            });
            var bar = document.getElementById('readBar');
            window.addEventListener('scroll', function () {
                var h = document.documentElement;
                var p = h.scrollTop / Math.max(1, (h.scrollHeight - h.clientHeight));
                if (bar) bar.style.width = (p * 100) + '%';
            });
        })();
    </script>
</asp:Content>

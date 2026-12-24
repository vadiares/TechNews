<%@ Page Title="Soạn bài viết" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="ArticleEdit.aspx.cs" Inherits="TechNews.Admin.ArticleEditPage" ValidateRequest="false" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-head">
        <div><div class="crumb"><a href="Articles.aspx">Bài viết</a> / <asp:Literal ID="litCrumb" runat="server" /></div><h1>Soạn bài viết</h1></div>
        <div class="d-flex gap-2">
            <asp:Button ID="btnDraft" runat="server" Text="Lưu nháp" CssClass="btn btn-outline-dark" ValidationGroup="Art" OnClientClick="syncEditors();" OnClick="btnDraft_Click" />
            <asp:Button ID="btnPublish" runat="server" Text="Đăng bài" CssClass="btn btn-dark" ValidationGroup="Art" OnClientClick="syncEditors();" OnClick="btnPublish_Click" />
        </div>
    </div>
    <asp:Literal ID="litMsg" runat="server" EnableViewState="false" />

    <div class="row g-4">
        <div class="col-xl-8">
            <div class="card-box">
                <div class="mb-3">
                    <label class="form-label" for="<%= txtTitle.ClientID %>">Tiêu đề *</label>
                    <asp:TextBox ID="txtTitle" runat="server" CssClass="form-control form-control-lg" MaxLength="250" />
                    <asp:RequiredFieldValidator ID="rfvTitle" runat="server" ControlToValidate="txtTitle" Display="Dynamic"
                        ErrorMessage="Hãy nhập tiêu đề." CssClass="text-danger small" ValidationGroup="Art" />
                </div>
                <div class="row g-3 mb-3">
                    <div class="col-md-6">
                        <label class="form-label" for="<%= ddlCategory.ClientID %>">Chuyên mục *</label>
                        <asp:DropDownList ID="ddlCategory" runat="server" CssClass="form-select" DataTextField="CategoryName" DataValueField="CategoryId" />
                    </div>
                    <div class="col-md-6">
                        <label class="form-label" for="<%= txtTags.ClientID %>">Tag (cách nhau bằng dấu phẩy)</label>
                        <asp:TextBox ID="txtTags" runat="server" CssClass="form-control" MaxLength="300" placeholder="ai, chatgpt, bao mat" />
                    </div>
                </div>
                <div class="mb-3">
                    <label class="form-label" for="<%= txtSummary.ClientID %>">Mô tả ngắn (TL;DR)</label>
                    <asp:TextBox ID="txtSummary" runat="server" TextMode="MultiLine" Rows="4" CssClass="form-control" />
                </div>
                <div class="mb-3">
                    <asp:Button ID="btnAi" runat="server" Text="AI gợi ý tiêu đề và tag" CssClass="btn btn-outline-primary btn-sm" CausesValidation="false" OnClientClick="syncEditors();" OnClick="btnAi_Click" />
                    <asp:Literal ID="litAi" runat="server" EnableViewState="false" />
                </div>
                <div class="mb-1">
                    <label class="form-label" for="<%= txtContent.ClientID %>">Nội dung chi tiết *</label>
                    <asp:TextBox ID="txtContent" runat="server" TextMode="MultiLine" Rows="16" CssClass="form-control" />
                </div>
                <div class="form-text">Dùng Heading 2 cho các mục lớn, trang bài viết sẽ tự sinh mục lục từ đó. Ảnh chèn qua nút tải ảnh (hoặc kéo-thả, dán ảnh vào khung) sẽ lưu vào thư mục Uploads.</div>
                <div id="editorWarn" class="text-danger small mt-1"></div>
            </div>
        </div>

        <div class="col-xl-4">
            <div class="card-box mb-4">
                <h2 class="card-title-lg">Xuất bản</h2>
                <div class="mb-2">Trạng thái hiện tại: <asp:Literal ID="litStatus" runat="server" /></div>
                <div class="form-check mb-2">
                    <asp:CheckBox ID="chkFeatured" runat="server" CssClass="form-check-input" />
                    <label class="form-check-label" for="<%= chkFeatured.ClientID %>">Bài nổi bật</label>
                </div>
                <div class="small text-muted">“Lưu nháp” đặt trạng thái Nháp (khách không thấy). “Đăng bài” hiển thị ngay trên trang người dùng.</div>
            </div>

            <div class="card-box">
                <h2 class="card-title-lg">Ảnh đại diện</h2>
                <div class="mb-2"><asp:Image ID="imgThumb" runat="server" CssClass="img-fluid rounded border" Visible="false" /></div>
                <label class="form-label" for="<%= txtThumb.ClientID %>">Đường dẫn ảnh (URL)</label>
                <asp:TextBox ID="txtThumb" runat="server" CssClass="form-control mb-2" MaxLength="500" placeholder="https://... hoặc /Content/ArticleImages/..." />
                <label class="form-label" for="<%= fuThumb.ClientID %>">Hoặc tải ảnh lên (tối đa 5 MB)</label>
                <asp:FileUpload ID="fuThumb" runat="server" CssClass="form-control" accept=".jpg,.jpeg,.png,.gif,.webp" />
            </div>
        </div>
    </div>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ScriptContent" runat="server">
    <script src="https://cdn.ckeditor.com/ckeditor5/41.4.2/classic/ckeditor.js"></script>
    <script>
        window.editors = [];

        // Bản CKEditor "classic" trên CDN KHÔNG kèm SimpleUploadAdapter nên tự viết bộ tải ảnh:
        // gửi tệp tới Admin/Upload.ashx và nhận về {"url": "..."} (hoặc {"error": {"message": "..."}}).
        var UPLOAD_URL = '<%= ResolveUrl("~/Admin/Upload.ashx") %>';
        function MyUploadAdapter(loader) { this.loader = loader; this.xhr = null; }
        MyUploadAdapter.prototype.upload = function () {
            var self = this;
            return this.loader.file.then(function (file) {
                return new Promise(function (resolve, reject) {
                    var xhr = self.xhr = new XMLHttpRequest();
                    xhr.open('POST', UPLOAD_URL, true);
                    xhr.responseType = 'json';
                    xhr.withCredentials = true;
                    xhr.setRequestHeader('X-Requested-With', 'XMLHttpRequest');
                    xhr.addEventListener('error', function () { reject('Không kết nối được máy chủ để tải ảnh.'); });
                    xhr.addEventListener('abort', function () { reject(); });
                    xhr.addEventListener('load', function () {
                        var r = xhr.response;
                        if (!r || r.error || !r.url) {
                            reject(r && r.error && r.error.message ? r.error.message : 'Tải ảnh thất bại (HTTP ' + xhr.status + ').');
                            return;
                        }
                        resolve({ default: r.url });
                    });
                    if (xhr.upload) {
                        xhr.upload.addEventListener('progress', function (e) {
                            if (e.lengthComputable) { self.loader.uploadTotal = e.total; self.loader.uploaded = e.loaded; }
                        });
                    }
                    var fd = new FormData();
                    fd.append('upload', file);
                    xhr.send(fd);
                });
            });
        };
        MyUploadAdapter.prototype.abort = function () { if (this.xhr) this.xhr.abort(); };
        function MyUploadAdapterPlugin(editor) {
            editor.plugins.get('FileRepository').createUploadAdapter = function (loader) { return new MyUploadAdapter(loader); };
        }
        function syncEditors() {
            window.editors.forEach(function (ed) { ed.updateSourceElement(); });
        }
        function makeEditor(id, withUpload, minHeight) {
            var toolbar = ['heading', '|', 'bold', 'italic', 'link', 'bulletedList', 'numberedList', '|', 'blockQuote', 'insertTable'];
            if (withUpload) toolbar.push('uploadImage');   // CKEditor 5 v35+ dùng tên 'uploadImage' (tên cũ: 'imageUpload')
            toolbar.push('|', 'undo', 'redo');
            var cfg = {
                extraPlugins: [MyUploadAdapterPlugin],
                toolbar: toolbar,
                heading: {
                    options: [
                        { model: 'paragraph', title: 'Đoạn văn', class: 'ck-heading_paragraph' },
                        { model: 'heading2', view: 'h2', title: 'Heading 2', class: 'ck-heading_heading2' },
                        { model: 'heading3', view: 'h3', title: 'Heading 3', class: 'ck-heading_heading3' }
                    ]
                },
                image: {
                    toolbar: ['imageTextAlternative', 'toggleImageCaption', '|', 'imageStyle:inline', 'imageStyle:block', 'imageStyle:side']
                }
            };
            ClassicEditor.create(document.getElementById(id), cfg).then(function (ed) {
                window.editors.push(ed);
                if (withUpload) {
                    var warn = document.getElementById('editorWarn');
                    if (warn && (!ed.plugins.has('ImageUpload') || !ed.ui.componentFactory.has('uploadImage')))
                        warn.textContent = 'Bản CKEditor đang nạp không có chức năng tải ảnh (thiếu plugin ImageUpload hoặc nút uploadImage). Hãy mở F12 > Console để xem chi tiết.';
                }
                ed.editing.view.change(function (writer) {
                    writer.setStyle('min-height', minHeight + 'px', ed.editing.view.document.getRoot());
                });
            }).catch(function (err) { console.error(err); });
        }
        makeEditor('<%= txtSummary.ClientID %>', false, 110);
        makeEditor('<%= txtContent.ClientID %>', true, 380);
    </script>
</asp:Content>

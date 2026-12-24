<%@ Page Title="Báo cáo thống kê" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="Reports.aspx.cs" Inherits="TechNews.Admin.ReportsPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-head">
        <div>
            <div class="crumb">Báo cáo / Tổng quan · <asp:Literal ID="litRange" runat="server" /> ngày gần nhất</div>
            <h1>Thống kê đọc &amp; tương tác</h1>
        </div>
        <div class="btn-group" role="group">
            <asp:LinkButton ID="lnk14" runat="server" CommandName="range" CommandArgument="14" OnCommand="lnkRange_Command" CausesValidation="false" CssClass="btn btn-outline-dark">14 ngày</asp:LinkButton>
            <asp:LinkButton ID="lnk30" runat="server" CommandName="range" CommandArgument="30" OnCommand="lnkRange_Command" CausesValidation="false" CssClass="btn btn-outline-dark">30 ngày</asp:LinkButton>
            <asp:LinkButton ID="lnk90" runat="server" CommandName="range" CommandArgument="90" OnCommand="lnkRange_Command" CausesValidation="false" CssClass="btn btn-outline-dark">90 ngày</asp:LinkButton>
        </div>
    </div>
    <asp:Literal ID="litMsg" runat="server" EnableViewState="false" />

    <div class="row g-3 mb-4">
        <div class="col-6 col-xl-3"><div class="kpi"><small>LƯỢT XEM</small><b><asp:Literal ID="litViews" runat="server" /></b><span>trong <asp:Literal ID="litViewsDays" runat="server" /> ngày</span></div></div>
        <div class="col-6 col-xl-3"><div class="kpi"><small>BÌNH LUẬN</small><b><asp:Literal ID="litComments" runat="server" /></b><span><asp:Literal ID="litCommentsAvg" runat="server" /></span></div></div>
        <div class="col-6 col-xl-3"><div class="kpi"><small>BÀI ĐANG ĐĂNG</small><b><asp:Literal ID="litPublished" runat="server" /></b><span><asp:Literal ID="litPublishedSub" runat="server" /></span></div></div>
        <div class="col-6 col-xl-3"><div class="kpi"><small>NGƯỜI DÙNG</small><b><asp:Literal ID="litUsers" runat="server" /></b><span><asp:Literal ID="litUsersSub" runat="server" /></span></div></div>
    </div>

    <div class="row g-4 mb-4">
        <div class="col-xl-8">
            <div class="card-box">
                <div class="d-flex justify-content-between align-items-start mb-2">
                    <div><h2 class="card-title-lg">Lượt xem theo ngày</h2><div class="text-muted small">Tổng lượt đọc mỗi ngày trên toàn site (bảng ArticleViewDaily)</div></div>
                    <button type="button" class="btn btn-outline-dark btn-sm" id="btnToggleTable">Xem dạng bảng</button>
                </div>
                <div class="chart-box" id="viewsChartBox"><canvas id="chViews"></canvas></div>
                <div id="viewsTableBox" class="table-responsive" style="display:none;max-height:300px;overflow:auto">
                    <asp:Literal ID="litViewsTable" runat="server" />
                </div>
            </div>
        </div>
        <div class="col-xl-4">
            <div class="card-box h-100">
                <h2 class="card-title-lg">Bài xem nhiều nhất</h2>
                <div class="text-muted small mb-2">Top 7 theo lượt xem</div>
                <div class="chart-box tall"><canvas id="chTop"></canvas></div>
            </div>
        </div>
    </div>

    <div class="row g-4">
        <div class="col-xl-6">
            <div class="card-box">
                <h2 class="card-title-lg">Bình luận theo ngày</h2>
                <div class="text-muted small mb-2">Đồng bộ với khoảng thời gian đã chọn</div>
                <div class="chart-box"><canvas id="chComments"></canvas></div>
            </div>
        </div>
        <div class="col-xl-6">
            <div class="card-box">
                <h2 class="card-title-lg">Số bài theo chuyên mục</h2>
                <div class="text-muted small mb-2">Đếm bài đã đăng, nhóm theo Categories</div>
                <div class="chart-box"><canvas id="chCats"></canvas></div>
            </div>
        </div>
    </div>

    <asp:Literal ID="litData" runat="server" />
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ScriptContent" runat="server">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.3/dist/chart.umd.min.js"></script>
    <script>
        (function () {
            var d = window.reportData;
            if (!d || typeof Chart === 'undefined') return;
            var common = { responsive: true, maintainAspectRatio: false, plugins: { legend: { display: false } } };

            new Chart(document.getElementById('chViews'), {
                type: 'line',
                data: { labels: d.views.labels, datasets: [{ label: 'Lượt xem', data: d.views.values, borderColor: '#2563eb', backgroundColor: 'rgba(37,99,235,.12)', fill: true, tension: .3, pointRadius: 3 }] },
                options: Object.assign({}, common, { scales: { y: { beginAtZero: true, ticks: { precision: 0 } } } })
            });
            new Chart(document.getElementById('chTop'), {
                type: 'bar',
                data: { labels: d.top.labels.map(function (t) { return t.length > 34 ? t.substring(0, 34) + '…' : t; }), datasets: [{ label: 'Lượt xem', data: d.top.values, backgroundColor: '#2563eb', borderRadius: 4 }] },
                options: Object.assign({}, common, { indexAxis: 'y', scales: { x: { beginAtZero: true, ticks: { precision: 0 } } } })
            });
            new Chart(document.getElementById('chComments'), {
                type: 'bar',
                data: { labels: d.comments.labels, datasets: [{ label: 'Bình luận', data: d.comments.values, backgroundColor: '#ea6a38', borderRadius: 4 }] },
                options: Object.assign({}, common, { scales: { y: { beginAtZero: true, ticks: { precision: 0 } } } })
            });
            new Chart(document.getElementById('chCats'), {
                type: 'bar',
                data: { labels: d.cats.labels, datasets: [{ label: 'Số bài', data: d.cats.values, backgroundColor: '#16a571', borderRadius: 4 }] },
                options: Object.assign({}, common, { indexAxis: 'y', scales: { x: { beginAtZero: true, ticks: { precision: 0 } } } })
            });

            var btn = document.getElementById('btnToggleTable');
            btn.addEventListener('click', function () {
                var t = document.getElementById('viewsTableBox'), c = document.getElementById('viewsChartBox');
                var showTable = t.style.display === 'none';
                t.style.display = showTable ? 'block' : 'none';
                c.style.display = showTable ? 'none' : 'block';
                btn.textContent = showTable ? 'Xem dạng biểu đồ' : 'Xem dạng bảng';
            });
        })();
    </script>
</asp:Content>

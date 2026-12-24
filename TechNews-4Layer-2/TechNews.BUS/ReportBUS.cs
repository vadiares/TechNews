using System;
using System.Collections.Generic;
using TechNews.DAL;
using TechNews.DTO;

namespace TechNews.BUS
{
    public static class ReportBUS
    {
        public static OverviewDTO GetOverview(int days) { return ReportDAL.GetOverview(FromDate(days)); }

        private static DateTime FromDate(int days) { return DateTime.Today.AddDays(-(days - 1)); }

        /// <summary>Lượt xem mỗi ngày trong N ngày gần nhất (ngày không có dữ liệu = 0).</summary>
        public static List<DailyPoint> ViewsByDay(int days) { return Fill(ReportDAL.ViewsByDay(FromDate(days)), days); }

        public static List<DailyPoint> CommentsByDay(int days) { return Fill(ReportDAL.CommentsByDay(FromDate(days)), days); }

        public static List<LabelValue> TopArticles(int top) { return ReportDAL.TopArticles(top); }

        public static List<LabelValue> ArticlesByCategory() { return ReportDAL.ArticlesByCategory(); }

        private static List<DailyPoint> Fill(List<DailyPoint> data, int days)
        {
            Dictionary<DateTime, int> map = new Dictionary<DateTime, int>();
            foreach (DailyPoint p in data) map[p.Date.Date] = p.Value;

            List<DailyPoint> result = new List<DailyPoint>();
            for (int i = days - 1; i >= 0; i--)
            {
                DateTime d = DateTime.Today.AddDays(-i);
                int v;
                result.Add(new DailyPoint { Date = d, Value = map.TryGetValue(d, out v) ? v : 0 });
            }
            return result;
        }
    }
}

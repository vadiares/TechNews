using System;
using System.Collections.Generic;
using System.Data;
using TechNews.DTO;
using static TechNews.DAL.DBHelper;

namespace TechNews.DAL
{
    public static class ReportDAL
    {
        public static OverviewDTO GetOverview(DateTime from)
        {
            string sql =
                "SELECT " +
                "(SELECT ISNULL(SUM(ViewCount), 0) FROM ArticleViewDaily WHERE ViewDate >= @from) AS Views, " +
                "(SELECT COUNT(*) FROM Comments WHERE CreatedAt >= @from) AS Comments, " +
                "(SELECT COUNT(*) FROM Articles WHERE Status = 1) AS Published, " +
                "(SELECT COUNT(*) FROM Articles WHERE Status = 0) AS Drafts, " +
                "(SELECT COUNT(*) FROM Categories) AS Categories, " +
                "(SELECT COUNT(*) FROM Users) AS Users, " +
                "(SELECT COUNT(*) FROM Users WHERE RoleId IN (1, 2)) AS Staff";
            DataRow r = GetTable(sql, P("@from", from.Date)).Rows[0];
            return new OverviewDTO
            {
                Views = I(r, "Views"), Comments = I(r, "Comments"), Published = I(r, "Published"), Drafts = I(r, "Drafts"),
                Categories = I(r, "Categories"), Users = I(r, "Users"), Staff = I(r, "Staff")
            };
        }

        public static List<DailyPoint> ViewsByDay(DateTime from)
        {
            return Daily("SELECT ViewDate AS D, SUM(ViewCount) AS V FROM ArticleViewDaily WHERE ViewDate >= @from GROUP BY ViewDate", from);
        }

        public static List<DailyPoint> CommentsByDay(DateTime from)
        {
            return Daily("SELECT CONVERT(date, CreatedAt) AS D, COUNT(*) AS V FROM Comments WHERE CreatedAt >= @from GROUP BY CONVERT(date, CreatedAt)", from);
        }

        private static List<DailyPoint> Daily(string sql, DateTime from)
        {
            List<DailyPoint> list = new List<DailyPoint>();
            foreach (DataRow r in GetTable(sql, P("@from", from.Date)).Rows)
                list.Add(new DailyPoint { Date = D(r, "D").Date, Value = I(r, "V") });
            return list;
        }

        public static List<LabelValue> TopArticles(int top)
        {
            List<LabelValue> list = new List<LabelValue>();
            foreach (DataRow r in GetTable("SELECT TOP (@n) Title, ViewCount FROM Articles WHERE Status = 1 ORDER BY ViewCount DESC, CreatedAt DESC", P("@n", top)).Rows)
                list.Add(new LabelValue { Label = S(r, "Title"), Value = I(r, "ViewCount") });
            return list;
        }

        public static List<LabelValue> ArticlesByCategory()
        {
            List<LabelValue> list = new List<LabelValue>();
            string sql = "SELECT c.CategoryName, COUNT(a.ArticleId) AS N FROM Categories c " +
                         "LEFT JOIN Articles a ON a.CategoryId = c.CategoryId AND a.Status = 1 GROUP BY c.CategoryName, c.SortOrder ORDER BY COUNT(a.ArticleId) DESC, c.SortOrder";
            foreach (DataRow r in GetTable(sql).Rows)
                list.Add(new LabelValue { Label = S(r, "CategoryName"), Value = I(r, "N") });
            return list;
        }
    }
}

using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using TechNews.DTO;
using static TechNews.DAL.DBHelper;

namespace TechNews.DAL
{
    public static class ArticleDAL
    {
        // Danh sách cột dùng chung (không gồm Content để truy vấn danh sách nhẹ hơn)
        private const string Cols =
            "a.ArticleId, a.Title, a.Slug, a.Summary, a.ThumbnailUrl, a.CategoryId, a.AuthorId, a.Status, a.IsFeatured, a.ViewCount, " +
            "a.CreatedAt, a.UpdatedAt, LEN(a.Content) AS ContentLength, c.CategoryName, c.Slug AS CategorySlug, u.FullName AS AuthorName, " +
            "ISNULL(STUFF((SELECT '|' + t.TagName FROM ArticleTags x JOIN Tags t ON t.TagId = x.TagId WHERE x.ArticleId = a.ArticleId ORDER BY t.TagId " +
            "FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, ''), '') AS TagNames, " +
            "ISNULL(STUFF((SELECT '|' + t.Slug FROM ArticleTags x JOIN Tags t ON t.TagId = x.TagId WHERE x.ArticleId = a.ArticleId ORDER BY t.TagId " +
            "FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, ''), '') AS TagSlugs ";

        private const string From =
            "FROM Articles a JOIN Categories c ON c.CategoryId = a.CategoryId JOIN Users u ON u.UserId = a.AuthorId ";

        private static List<string> Split(string s)
        {
            List<string> l = new List<string>();
            if (!string.IsNullOrEmpty(s)) l.AddRange(s.Split('|'));
            return l;
        }

        private static ArticleDTO Map(DataRow r)
        {
            return new ArticleDTO
            {
                ArticleId = I(r, "ArticleId"), Title = S(r, "Title"), Slug = S(r, "Slug"), Summary = S(r, "Summary"),
                Content = S(r, "Content"), ThumbnailUrl = S(r, "ThumbnailUrl"), CategoryId = I(r, "CategoryId"),
                CategoryName = S(r, "CategoryName"), CategorySlug = S(r, "CategorySlug"), AuthorId = I(r, "AuthorId"),
                AuthorName = S(r, "AuthorName"), Status = I(r, "Status"), IsFeatured = B(r, "IsFeatured"),
                ViewCount = I(r, "ViewCount"), ContentLength = I(r, "ContentLength"), CreatedAt = D(r, "CreatedAt"),
                UpdatedAt = DN(r, "UpdatedAt"), TagNames = Split(S(r, "TagNames")), TagSlugs = Split(S(r, "TagSlugs"))
            };
        }

        private static List<ArticleDTO> MapAll(DataTable dt)
        {
            List<ArticleDTO> list = new List<ArticleDTO>();
            foreach (DataRow r in dt.Rows) list.Add(Map(r));
            return list;
        }

        // ---------- Trang người dùng ----------
        private static void BuildPublicFilter(int? categoryId, int? tagId, string keyword, out string where, out List<SqlParameter> ps)
        {
            where = "WHERE a.Status = 1 ";
            ps = new List<SqlParameter>();
            if (categoryId.HasValue) { where += "AND a.CategoryId = @cat "; ps.Add(P("@cat", categoryId.Value)); }
            if (tagId.HasValue)
            {
                where += "AND EXISTS (SELECT 1 FROM ArticleTags xt WHERE xt.ArticleId = a.ArticleId AND xt.TagId = @tag) ";
                ps.Add(P("@tag", tagId.Value));
            }
            if (!string.IsNullOrWhiteSpace(keyword))
            {
                where += "AND (a.Title LIKE @kw OR a.Summary LIKE @kw) ";
                ps.Add(P("@kw", "%" + keyword.Trim() + "%"));
            }
        }

        public static List<ArticleDTO> GetPublished(int page, int pageSize, int? categoryId, int? tagId, string keyword, out int total)
        {
            string where; List<SqlParameter> ps;
            BuildPublicFilter(categoryId, tagId, keyword, out where, out ps);
            total = (int)Scalar("SELECT COUNT(*) FROM Articles a " + where, ps.ToArray());

            string where2; List<SqlParameter> ps2;
            BuildPublicFilter(categoryId, tagId, keyword, out where2, out ps2);
            ps2.Add(P("@off", (page - 1) * pageSize));
            ps2.Add(P("@size", pageSize));
            string sql = "SELECT " + Cols + From + where2 + "ORDER BY a.CreatedAt DESC, a.ArticleId DESC OFFSET @off ROWS FETCH NEXT @size ROWS ONLY";
            return MapAll(GetTable(sql, ps2.ToArray()));
        }

        public static List<ArticleDTO> GetTop(int top)
        {
            return MapAll(GetTable("SELECT TOP (@n) " + Cols + From + "WHERE a.Status = 1 ORDER BY a.ViewCount DESC, a.CreatedAt DESC", P("@n", top)));
        }

        public static ArticleDTO GetPublishedBySlug(string slug)
        {
            DataTable dt = GetTable("SELECT " + Cols + ", a.Content " + From + "WHERE a.Slug = @s AND a.Status = 1", P("@s", slug));
            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        // ---------- Trang quản trị ----------
        public static ArticleDTO GetById(int id)
        {
            DataTable dt = GetTable("SELECT " + Cols + ", a.Content " + From + "WHERE a.ArticleId = @id", P("@id", id));
            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        public static List<ArticleDTO> GetForAdmin(string keyword, int? status)
        {
            string where = "WHERE 1 = 1 ";
            List<SqlParameter> ps = new List<SqlParameter>();
            if (!string.IsNullOrWhiteSpace(keyword)) { where += "AND a.Title LIKE @kw "; ps.Add(P("@kw", "%" + keyword.Trim() + "%")); }
            if (status.HasValue) { where += "AND a.Status = @st "; ps.Add(P("@st", status.Value)); }
            return MapAll(GetTable("SELECT " + Cols + From + where + "ORDER BY a.CreatedAt DESC, a.ArticleId DESC", ps.ToArray()));
        }

        public static bool SlugExists(string slug, int excludeId)
        {
            return (int)Scalar("SELECT COUNT(*) FROM Articles WHERE Slug = @s AND ArticleId <> @id", P("@s", slug), P("@id", excludeId)) > 0;
        }

        /// <summary>Thêm bài viết + các tag trong MỘT Transaction (lỗi ở bất kỳ bước nào sẽ Rollback).</summary>
        public static int Insert(ArticleDTO a, List<KeyValuePair<string, string>> tags)
        {
            using (SqlConnection conn = CreateConnection())
            {
                conn.Open();
                using (SqlTransaction tx = conn.BeginTransaction())
                {
                    try
                    {
                        int id = (int)Scalar(conn, tx,
                            "INSERT INTO Articles (Title, Slug, Summary, Content, ThumbnailUrl, CategoryId, AuthorId, Status, IsFeatured) " +
                            "VALUES (@t, @s, @sum, @c, @th, @cat, @au, @st, @f); SELECT CAST(SCOPE_IDENTITY() AS INT);",
                            P("@t", a.Title), P("@s", a.Slug), P("@sum", a.Summary), P("@c", a.Content), P("@th", a.ThumbnailUrl),
                            P("@cat", a.CategoryId), P("@au", a.AuthorId), P("@st", a.Status), P("@f", a.IsFeatured));
                        SaveTags(conn, tx, id, tags);
                        tx.Commit();
                        return id;
                    }
                    catch
                    {
                        tx.Rollback();
                        throw;
                    }
                }
            }
        }

        public static void Update(ArticleDTO a, List<KeyValuePair<string, string>> tags)
        {
            using (SqlConnection conn = CreateConnection())
            {
                conn.Open();
                using (SqlTransaction tx = conn.BeginTransaction())
                {
                    try
                    {
                        Execute(conn, tx,
                            "UPDATE Articles SET Title=@t, Summary=@sum, Content=@c, ThumbnailUrl=@th, CategoryId=@cat, Status=@st, IsFeatured=@f, UpdatedAt=GETDATE() WHERE ArticleId=@id",
                            P("@t", a.Title), P("@sum", a.Summary), P("@c", a.Content), P("@th", a.ThumbnailUrl),
                            P("@cat", a.CategoryId), P("@st", a.Status), P("@f", a.IsFeatured), P("@id", a.ArticleId));
                        Execute(conn, tx, "DELETE FROM ArticleTags WHERE ArticleId = @id", P("@id", a.ArticleId));
                        SaveTags(conn, tx, a.ArticleId, tags);
                        tx.Commit();
                    }
                    catch
                    {
                        tx.Rollback();
                        throw;
                    }
                }
            }
        }

        /// <summary>Tag chưa có thì tạo mới, rồi gắn vào bài viết. tags: (tên, slug).</summary>
        private static void SaveTags(SqlConnection conn, SqlTransaction tx, int articleId, List<KeyValuePair<string, string>> tags)
        {
            if (tags == null) return;
            foreach (KeyValuePair<string, string> t in tags)
            {
                object tid = Scalar(conn, tx, "SELECT TagId FROM Tags WHERE Slug = @s", P("@s", t.Value));
                int tagId;
                if (tid == null)
                    tagId = (int)Scalar(conn, tx, "INSERT INTO Tags (TagName, Slug) VALUES (@n, @s); SELECT CAST(SCOPE_IDENTITY() AS INT);",
                        P("@n", t.Key), P("@s", t.Value));
                else
                    tagId = Convert.ToInt32(tid);

                Execute(conn, tx,
                    "IF NOT EXISTS (SELECT 1 FROM ArticleTags WHERE ArticleId = @a AND TagId = @t) INSERT INTO ArticleTags (ArticleId, TagId) VALUES (@a, @t)",
                    P("@a", articleId), P("@t", tagId));
            }
        }

        public static void Delete(int id)
        {
            // Comments, ArticleTags, ArticleViewDaily, Bookmarks có ON DELETE CASCADE
            Execute("DELETE FROM Articles WHERE ArticleId = @id", P("@id", id));
        }

        /// <summary>Tăng lượt xem tổng + lượt xem theo ngày trong một Transaction.</summary>
        public static void IncreaseView(int articleId)
        {
            using (SqlConnection conn = CreateConnection())
            {
                conn.Open();
                using (SqlTransaction tx = conn.BeginTransaction())
                {
                    try
                    {
                        Execute(conn, tx, "UPDATE Articles SET ViewCount = ViewCount + 1 WHERE ArticleId = @id", P("@id", articleId));
                        int n = Execute(conn, tx,
                            "UPDATE ArticleViewDaily SET ViewCount = ViewCount + 1 WHERE ArticleId = @id AND ViewDate = CONVERT(date, GETDATE()) AND IsDemo = 0",
                            P("@id", articleId));
                        if (n == 0)
                            Execute(conn, tx,
                                "INSERT INTO ArticleViewDaily (ArticleId, ViewDate, ViewCount, IsDemo) VALUES (@id, CONVERT(date, GETDATE()), 1, 0)",
                                P("@id", articleId));
                        tx.Commit();
                    }
                    catch
                    {
                        tx.Rollback();
                        throw;
                    }
                }
            }
        }

        // ---------- Bookmarks ----------
        public static bool IsBookmarked(int userId, int articleId)
        {
            return (int)Scalar("SELECT COUNT(*) FROM Bookmarks WHERE UserId = @u AND ArticleId = @a", P("@u", userId), P("@a", articleId)) > 0;
        }

        public static void AddBookmark(int userId, int articleId)
        {
            Execute("IF NOT EXISTS (SELECT 1 FROM Bookmarks WHERE UserId = @u AND ArticleId = @a) INSERT INTO Bookmarks (UserId, ArticleId) VALUES (@u, @a)",
                P("@u", userId), P("@a", articleId));
        }

        public static void RemoveBookmark(int userId, int articleId)
        {
            Execute("DELETE FROM Bookmarks WHERE UserId = @u AND ArticleId = @a", P("@u", userId), P("@a", articleId));
        }

        public static List<ArticleDTO> GetBookmarked(int userId)
        {
            return MapAll(GetTable("SELECT " + Cols + From +
                "JOIN Bookmarks b ON b.ArticleId = a.ArticleId WHERE b.UserId = @u AND a.Status = 1 ORDER BY b.SavedAt DESC", P("@u", userId)));
        }
    }
}

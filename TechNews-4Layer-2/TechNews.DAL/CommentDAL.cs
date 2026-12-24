using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using TechNews.DTO;
using static TechNews.DAL.DBHelper;

namespace TechNews.DAL
{
    public static class CommentDAL
    {
        private const string Select =
            "SELECT m.CommentId, m.ArticleId, a.Title AS ArticleTitle, a.Slug AS ArticleSlug, m.UserId, u.FullName AS UserName, u.AvatarUrl, " +
            "m.Content, m.IsHidden, m.CreatedAt FROM Comments m JOIN Articles a ON a.ArticleId = m.ArticleId JOIN Users u ON u.UserId = m.UserId ";

        private static List<CommentDTO> MapAll(DataTable dt)
        {
            List<CommentDTO> list = new List<CommentDTO>();
            foreach (DataRow r in dt.Rows)
                list.Add(new CommentDTO
                {
                    CommentId = I(r, "CommentId"), ArticleId = I(r, "ArticleId"), ArticleTitle = S(r, "ArticleTitle"),
                    ArticleSlug = S(r, "ArticleSlug"), UserId = I(r, "UserId"), UserName = S(r, "UserName"),
                    AvatarUrl = S(r, "AvatarUrl"), Content = S(r, "Content"), IsHidden = B(r, "IsHidden"), CreatedAt = D(r, "CreatedAt")
                });
            return list;
        }

        public static List<CommentDTO> GetVisibleByArticle(int articleId)
        {
            return MapAll(GetTable(Select + "WHERE m.ArticleId = @a AND m.IsHidden = 0 ORDER BY m.CreatedAt DESC", P("@a", articleId)));
        }

        /// <summary>hidden: null = tất cả, true = đang ẩn, false = đang hiện.</summary>
        public static List<CommentDTO> GetForAdmin(bool? hidden, string keyword)
        {
            string where = "WHERE 1 = 1 ";
            List<SqlParameter> ps = new List<SqlParameter>();
            if (hidden.HasValue) { where += "AND m.IsHidden = @h "; ps.Add(P("@h", hidden.Value)); }
            if (!string.IsNullOrWhiteSpace(keyword)) { where += "AND (m.Content LIKE @k OR a.Title LIKE @k OR u.FullName LIKE @k) "; ps.Add(P("@k", "%" + keyword.Trim() + "%")); }
            return MapAll(GetTable(Select + where + "ORDER BY m.CreatedAt DESC", ps.ToArray()));
        }

        public static List<CommentDTO> GetLatest(int top)
        {
            return MapAll(GetTable(Select.Replace("SELECT ", "SELECT TOP (@n) ") + "ORDER BY m.CreatedAt DESC", P("@n", top)));
        }

        public static int Insert(int articleId, int userId, string content)
        {
            return (int)Scalar("INSERT INTO Comments (ArticleId, UserId, Content) VALUES (@a, @u, @c); SELECT CAST(SCOPE_IDENTITY() AS INT);",
                P("@a", articleId), P("@u", userId), P("@c", content));
        }

        public static void SetHidden(int commentId, bool hidden)
        {
            Execute("UPDATE Comments SET IsHidden = @h WHERE CommentId = @id", P("@h", hidden), P("@id", commentId));
        }

        public static void Delete(int commentId)
        {
            Execute("DELETE FROM Comments WHERE CommentId = @id", P("@id", commentId));
        }
    }
}

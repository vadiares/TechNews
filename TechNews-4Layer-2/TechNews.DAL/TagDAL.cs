using System.Collections.Generic;
using System.Data;
using TechNews.DTO;
using static TechNews.DAL.DBHelper;

namespace TechNews.DAL
{
    public static class TagDAL
    {
        private const string Select =
            "SELECT t.TagId, t.TagName, t.Slug, " +
            "(SELECT COUNT(*) FROM ArticleTags x WHERE x.TagId = t.TagId) AS ArticleCount FROM Tags t ";

        private static TagDTO Map(DataRow r)
        {
            return new TagDTO { TagId = I(r, "TagId"), TagName = S(r, "TagName"), Slug = S(r, "Slug"), ArticleCount = I(r, "ArticleCount") };
        }

        public static List<TagDTO> GetAll()
        {
            List<TagDTO> list = new List<TagDTO>();
            foreach (DataRow r in GetTable(Select + "ORDER BY t.TagName").Rows) list.Add(Map(r));
            return list;
        }

        /// <summary>Tag đang có bài viết đã đăng, nhiều bài nhất trước.</summary>
        public static List<TagDTO> GetPopular(int top)
        {
            string sql =
                "SELECT TOP (@n) t.TagId, t.TagName, t.Slug, COUNT(a.ArticleId) AS ArticleCount " +
                "FROM Tags t JOIN ArticleTags x ON x.TagId = t.TagId JOIN Articles a ON a.ArticleId = x.ArticleId AND a.Status = 1 " +
                "GROUP BY t.TagId, t.TagName, t.Slug ORDER BY COUNT(a.ArticleId) DESC, t.TagName";
            List<TagDTO> list = new List<TagDTO>();
            foreach (DataRow r in GetTable(sql, P("@n", top)).Rows) list.Add(Map(r));
            return list;
        }

        public static TagDTO GetById(int id)
        {
            DataTable dt = GetTable(Select + "WHERE t.TagId = @id", P("@id", id));
            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        public static TagDTO GetBySlug(string slug)
        {
            DataTable dt = GetTable(Select + "WHERE t.Slug = @s", P("@s", slug));
            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        public static bool SlugExists(string slug, int excludeId)
        {
            return (int)Scalar("SELECT COUNT(*) FROM Tags WHERE Slug = @s AND TagId <> @id", P("@s", slug), P("@id", excludeId)) > 0;
        }

        public static int Insert(TagDTO t)
        {
            return (int)Scalar("INSERT INTO Tags (TagName, Slug) VALUES (@n, @s); SELECT CAST(SCOPE_IDENTITY() AS INT);",
                P("@n", t.TagName), P("@s", t.Slug));
        }

        public static void Update(TagDTO t)
        {
            Execute("UPDATE Tags SET TagName=@n, Slug=@s WHERE TagId=@id", P("@n", t.TagName), P("@s", t.Slug), P("@id", t.TagId));
        }

        public static void Delete(int id)
        {
            Execute("DELETE FROM Tags WHERE TagId = @id", P("@id", id));   // ArticleTags xóa theo (ON DELETE CASCADE)
        }
    }
}

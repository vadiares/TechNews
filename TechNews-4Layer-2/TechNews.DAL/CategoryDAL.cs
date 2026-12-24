using System.Collections.Generic;
using System.Data;
using TechNews.DTO;
using static TechNews.DAL.DBHelper;

namespace TechNews.DAL
{
    public static class CategoryDAL
    {
        private const string Select =
            "SELECT c.CategoryId, c.CategoryName, c.Slug, c.Description, c.SortOrder, c.IsActive, " +
            "(SELECT COUNT(*) FROM Articles a WHERE a.CategoryId = c.CategoryId) AS ArticleCount FROM Categories c ";

        private static CategoryDTO Map(DataRow r)
        {
            return new CategoryDTO
            {
                CategoryId = I(r, "CategoryId"), CategoryName = S(r, "CategoryName"), Slug = S(r, "Slug"),
                Description = S(r, "Description"), SortOrder = I(r, "SortOrder"), IsActive = B(r, "IsActive"),
                ArticleCount = I(r, "ArticleCount")
            };
        }

        public static List<CategoryDTO> GetAll(bool activeOnly)
        {
            string sql = Select + (activeOnly ? "WHERE c.IsActive = 1 " : "") + "ORDER BY c.SortOrder, c.CategoryName";
            List<CategoryDTO> list = new List<CategoryDTO>();
            foreach (DataRow r in GetTable(sql).Rows) list.Add(Map(r));
            return list;
        }

        public static CategoryDTO GetById(int id)
        {
            DataTable dt = GetTable(Select + "WHERE c.CategoryId = @id", P("@id", id));
            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        public static CategoryDTO GetBySlug(string slug)
        {
            DataTable dt = GetTable(Select + "WHERE c.Slug = @s", P("@s", slug));
            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        public static bool SlugExists(string slug, int excludeId)
        {
            return (int)Scalar("SELECT COUNT(*) FROM Categories WHERE Slug = @s AND CategoryId <> @id", P("@s", slug), P("@id", excludeId)) > 0;
        }

        public static int Insert(CategoryDTO c)
        {
            return (int)Scalar(
                "INSERT INTO Categories (CategoryName, Slug, Description, SortOrder, IsActive) VALUES (@n, @s, @d, @o, @a); SELECT CAST(SCOPE_IDENTITY() AS INT);",
                P("@n", c.CategoryName), P("@s", c.Slug), P("@d", c.Description), P("@o", c.SortOrder), P("@a", c.IsActive));
        }

        public static void Update(CategoryDTO c)
        {
            Execute("UPDATE Categories SET CategoryName=@n, Slug=@s, Description=@d, SortOrder=@o, IsActive=@a WHERE CategoryId=@id",
                P("@n", c.CategoryName), P("@s", c.Slug), P("@d", c.Description), P("@o", c.SortOrder), P("@a", c.IsActive), P("@id", c.CategoryId));
        }

        public static void Delete(int id)
        {
            Execute("DELETE FROM Categories WHERE CategoryId = @id", P("@id", id));
        }
    }
}

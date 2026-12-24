using System.Collections.Generic;
using System.Data;
using TechNews.DTO;
using static TechNews.DAL.DBHelper;

namespace TechNews.DAL
{
    public static class BannerDAL
    {
        private static BannerDTO Map(DataRow r)
        {
            return new BannerDTO
            {
                BannerId = I(r, "BannerId"), Title = S(r, "Title"), ImageUrl = S(r, "ImageUrl"),
                LinkUrl = S(r, "LinkUrl"), SortOrder = I(r, "SortOrder"), IsActive = B(r, "IsActive")
            };
        }

        public static List<BannerDTO> GetAll(bool activeOnly)
        {
            string sql = "SELECT BannerId, Title, ImageUrl, LinkUrl, SortOrder, IsActive FROM Banners " +
                         (activeOnly ? "WHERE IsActive = 1 " : "") + "ORDER BY SortOrder, BannerId";
            List<BannerDTO> list = new List<BannerDTO>();
            foreach (DataRow r in GetTable(sql).Rows) list.Add(Map(r));
            return list;
        }

        public static BannerDTO GetById(int id)
        {
            DataTable dt = GetTable("SELECT BannerId, Title, ImageUrl, LinkUrl, SortOrder, IsActive FROM Banners WHERE BannerId = @id", P("@id", id));
            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        public static int Insert(BannerDTO b)
        {
            return (int)Scalar("INSERT INTO Banners (Title, ImageUrl, LinkUrl, SortOrder, IsActive) VALUES (@t, @i, @l, @o, @a); SELECT CAST(SCOPE_IDENTITY() AS INT);",
                P("@t", b.Title), P("@i", b.ImageUrl), P("@l", b.LinkUrl), P("@o", b.SortOrder), P("@a", b.IsActive));
        }

        public static void Update(BannerDTO b)
        {
            Execute("UPDATE Banners SET Title=@t, ImageUrl=@i, LinkUrl=@l, SortOrder=@o, IsActive=@a WHERE BannerId=@id",
                P("@t", b.Title), P("@i", b.ImageUrl), P("@l", b.LinkUrl), P("@o", b.SortOrder), P("@a", b.IsActive), P("@id", b.BannerId));
        }

        public static void Delete(int id)
        {
            Execute("DELETE FROM Banners WHERE BannerId = @id", P("@id", id));
        }
    }
}

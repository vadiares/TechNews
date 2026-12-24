using System.Collections.Generic;
using System.Data;
using TechNews.DTO;
using static TechNews.DAL.DBHelper;

namespace TechNews.DAL
{
    public static class UserDAL
    {
        private const string Select =
            "SELECT u.UserId, u.Username, u.Email, u.FullName, u.PasswordHash, u.Salt, u.AvatarUrl, u.RoleId, r.RoleName, u.IsActive, u.CreatedAt " +
            "FROM Users u JOIN Roles r ON r.RoleId = u.RoleId ";

        private static UserDTO Map(DataRow r)
        {
            return new UserDTO
            {
                UserId = I(r, "UserId"), Username = S(r, "Username"), Email = S(r, "Email"), FullName = S(r, "FullName"),
                PasswordHash = S(r, "PasswordHash"), Salt = S(r, "Salt"), AvatarUrl = S(r, "AvatarUrl"),
                RoleId = I(r, "RoleId"), RoleName = S(r, "RoleName"), IsActive = B(r, "IsActive"), CreatedAt = D(r, "CreatedAt")
            };
        }

        public static UserDTO GetByUsername(string username)
        {
            DataTable dt = GetTable(Select + "WHERE u.Username = @u", P("@u", username));
            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        public static UserDTO GetById(int id)
        {
            DataTable dt = GetTable(Select + "WHERE u.UserId = @id", P("@id", id));
            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        public static List<UserDTO> GetAll(string keyword)
        {
            string sql = Select;
            List<System.Data.SqlClient.SqlParameter> ps = new List<System.Data.SqlClient.SqlParameter>();
            if (!string.IsNullOrWhiteSpace(keyword))
            {
                sql += "WHERE u.Username LIKE @k OR u.FullName LIKE @k OR u.Email LIKE @k ";
                ps.Add(P("@k", "%" + keyword.Trim() + "%"));
            }
            sql += "ORDER BY u.RoleId, u.UserId";
            List<UserDTO> list = new List<UserDTO>();
            foreach (DataRow r in GetTable(sql, ps.ToArray()).Rows) list.Add(Map(r));
            return list;
        }

        public static bool UsernameExists(string username, int excludeId)
        {
            return (int)Scalar("SELECT COUNT(*) FROM Users WHERE Username = @u AND UserId <> @id", P("@u", username), P("@id", excludeId)) > 0;
        }

        public static bool EmailExists(string email, int excludeId)
        {
            return (int)Scalar("SELECT COUNT(*) FROM Users WHERE Email = @e AND UserId <> @id", P("@e", email), P("@id", excludeId)) > 0;
        }

        public static int Insert(UserDTO u)
        {
            return (int)Scalar(
                "INSERT INTO Users (Username, Email, FullName, PasswordHash, Salt, AvatarUrl, RoleId, IsActive) " +
                "VALUES (@un, @em, @fn, @ph, @sa, @av, @ro, @ac); SELECT CAST(SCOPE_IDENTITY() AS INT);",
                P("@un", u.Username), P("@em", u.Email), P("@fn", u.FullName), P("@ph", u.PasswordHash),
                P("@sa", u.Salt), P("@av", u.AvatarUrl), P("@ro", u.RoleId), P("@ac", u.IsActive));
        }

        public static void Update(UserDTO u)
        {
            Execute("UPDATE Users SET Email=@em, FullName=@fn, AvatarUrl=@av, RoleId=@ro, IsActive=@ac WHERE UserId=@id",
                P("@em", u.Email), P("@fn", u.FullName), P("@av", u.AvatarUrl), P("@ro", u.RoleId), P("@ac", u.IsActive), P("@id", u.UserId));
        }

        public static void UpdatePassword(int userId, string hash, string salt)
        {
            Execute("UPDATE Users SET PasswordHash=@ph, Salt=@sa WHERE UserId=@id", P("@ph", hash), P("@sa", salt), P("@id", userId));
        }

        public static void Delete(int id)
        {
            Execute("DELETE FROM Users WHERE UserId = @id", P("@id", id));
        }
    }
}

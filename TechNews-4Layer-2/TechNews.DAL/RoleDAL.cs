using System.Collections.Generic;
using System.Data;
using TechNews.DTO;

namespace TechNews.DAL
{
    public static class RoleDAL
    {
        public static List<RoleDTO> GetAll()
        {
            List<RoleDTO> list = new List<RoleDTO>();
            foreach (DataRow r in DBHelper.GetTable("SELECT RoleId, RoleName, Description FROM Roles ORDER BY RoleId").Rows)
                list.Add(new RoleDTO { RoleId = DBHelper.I(r, "RoleId"), RoleName = DBHelper.S(r, "RoleName"), Description = DBHelper.S(r, "Description") });
            return list;
        }
    }
}

using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using TechNews.DTO;
using static TechNews.DAL.DBHelper;

namespace TechNews.DAL
{
    public static class SettingDAL
    {
        public static List<SettingDTO> GetAll()
        {
            List<SettingDTO> list = new List<SettingDTO>();
            foreach (DataRow r in GetTable("SELECT SettingKey, SettingValue, Description FROM Settings ORDER BY SettingKey").Rows)
                list.Add(new SettingDTO { SettingKey = S(r, "SettingKey"), SettingValue = S(r, "SettingValue"), Description = S(r, "Description") });
            return list;
        }

        public static string Get(string key)
        {
            object o = Scalar("SELECT SettingValue FROM Settings WHERE SettingKey = @k", P("@k", key));
            return o == null || o == System.DBNull.Value ? null : (string)o;
        }

        /// <summary>Cập nhật nhiều cấu hình trong một Transaction.</summary>
        public static void UpdateMany(Dictionary<string, string> values)
        {
            using (SqlConnection conn = CreateConnection())
            {
                conn.Open();
                using (SqlTransaction tx = conn.BeginTransaction())
                {
                    try
                    {
                        foreach (KeyValuePair<string, string> kv in values)
                            Execute(conn, tx, "UPDATE Settings SET SettingValue = @v WHERE SettingKey = @k", P("@v", kv.Value), P("@k", kv.Key));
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
    }
}

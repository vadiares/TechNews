using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace TechNews.DAL
{
    /// <summary>
    /// Gom toàn bộ phần kết nối SQL Server. Chuỗi kết nối lấy từ Web.config, luôn dùng using để đóng kết nối,
    /// mọi truy vấn đều truyền tham số bằng SqlParameter (không nối chuỗi giá trị vào câu lệnh SQL).
    /// </summary>
    public static class DBHelper
    {
        public static string ConnectionString
        {
            get { return ConfigurationManager.ConnectionStrings["TechNewsDb"].ConnectionString; }
        }

        public static SqlConnection CreateConnection()
        {
            return new SqlConnection(ConnectionString);
        }

        public static SqlParameter P(string name, object value)
        {
            return new SqlParameter(name, value ?? DBNull.Value);
        }

        // ---------- Truy vấn đơn lẻ ----------
        public static DataTable GetTable(string sql, params SqlParameter[] ps)
        {
            using (SqlConnection conn = CreateConnection())
            using (SqlCommand cmd = new SqlCommand(sql, conn))
            using (SqlDataAdapter da = new SqlDataAdapter(cmd))
            {
                if (ps != null) cmd.Parameters.AddRange(ps);
                DataTable dt = new DataTable();
                da.Fill(dt);
                return dt;
            }
        }

        public static int Execute(string sql, params SqlParameter[] ps)
        {
            using (SqlConnection conn = CreateConnection())
            using (SqlCommand cmd = new SqlCommand(sql, conn))
            {
                if (ps != null) cmd.Parameters.AddRange(ps);
                conn.Open();
                return cmd.ExecuteNonQuery();
            }
        }

        public static object Scalar(string sql, params SqlParameter[] ps)
        {
            using (SqlConnection conn = CreateConnection())
            using (SqlCommand cmd = new SqlCommand(sql, conn))
            {
                if (ps != null) cmd.Parameters.AddRange(ps);
                conn.Open();
                return cmd.ExecuteScalar();
            }
        }

        // ---------- Dùng trong Transaction ----------
        public static int Execute(SqlConnection conn, SqlTransaction tx, string sql, params SqlParameter[] ps)
        {
            using (SqlCommand cmd = new SqlCommand(sql, conn, tx))
            {
                if (ps != null) cmd.Parameters.AddRange(ps);
                return cmd.ExecuteNonQuery();
            }
        }

        public static object Scalar(SqlConnection conn, SqlTransaction tx, string sql, params SqlParameter[] ps)
        {
            using (SqlCommand cmd = new SqlCommand(sql, conn, tx))
            {
                if (ps != null) cmd.Parameters.AddRange(ps);
                return cmd.ExecuteScalar();
            }
        }

        // ---------- Đọc giá trị từ DataRow (chịu được cột vắng mặt / NULL) ----------
        private static bool Has(DataRow r, string c)
        {
            return r.Table.Columns.Contains(c) && r[c] != DBNull.Value;
        }

        public static string S(DataRow r, string c) { return Has(r, c) ? Convert.ToString(r[c]) : null; }
        public static int I(DataRow r, string c) { return Has(r, c) ? Convert.ToInt32(r[c]) : 0; }
        public static bool B(DataRow r, string c) { return Has(r, c) && Convert.ToBoolean(r[c]); }
        public static DateTime D(DataRow r, string c) { return Has(r, c) ? Convert.ToDateTime(r[c]) : DateTime.MinValue; }
        public static DateTime? DN(DataRow r, string c) { return Has(r, c) ? (DateTime?)Convert.ToDateTime(r[c]) : null; }
    }
}

using System;
using System.Security.Cryptography;
using System.Text;

namespace TechNews.Helpers
{
    /// <summary>
    /// Băm mật khẩu SHA-256 kèm salt: PasswordHash = HEX(SHA256(Salt + Password)).
    /// Khớp với cách tạo dữ liệu mẫu trong TechNews.sql: HASHBYTES('SHA2_256', Salt + Password).
    /// </summary>
    public static class PasswordHelper
    {
        public static string NewSalt()
        {
            byte[] b = new byte[8];
            using (RandomNumberGenerator rng = RandomNumberGenerator.Create())
            {
                rng.GetBytes(b);
            }
            return BitConverter.ToString(b).Replace("-", "");   // 16 ký tự hex (cột Salt dài 32)
        }

        public static string Hash(string password, string salt)
        {
            using (SHA256 sha = SHA256.Create())
            {
                byte[] h = sha.ComputeHash(Encoding.UTF8.GetBytes((salt ?? "") + (password ?? "")));
                StringBuilder sb = new StringBuilder(64);
                foreach (byte x in h) sb.Append(x.ToString("X2"));
                return sb.ToString();
            }
        }

        public static bool Verify(string password, string salt, string expectedHash)
        {
            string actual = Hash(password, salt);
            string expected = (expectedHash ?? "").ToUpperInvariant();
            if (actual.Length != expected.Length) return false;
            int diff = 0;                                        // so sánh thời gian không đổi
            for (int i = 0; i < actual.Length; i++) diff |= actual[i] ^ expected[i];
            return diff == 0;
        }
    }
}

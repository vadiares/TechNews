using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Text.RegularExpressions;
using TechNews.DAL;
using TechNews.DTO;
using TechNews.Helpers;

namespace TechNews.BUS
{
    public static class UserBUS
    {
        public const int RoleAdmin = 1, RoleEditor = 2, RoleUser = 3;

        public static List<UserDTO> GetAll(string keyword) { return UserDAL.GetAll(keyword); }
        public static UserDTO GetById(int id) { return UserDAL.GetById(id); }
        public static List<RoleDTO> GetRoles() { return RoleDAL.GetAll(); }

        /// <summary>Đăng nhập: so khớp SHA-256(Salt + mật khẩu). Thông báo lỗi chung để không lộ tài khoản có tồn tại hay không.</summary>
        public static UserDTO Login(string username, string password, out string error)
        {
            error = null;
            if (string.IsNullOrWhiteSpace(username) || string.IsNullOrEmpty(password))
            {
                error = "Vui lòng nhập tên đăng nhập và mật khẩu.";
                return null;
            }
            try
            {
                UserDTO u = UserDAL.GetByUsername(username.Trim());
                if (u == null || !PasswordHelper.Verify(password, u.Salt, u.PasswordHash))
                {
                    error = "Sai tên đăng nhập hoặc mật khẩu.";
                    return null;
                }
                if (!u.IsActive)
                {
                    error = "Tài khoản đã bị khóa, vui lòng liên hệ quản trị viên.";
                    return null;
                }
                return u;
            }
            catch (Exception ex)
            {
                Trace.TraceError(ex.ToString());
                error = "Không kết nối được cơ sở dữ liệu, vui lòng thử lại sau.";
                return null;
            }
        }

        private static string ValidateProfile(UserDTO u, bool isNew)
        {
            if (isNew)
            {
                if (string.IsNullOrWhiteSpace(u.Username) || !Regex.IsMatch(u.Username.Trim(), @"^[A-Za-z0-9_.]{3,50}$"))
                    return "Tên đăng nhập gồm 3-50 ký tự chữ, số, dấu chấm hoặc gạch dưới.";
            }
            if (string.IsNullOrWhiteSpace(u.Email) || u.Email.Trim().Length > 100 || !Regex.IsMatch(u.Email.Trim(), @"^[^@\s]+@[^@\s]+\.[^@\s]+$"))
                return "Email không hợp lệ.";
            if (string.IsNullOrWhiteSpace(u.FullName) || u.FullName.Trim().Length > 100)
                return "Họ tên không được để trống và tối đa 100 ký tự.";
            if (!string.IsNullOrWhiteSpace(u.AvatarUrl) && u.AvatarUrl.Trim().Length > 500)
                return "Đường dẫn ảnh đại diện quá dài.";
            return null;
        }

        private static string ValidatePassword(string password)
        {
            if (string.IsNullOrEmpty(password) || password.Length < 6) return "Mật khẩu tối thiểu 6 ký tự.";
            if (password.Length > 100) return "Mật khẩu tối đa 100 ký tự.";
            return null;
        }

        /// <summary>Người dùng tự đăng ký: luôn là vai trò User.</summary>
        public static OperationResult Register(string username, string email, string fullName, string password)
        {
            UserDTO u = new UserDTO { Username = username, Email = email, FullName = fullName, RoleId = RoleUser, IsActive = true };
            return Create(u, password);
        }

        private static OperationResult Create(UserDTO u, string password)
        {
            string err = ValidateProfile(u, true) ?? ValidatePassword(password);
            if (err != null) return OperationResult.Fail(err);

            u.Username = u.Username.Trim();
            u.Email = u.Email.Trim();
            u.FullName = u.FullName.Trim();
            u.AvatarUrl = string.IsNullOrWhiteSpace(u.AvatarUrl) ? null : u.AvatarUrl.Trim();

            try
            {
                if (UserDAL.UsernameExists(u.Username, 0)) return OperationResult.Fail("Tên đăng nhập đã được sử dụng.");
                if (UserDAL.EmailExists(u.Email, 0)) return OperationResult.Fail("Email đã được sử dụng.");
                u.Salt = PasswordHelper.NewSalt();
                u.PasswordHash = PasswordHelper.Hash(password, u.Salt);
                int id = UserDAL.Insert(u);
                return OperationResult.Success("Đã tạo tài khoản.", id);
            }
            catch (SqlException ex)
            {
                if (ex.Number == 2627 || ex.Number == 2601) return OperationResult.Fail("Tên đăng nhập hoặc email đã tồn tại.");
                Trace.TraceError(ex.ToString());
                return OperationResult.Fail("Lỗi cơ sở dữ liệu, vui lòng thử lại.");
            }
        }

        /// <summary>Admin thêm/sửa người dùng. newPassword để trống khi sửa = giữ mật khẩu cũ.</summary>
        public static OperationResult Save(UserDTO u, string newPassword, int currentUserId)
        {
            if (u.UserId == 0) return Create(u, newPassword);

            string err = ValidateProfile(u, false);
            if (err != null) return OperationResult.Fail(err);
            if (u.RoleId < RoleAdmin || u.RoleId > RoleUser) return OperationResult.Fail("Vai trò không hợp lệ.");
            if (u.UserId == currentUserId && (u.RoleId != RoleAdmin || !u.IsActive))
                return OperationResult.Fail("Bạn không thể tự hạ quyền hoặc tự khóa tài khoản của mình.");
            if (!string.IsNullOrEmpty(newPassword))
            {
                string pe = ValidatePassword(newPassword);
                if (pe != null) return OperationResult.Fail(pe);
            }

            u.Email = u.Email.Trim();
            u.FullName = u.FullName.Trim();
            u.AvatarUrl = string.IsNullOrWhiteSpace(u.AvatarUrl) ? null : u.AvatarUrl.Trim();

            try
            {
                if (UserDAL.EmailExists(u.Email, u.UserId)) return OperationResult.Fail("Email đã được sử dụng.");
                UserDAL.Update(u);
                if (!string.IsNullOrEmpty(newPassword))
                {
                    string salt = PasswordHelper.NewSalt();
                    UserDAL.UpdatePassword(u.UserId, PasswordHelper.Hash(newPassword, salt), salt);
                }
                return OperationResult.Success("Đã cập nhật người dùng.", u.UserId);
            }
            catch (SqlException ex)
            {
                Trace.TraceError(ex.ToString());
                return OperationResult.Fail("Lỗi cơ sở dữ liệu, vui lòng thử lại.");
            }
        }

        public static OperationResult Delete(int id, int currentUserId)
        {
            if (id == currentUserId) return OperationResult.Fail("Bạn không thể tự xóa tài khoản của mình.");
            try
            {
                UserDAL.Delete(id);
                return OperationResult.Success("Đã xóa người dùng.");
            }
            catch (SqlException ex)
            {
                if (ex.Number == 547)   // vi phạm khóa ngoại: người dùng đã có bài viết / bình luận
                    return OperationResult.Fail("Người dùng này đã có bài viết hoặc bình luận nên không thể xóa. Hãy khóa tài khoản thay vì xóa.");
                Trace.TraceError(ex.ToString());
                return OperationResult.Fail("Không xóa được người dùng.");
            }
        }
    }
}

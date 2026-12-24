using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Diagnostics;
using TechNews.DAL;
using TechNews.DTO;

namespace TechNews.BUS
{
    public static class CommentBUS
    {
        public static List<CommentDTO> GetVisibleByArticle(int articleId) { return CommentDAL.GetVisibleByArticle(articleId); }
        public static List<CommentDTO> GetForAdmin(bool? hidden, string keyword) { return CommentDAL.GetForAdmin(hidden, keyword); }
        public static List<CommentDTO> GetLatest(int top) { return CommentDAL.GetLatest(top); }

        public static OperationResult Add(int articleId, int userId, string content)
        {
            content = (content ?? "").Trim();
            if (content.Length == 0) return OperationResult.Fail("Bình luận không được để trống.");
            if (content.Length > 1000) return OperationResult.Fail("Bình luận tối đa 1000 ký tự.");
            try
            {
                return OperationResult.Success("Đã gửi bình luận.", CommentDAL.Insert(articleId, userId, content));
            }
            catch (SqlException ex)
            {
                Trace.TraceError(ex.ToString());
                return OperationResult.Fail("Không gửi được bình luận, vui lòng thử lại.");
            }
        }

        public static void SetHidden(int commentId, bool hidden) { CommentDAL.SetHidden(commentId, hidden); }
        public static void Delete(int commentId) { CommentDAL.Delete(commentId); }
    }
}

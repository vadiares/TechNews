namespace TechNews.DTO
{
    /// <summary>Kết quả của một nghiệp vụ ở lớp BUS (thành công/thất bại + thông báo cho người dùng).</summary>
    public class OperationResult
    {
        public bool Ok { get; set; }
        public string Message { get; set; }
        public int Id { get; set; }

        public static OperationResult Success(string message, int id = 0)
        {
            return new OperationResult { Ok = true, Message = message, Id = id };
        }

        public static OperationResult Fail(string message)
        {
            return new OperationResult { Ok = false, Message = message };
        }
    }
}

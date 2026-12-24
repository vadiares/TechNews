using System;
using System.Collections.Generic;
using System.Diagnostics;
using TechNews.DAL;
using TechNews.DTO;

namespace TechNews.BUS
{
    public static class SettingBUS
    {
        public static string Get(string key, string defaultValue)
        {
            try
            {
                string v = SettingDAL.Get(key);
                return string.IsNullOrWhiteSpace(v) ? defaultValue : v;
            }
            catch (Exception ex)
            {
                Trace.TraceError(ex.ToString());
                return defaultValue;
            }
        }

        public static int GetInt(string key, int defaultValue)
        {
            int n;
            return int.TryParse(Get(key, null), out n) && n > 0 ? n : defaultValue;
        }

        public static List<SettingDTO> GetAll() { return SettingDAL.GetAll(); }

        public static OperationResult Save(Dictionary<string, string> values)
        {
            if (values.ContainsKey("PageSize"))
            {
                int n;
                if (!int.TryParse(values["PageSize"], out n) || n < 1 || n > 50)
                    return OperationResult.Fail("Số bài mỗi trang phải là số nguyên từ 1 đến 50.");
            }
            try
            {
                SettingDAL.UpdateMany(values);
                return OperationResult.Success("Đã lưu cấu hình.");
            }
            catch (Exception ex)
            {
                Trace.TraceError(ex.ToString());
                return OperationResult.Fail("Không lưu được cấu hình, vui lòng thử lại.");
            }
        }
    }
}

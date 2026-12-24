using System;

namespace TechNews.DTO
{
    /// <summary>Một điểm dữ liệu theo ngày (dùng cho biểu đồ đường/cột).</summary>
    public class DailyPoint
    {
        public DateTime Date { get; set; }
        public int Value { get; set; }
    }

    /// <summary>Một cặp nhãn - giá trị (top bài xem nhiều, số bài theo chuyên mục).</summary>
    public class LabelValue
    {
        public string Label { get; set; }
        public int Value { get; set; }
    }

    public class OverviewDTO
    {
        public int Views { get; set; }
        public int Comments { get; set; }
        public int Published { get; set; }
        public int Drafts { get; set; }
        public int Categories { get; set; }
        public int Users { get; set; }
        public int Staff { get; set; }
    }
}

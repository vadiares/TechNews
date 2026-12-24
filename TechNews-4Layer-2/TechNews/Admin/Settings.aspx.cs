using System;
using System.Collections.Generic;
using System.Web.UI.WebControls;
using TechNews.BUS;
using TechNews.DTO;
using TechNews.Helpers;

namespace TechNews.Admin
{
    public partial class SettingsPage : AdminBasePage
    {
        protected override bool AdminOnly { get { return true; } }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) BindList();
        }

        private void BindList()
        {
            rptSettings.DataSource = SettingBUS.GetAll();
            rptSettings.DataBind();
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            Dictionary<string, string> values = new Dictionary<string, string>();
            foreach (RepeaterItem item in rptSettings.Items)
            {
                HiddenField key = (HiddenField)item.FindControl("hfKey");
                TextBox val = (TextBox)item.FindControl("txtValue");
                if (key != null && val != null) values[key.Value] = (val.Text ?? "").Trim();
            }
            OperationResult r = SettingBUS.Save(values);
            UiHelper.Alert(litMsg, r.Message, r.Ok ? "success" : "danger");
        }
    }
}

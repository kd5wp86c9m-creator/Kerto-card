using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Printing;
using System.IO;
using System.Linq;
using System.Management;
using System.Net;
using System.Text;
using System.Threading;
using System.Web.Script.Serialization;
using System.Windows.Forms;

namespace KertoZebraControl
{
    internal static class Program
    {
        [STAThread]
        private static void Main()
        {
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            Application.Run(new BridgeContext());
        }
    }

    internal sealed class BridgeContext : ApplicationContext
    {
        private readonly NotifyIcon tray;
        private readonly HttpListener listener = new HttpListener();
        private volatile bool running = true;
        private const string Prefix = "http://127.0.0.1:17843/";
        private const string AllowedOrigin = "https://kd5wp86c9m-creator.github.io";

        public BridgeContext()
        {
            var menu = new ContextMenuStrip();
            menu.Items.Add("Stav KERTO Zebra Control", null, (s, e) => ShowStatus());
            menu.Items.Add("Ukončiť", null, (s, e) => ExitThread());
            tray = new NotifyIcon { Icon = SystemIcons.Application, Text = "KERTO Zebra Control", Visible = true, ContextMenuStrip = menu };
            try
            {
                listener.Prefixes.Add(Prefix);
                listener.Start();
                ThreadPool.QueueUserWorkItem(_ => ListenLoop());
                tray.ShowBalloonTip(2500, "KERTO Zebra Control", "Natívny most beží na tomto počítači.", ToolTipIcon.Info);
            }
            catch (Exception ex)
            {
                MessageBox.Show("Nepodarilo sa spustiť lokálny most. " + ex.Message, "KERTO Zebra Control", MessageBoxButtons.OK, MessageBoxIcon.Error);
                ExitThread();
            }
        }

        private void ShowStatus()
        {
            var printers = PrinterSettings.InstalledPrinters.Cast<string>().ToArray();
            MessageBox.Show("Lokálny most: aktívny\r\nPort: 17843\r\nNájdené tlačiarne: " + printers.Length + "\r\n\r\n" + string.Join("\r\n", printers), "KERTO Zebra Control");
        }

        private void ListenLoop()
        {
            while (running && listener.IsListening)
            {
                try { var context = listener.GetContext(); ThreadPool.QueueUserWorkItem(_ => Handle(context)); }
                catch (HttpListenerException) { break; }
                catch (ObjectDisposedException) { break; }
            }
        }

        private void Handle(HttpListenerContext ctx)
        {
            try
            {
                var origin = ctx.Request.Headers["Origin"];
                if (!string.IsNullOrEmpty(origin) && origin != "null" && origin != AllowedOrigin && !origin.StartsWith("http://localhost:", StringComparison.OrdinalIgnoreCase))
                {
                    Reply(ctx, 403, new { error = "Origin not allowed" }); return;
                }
                ctx.Response.Headers["Access-Control-Allow-Origin"] = string.IsNullOrEmpty(origin) ? AllowedOrigin : origin;
                ctx.Response.Headers["Vary"] = "Origin";
                ctx.Response.Headers["Access-Control-Allow-Methods"] = "GET, POST, OPTIONS";
                ctx.Response.Headers["Access-Control-Allow-Headers"] = "Content-Type";
                if (ctx.Request.HttpMethod == "OPTIONS") { ctx.Response.StatusCode = 204; ctx.Response.Close(); return; }

                var path = ctx.Request.Url.AbsolutePath.TrimEnd('/').ToLowerInvariant();
                if (ctx.Request.HttpMethod == "GET" && path == "/api/health")
                    Reply(ctx, 200, new { ok = true, name = "KERTO Zebra Control", version = "0.1.0-x86", architecture = "x86", port = 17843 });
                else if (ctx.Request.HttpMethod == "GET" && path == "/api/printers")
                    Reply(ctx, 200, new { printers = PrinterSettings.InstalledPrinters.Cast<string>().ToArray() });
                else if (ctx.Request.HttpMethod == "GET" && path == "/api/status")
                    Reply(ctx, 200, GetStatus(ctx.Request.QueryString["printer"]));
                else if (ctx.Request.HttpMethod == "POST" && path == "/api/print")
                    Print(ctx);
                else
                    Reply(ctx, 404, new { error = "Endpoint not found" });
            }
            catch (Exception ex) { try { Reply(ctx, 500, new { error = ex.Message }); } catch { } }
        }

        private object GetStatus(string requested)
        {
            var names = PrinterSettings.InstalledPrinters.Cast<string>().ToArray();
            var name = !string.IsNullOrWhiteSpace(requested) ? requested : names.FirstOrDefault(n => n.IndexOf("ZC300", StringComparison.OrdinalIgnoreCase) >= 0) ?? names.FirstOrDefault(n => n.IndexOf("Zebra", StringComparison.OrdinalIgnoreCase) >= 0);
            if (string.IsNullOrEmpty(name)) return new { connected = false, canDuplex = false, printerModel = "Zebra ZC300", printers = names, statusText = "Zebra tlačiareň sa v zozname Windows tlačiarní nenašla." };
            try
            {
                using (var searcher = new ManagementObjectSearcher("SELECT Name, PrinterStatus, DetectedErrorState, WorkOffline, PortName, DriverName FROM Win32_Printer WHERE Name='" + name.Replace("'", "''") + "'"))
                using (var results = searcher.Get())
                {
                    foreach (ManagementObject p in results)
                    {
                        var settings = new PrinterSettings { PrinterName = name };
                        return new { connected = !(p["WorkOffline"] is bool && (bool)p["WorkOffline"]), canDuplex = settings.CanDuplex, printerModel = name, interfaceName = Convert.ToString(p["PortName"]), driverVersion = Convert.ToString(p["DriverName"]), printerStatus = Convert.ToString(p["PrinterStatus"]), detectedErrorState = Convert.ToString(p["DetectedErrorState"]), statusText = "Windows eviduje tlačiareň. Detailný stav pásky/firmvéru vyžaduje Zebra SDK." };
                    }
                }
            }
            catch { }
            var fallbackSettings = new PrinterSettings { PrinterName = name };
            return new { connected = true, canDuplex = fallbackSettings.CanDuplex, printerModel = name, printers = names, statusText = "Tlačiareň je nainštalovaná vo Windows; fyzická dostupnosť nebola potvrdená." };
        }

        private void Print(HttpListenerContext ctx)
        {
            var serializer = new JavaScriptSerializer { MaxJsonLength = 20 * 1024 * 1024 };
            string body;
            using (var reader = new StreamReader(ctx.Request.InputStream, ctx.Request.ContentEncoding)) body = reader.ReadToEnd();
            var data = serializer.Deserialize<Dictionary<string, object>>(body);
            var printer = Convert.ToString(data.ContainsKey("printer") ? data["printer"] : "");
            var front = Convert.ToString(data.ContainsKey("frontPngBase64") ? data["frontPngBase64"] : "");
            var back = Convert.ToString(data.ContainsKey("backPngBase64") ? data["backPngBase64"] : "");
            if (string.IsNullOrWhiteSpace(printer) || string.IsNullOrWhiteSpace(front)) { Reply(ctx, 400, new { error = "Chýba názov tlačiarne alebo predná strana PNG." }); return; }
            var frontBytes = Convert.FromBase64String(front);
            var backBytes = string.IsNullOrWhiteSpace(back) ? null : Convert.FromBase64String(back);
            using (var f = new MemoryStream(frontBytes))
            using (var frontImage = Image.FromStream(f))
            using (var b = backBytes == null ? null : new MemoryStream(backBytes))
            using (var backImage = b == null ? null : Image.FromStream(b))
            using (var doc = new PrintDocument())
            {
                doc.PrinterSettings.PrinterName = printer;
                if (!doc.PrinterSettings.IsValid) { Reply(ctx, 400, new { error = "Vybraná tlačiareň nie je dostupná: " + printer }); return; }
                if (backImage != null && !doc.PrinterSettings.CanDuplex) { Reply(ctx, 400, new { error = "Ovládač Windows nehlási podporu obojstrannej tlače. Skontroluj duplexný modul a nastavenie ovládača Zebra." }); return; }
                doc.DefaultPageSettings.Landscape = true;
                doc.DefaultPageSettings.Margins = new Margins(0, 0, 0, 0);
                if (backImage != null && doc.PrinterSettings.CanDuplex) doc.PrinterSettings.Duplex = Duplex.Vertical;
                var side = 0;
                doc.PrintPage += (s, e) =>
                {
                    var img = side == 0 ? frontImage : backImage;
                    if (img != null) e.Graphics.DrawImage(img, e.PageBounds);
                    side++;
                    e.HasMorePages = side == 1 && backImage != null && doc.PrinterSettings.CanDuplex;
                };
                doc.Print();
            }
            Reply(ctx, 200, new { accepted = true, printer = printer, message = "Úloha bola odovzdaná Windows tlačovému ovládaču. Výsledok tlače treba potvrdiť na zariadení." });
        }

        private static void Reply(HttpListenerContext ctx, int status, object value)
        {
            var json = new JavaScriptSerializer().Serialize(value);
            var bytes = Encoding.UTF8.GetBytes(json);
            ctx.Response.StatusCode = status; ctx.Response.ContentType = "application/json; charset=utf-8"; ctx.Response.ContentLength64 = bytes.Length;
            ctx.Response.OutputStream.Write(bytes, 0, bytes.Length); ctx.Response.Close();
        }

        protected override void ExitThreadCore()
        {
            running = false;
            try { listener.Stop(); listener.Close(); } catch { }
            tray.Visible = false; tray.Dispose();
            base.ExitThreadCore();
        }
    }
}
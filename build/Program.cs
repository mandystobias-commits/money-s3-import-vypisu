// Spouštěč offline verze: rozbalí vloženou stránku do složky uživatele a otevře ji
// v samostatném okně Microsoft Edge (je součástí Windows). Internet není potřeba.
using System;
using System.Diagnostics;
using System.IO;
using System.IO.Compression;
using System.Reflection;
using System.Windows.Forms;
using Microsoft.Win32;

[assembly: AssemblyTitle("Převodník výpisů do Money S3")]
[assembly: AssemblyProduct("Převodník výpisů do Money S3")]
[assembly: AssemblyCopyright("MIT, github.com/mandystobias-commits/money-s3-import-vypisu")]
[assembly: AssemblyVersion("1.0.0.0")]

static class Program
{
    [STAThread]
    static void Main()
    {
        try
        {
            string dir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "PrevodnikVypisu");
            Directory.CreateDirectory(dir);
            string page = Path.Combine(dir, "index.html");

            // přepsat při každém spuštění, aby novější program měl i novější stránku
            using (Stream res = Assembly.GetExecutingAssembly().GetManifestResourceStream("index.html.gz"))
            using (var gz = new GZipStream(res, CompressionMode.Decompress))
            using (var file = File.Create(page))
                gz.CopyTo(file);

            string url = new Uri(page).AbsoluteUri;
            string edge = FindEdge();
            if (edge != null) Process.Start(edge, "--app=\"" + url + "\" --window-size=1280,900");
            else Process.Start(page);   // bez Edge otevřít ve výchozím prohlížeči
        }
        catch (Exception e)
        {
            MessageBox.Show("Aplikaci se nepodařilo spustit:\n" + e.Message, "Převodník výpisů",
                MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
    }

    static string FindEdge()
    {
        const string key = @"\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\msedge.exe";
        foreach (string root in new[] { "HKEY_CURRENT_USER", "HKEY_LOCAL_MACHINE" })
        {
            var p = Registry.GetValue(root + key, "", null) as string;
            if (p != null && File.Exists(p.Trim('"'))) return p.Trim('"');
        }
        return null;
    }
}

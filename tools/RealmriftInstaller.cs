using System;
using System.Diagnostics;
using System.Globalization;
using System.IO;
using System.IO.Compression;
using System.Reflection;
using System.Windows.Forms;
using Microsoft.Win32;

[assembly: AssemblyProduct("Realmrift")]
[assembly: AssemblyCompany("Flavw")]
[assembly: AssemblyVersion("0.1.1.0")]

internal static class RealmriftInstaller
{
    private const string RegistryPath = @"Software\Microsoft\Windows\CurrentVersion\Uninstall\Realmrift";
    private static readonly bool Pt = CultureInfo.CurrentUICulture.Name == "pt-BR";
    private static readonly string[] Files = { "Realmrift.exe", "Third-Party-Notices.txt", "Uninstall-Realmrift.exe" };

    private static string T(string en, string pt) { return Pt ? pt : en; }
    private static string AppPath { get { return Assembly.GetExecutingAssembly().Location; } }
    private static string StartFolder { get { return Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.Programs), "Realmrift"); } }

    [STAThread]
    private static int Main(string[] args)
    {
        bool checking = args.Length == 2 && args[0] == "--verify-payload";
        try
        {
#if REALMRIFT_UNINSTALLER
            if (args.Length == 3 && args[0] == "--finish-uninstall")
            {
                try { Process.GetProcessById(int.Parse(args[1], CultureInfo.InvariantCulture)).WaitForExit(); }
                catch (ArgumentException) { }
                File.Delete(Path.Combine(args[2], Files[2]));
                if (Directory.GetFileSystemEntries(args[2]).Length == 0)
                    Directory.Delete(args[2]);
                return 0;
            }
            if (MessageBox.Show(T("Uninstall Realmrift? Your saved games will be kept.", "Desinstalar Realmrift? Seus jogos salvos serão mantidos."),
                "Realmrift", MessageBoxButtons.OKCancel, MessageBoxIcon.Question) != DialogResult.OK) return 0;
            Uninstall();
#else
            if (checking)
            {
                Extract(Path.GetFullPath(args[1]));
                return 0;
            }
            if (!Environment.Is64BitOperatingSystem)
                throw new InvalidOperationException(T("Realmrift requires 64-bit Windows.", "Realmrift requer Windows de 64 bits."));
            Application.EnableVisualStyles();
            using (var folder = new FolderBrowserDialog())
            {
                string target = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "Programs", "Realmrift");
                using (var key = Registry.CurrentUser.OpenSubKey(RegistryPath))
                    if (key != null) target = (string)key.GetValue("InstallLocation", target);
                Directory.CreateDirectory(target);
                folder.Description = T("Choose where to install Realmrift", "Escolha onde instalar o Realmrift");
                folder.SelectedPath = target;
                if (folder.ShowDialog() != DialogResult.OK) return 0;
                Install(Path.GetFullPath(folder.SelectedPath));
                if (MessageBox.Show(T("Realmrift is installed. Play now?", "Realmrift está instalado. Jogar agora?"),
                    "Realmrift", MessageBoxButtons.YesNo, MessageBoxIcon.Information) == DialogResult.Yes)
                    Process.Start(new ProcessStartInfo(Path.Combine(folder.SelectedPath, Files[0])) { WorkingDirectory = folder.SelectedPath });
            }
#endif
            return 0;
        }
        catch (Exception error)
        {
            if (checking) Console.Error.WriteLine(error);
            else MessageBox.Show(error.Message, "Realmrift", MessageBoxButtons.OK, MessageBoxIcon.Error);
            return 1;
        }
    }

#if REALMRIFT_UNINSTALLER
    private static void Uninstall()
    {
        string path = Path.GetDirectoryName(AppPath);
        File.Delete(Path.Combine(path, Files[0]));
        File.Delete(Path.Combine(path, Files[1]));
        string shortcut = Path.Combine(StartFolder, "Realmrift.lnk");
        File.Delete(shortcut);
        if (Directory.Exists(StartFolder) && Directory.GetFileSystemEntries(StartFolder).Length == 0)
            Directory.Delete(StartFolder);
        using (var key = Registry.CurrentUser.OpenSubKey(RegistryPath))
            if (key != null && String.Equals((string)key.GetValue("InstallLocation"), path, StringComparison.OrdinalIgnoreCase))
                Registry.CurrentUser.DeleteSubKeyTree(RegistryPath, false);
        string temporary = Path.Combine(Path.GetTempPath(), "Realmrift-Uninstall-" + Guid.NewGuid().ToString("N") + ".exe");
        File.Copy(AppPath, temporary);
        Process.Start(new ProcessStartInfo(temporary, "--finish-uninstall " + Process.GetCurrentProcess().Id + " \"" + path + "\"") {
            UseShellExecute = false, CreateNoWindow = true
        });
    }
#else
    private static void Install(string path)
    {
        Extract(path);
        Directory.CreateDirectory(StartFolder);
        dynamic shell = Activator.CreateInstance(Type.GetTypeFromProgID("WScript.Shell"));
        dynamic shortcut = shell.CreateShortcut(Path.Combine(StartFolder, "Realmrift.lnk"));
        shortcut.TargetPath = Path.Combine(path, Files[0]);
        shortcut.WorkingDirectory = path;
        shortcut.Save();
        using (var key = Registry.CurrentUser.CreateSubKey(RegistryPath))
        {
            key.SetValue("DisplayName", "Realmrift");
            key.SetValue("DisplayVersion", "0.1.1");
            key.SetValue("Publisher", "Flavw");
            key.SetValue("InstallLocation", path);
            key.SetValue("DisplayIcon", Path.Combine(path, Files[0]));
            key.SetValue("UninstallString", "\"" + Path.Combine(path, Files[2]) + "\"");
            key.SetValue("NoModify", 1);
            key.SetValue("NoRepair", 1);
        }
    }

    private static void Extract(string path)
    {
        Directory.CreateDirectory(path);
        using (var stream = Assembly.GetExecutingAssembly().GetManifestResourceStream("Realmrift.Payload"))
        using (var package = new ZipArchive(stream, ZipArchiveMode.Read))
        {
            foreach (string name in Files)
            {
                string target = Path.Combine(path, name);
                string staged = target + "." + Guid.NewGuid().ToString("N") + ".tmp";
                try
                {
                    using (var source = package.GetEntry(name).Open())
                    using (var destination = File.Create(staged)) source.CopyTo(destination);
                    if (File.Exists(target)) File.Replace(staged, target, null);
                    else File.Move(staged, target);
                }
                finally { File.Delete(staged); }
            }
        }
    }
#endif
}

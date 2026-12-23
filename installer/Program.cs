using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Security.Cryptography;
using System.Text;
using System.Web.Script.Serialization;
using System.Windows.Forms;

namespace SPRussianInstaller
{
    internal static class Program
    {
        private const string Marker = "standard-procedures-ru-v1";
        private static readonly UTF8Encoding Utf8 = new UTF8Encoding(false);
        private static readonly string[] Files = {
            "standard_procedures_ru.po", "language_selector.gd",
            "ZelTerminalMono-Regular.ttf", "ZelTerminalMono-OFL.txt",
            "ZelTerminalMono-README.txt"
        };

        // Same manifest schema as the original script installer.
        public sealed class Manifest
        {
            public string marker { get; set; }
            public Dictionary<string, string> files { get; set; }
            public string overrideHash { get; set; }
        }

        [STAThread]
        private static int Main(string[] args)
        {
            if (args.Length != 0)
            {
                if (args.Length != 2 || (args[0] != "--install" && args[0] != "--uninstall"))
                {
                    Console.Error.WriteLine("Usage: --install GAME_DIRECTORY or --uninstall GAME_DIRECTORY");
                    return 2;
                }
                try
                {
                    if (args[0] == "--install") Install(args[1]); else Uninstall(args[1]);
                    Console.WriteLine("OK");
                    return 0;
                }
                catch (Exception ex) { Console.Error.WriteLine(ex.Message); return 1; }
            }
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            Application.Run(new InstallerForm());
            return 0;
        }

        private sealed class InstallerForm : Form
        {
            private TextBox path;
            private Label status;
            public InstallerForm()
            {
                Text = "Standard Procedures — Русификатор";
                StartPosition = FormStartPosition.CenterScreen;
                ClientSize = new Size(600, 292);
                MinimumSize = new Size(616, 330);
                Font = new Font("Segoe UI", 10);
                BackColor = Color.FromArgb(248, 249, 250);
                var title = new Label { Text = "Русификатор Standard Procedures", Font = new Font("Segoe UI", 17, FontStyle.Bold), Location = new Point(24,18), AutoSize = true };
                var subtitle = new Label { Text = "1541 строк  •  Русский / English  •  v0.1.2-beta", Location = new Point(26,56), AutoSize = true, ForeColor = Color.DimGray };
                var directions = new Label { Text = "Выбери папку игры (с файлами EXE и PCK):", Location = new Point(26,96), AutoSize = true };
                path = new TextBox { Location = new Point(26,123), Size = new Size(438,28), Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right };
                var browse = new Button { Text = "Обзор…", Location = new Point(474,121), Size = new Size(100,31), Anchor = AnchorStyles.Top | AnchorStyles.Right };
                browse.Click += delegate {
                    using (var dialog = new FolderBrowserDialog())
                    {
                        dialog.Description = "Папка Standard Procedures";
                        dialog.ShowNewFolderButton = false;
                        if (Directory.Exists(path.Text)) dialog.SelectedPath = path.Text;
                        if (dialog.ShowDialog(this) == DialogResult.OK) path.Text = dialog.SelectedPath;
                    }
                };
                var install = new Button { Text = "Установить", Location = new Point(26,168), Size = new Size(258,42), Anchor = AnchorStyles.Top | AnchorStyles.Left };
                var uninstall = new Button { Text = "Удалить перевод", Location = new Point(300,168), Size = new Size(274,42), Anchor = AnchorStyles.Top | AnchorStyles.Right };
                status = new Label { Text = "Оригинальные файлы и сохранения не меняются.", Location = new Point(26,226), Size = new Size(548,53), Anchor = AnchorStyles.Left | AnchorStyles.Right | AnchorStyles.Top, ForeColor = Color.DimGray };
                install.Click += delegate { RunAction(true); };
                uninstall.Click += delegate {
                    if (MessageBox.Show(this, "Удалить только файлы, добавленные русификатором?", "Подтверждение", MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes)
                        RunAction(false);
                };
                Controls.AddRange(new Control[]{title, subtitle, directions, path, browse, install, uninstall, status});
            }
            private void RunAction(bool install)
            {
                try
                {
                    if (install) Install(path.Text); else Uninstall(path.Text);
                    status.ForeColor = Color.DarkGreen;
                    status.Text = install ? "Готово! Запусти игру и проверь язык в настройках." : "Перевод отключён. Файлы игры и сохранения сохранены.";
                    MessageBox.Show(this, status.Text, "Готово", MessageBoxButtons.OK, MessageBoxIcon.Information);
                }
                catch (Exception ex)
                {
                    status.ForeColor = Color.Firebrick;
                    status.Text = ex.Message;
                    MessageBox.Show(this, ex.Message, "Не удалось выполнить", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                }
            }
        }

        private static string GameFolder(string raw)
        {
            if (String.IsNullOrWhiteSpace(raw)) throw new InvalidOperationException("Сначала выбери папку игры.");
            string game = Path.GetFullPath(raw.Trim());
            if (!Directory.Exists(game) ||
                !File.Exists(Path.Combine(game,"Standard_Procedures.exe")) ||
                !File.Exists(Path.Combine(game,"Standard_Procedures.pck")))
                throw new InvalidOperationException("В папке не найдены Standard_Procedures.exe и Standard_Procedures.pck.");
            RejectLink(game);
            if (Process.GetProcessesByName("Standard_Procedures").Length != 0)
                throw new InvalidOperationException("Сначала закрой игру.");
            return game;
        }
        private static void RejectLink(string path)
        {
            if ((File.GetAttributes(path) & FileAttributes.ReparsePoint) != 0)
                throw new InvalidOperationException("Обнаружена ссылка; выбери физическую папку игры.");
        }
        private static string Hash(byte[] bytes)
        {
            using (var sha = SHA256.Create()) return BitConverter.ToString(sha.ComputeHash(bytes)).Replace("-", "");
        }
        private static string FileHash(string path)
        {
            RejectLink(path);
            using (var stream = File.OpenRead(path))
            using (var sha = SHA256.Create())
                return BitConverter.ToString(sha.ComputeHash(stream)).Replace("-", "");
        }
        private static byte[] Embedded(string name)
        {
            using (Stream stream = Assembly.GetExecutingAssembly().GetManifestResourceStream("payload." + name))
            {
                if (stream == null) throw new InvalidDataException("Пакет повреждён: отсутствует " + name);
                using (var buffer = new MemoryStream()) { stream.CopyTo(buffer); return buffer.ToArray(); }
            }
        }
        private static void WriteNew(string path, byte[] bytes)
        {
            using (var stream = new FileStream(path, FileMode.CreateNew, FileAccess.Write, FileShare.None)) stream.Write(bytes, 0, bytes.Length);
        }
        public static void Install(string raw)
        {
            string game = GameFolder(raw);
            string mod = Path.Combine(game, "StandardProceduresRU");
            string cfg = Path.Combine(game, "override.cfg");
            if (File.Exists(cfg) || Directory.Exists(cfg) || File.Exists(mod) || Directory.Exists(mod))
                throw new InvalidOperationException("Уже есть override.cfg или StandardProceduresRU. Сначала отключи старый перевод. Чужие настройки не перезаписываются.");
            var contents = Files.ToDictionary(name => name, Embedded);
            var m = new Manifest { marker = Marker, files = contents.ToDictionary(kv => kv.Key, kv => Hash(kv.Value)) };
            string po = Path.Combine(mod, Files[0]).Replace('\\','/');
            string gd = Path.Combine(mod, Files[1]).Replace('\\','/');
            byte[] config = Utf8.GetBytes("; " + Marker + "\n[internationalization]\nlocale/translations=PackedStringArray(\"" + po + "\")\nlocale/test=\"ru\"\n\n[autoload]\nSPRussianLanguage=\"*" + gd + "\"\n");
            m.overrideHash = Hash(config);
            var written = new List<string>();
            bool created = false;
            try
            {
                Directory.CreateDirectory(mod);
                created = true;
                foreach (string name in Files)
                {
                    string target = Path.Combine(mod,name);
                    WriteNew(target,contents[name]); written.Add(target);
                }
                string manifest = Path.Combine(mod, "installed.json");
                WriteNew(manifest, Utf8.GetBytes(new JavaScriptSerializer().Serialize(m))); written.Add(manifest);
                WriteNew(cfg, config); written.Add(cfg);
                if (FileHash(cfg) != m.overrideHash) throw new IOException("Конфиг не прошёл проверку.");
            }
            catch
            {
                // Only files created by this invocation; never recurse or touch existing data.
                foreach (string path in written.AsEnumerable().Reverse())
                    try { File.Delete(path); } catch { }
                if (created) try { Directory.Delete(mod, false); } catch { }
                throw;
            }
        }
        public static void Uninstall(string raw)
        {
            string game = GameFolder(raw);
            string mod = Path.Combine(game,"StandardProceduresRU");
            string cfg = Path.Combine(game,"override.cfg");
            string mf = Path.Combine(mod,"installed.json");
            if (!File.Exists(mf)) throw new InvalidOperationException("Версия, установленная нашим установщиком, не найдена. Ничего не удалено.");
            RejectLink(mod); RejectLink(mf);
            var m = new JavaScriptSerializer().Deserialize<Manifest>(File.ReadAllText(mf, Utf8));
            if (m == null || m.marker != Marker || m.files == null || m.files.Count != Files.Length)
                throw new InvalidOperationException("Неизвестный манифест. Ничего не удалено.");
            if (!File.Exists(cfg) || FileHash(cfg) != m.overrideHash)
                throw new InvalidOperationException("override.cfg отсутствует или изменён. Удаление отменено.");
            foreach (string name in Files)
            {
                string p = Path.Combine(mod,name);
                string expected;
                if (!m.files.TryGetValue(name,out expected) || !File.Exists(p) || FileHash(p)!=expected)
                    throw new InvalidOperationException("Файл " + name + " изменён или отсутствует. Удаление отменено.");
            }
            File.Delete(cfg);
            foreach (string name in Files) File.Delete(Path.Combine(mod,name));
            File.Delete(mf);
            if (!Directory.EnumerateFileSystemEntries(mod).Any()) Directory.Delete(mod,false);
        }
    }
}

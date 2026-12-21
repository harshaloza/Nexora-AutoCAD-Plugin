using System;
using System.IO;
using System.IO.Compression;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Text;
using System.Windows.Forms;
using System.Drawing;
using System.Threading;

[assembly: AssemblyCompany("HARSHAL OZA")]
[assembly: AssemblyDescription("Created by HARSHAL OZA")]
[assembly: AssemblyCopyright("Copyright \u00a9 HARSHAL OZA")]
[assembly: AssemblyTitle("Nexora Plugin Setup")]
[assembly: AssemblyProduct("Nexora Plugin for AutoCAD 2007")]

class Setup {
    const string Marker = "; Nexora Plugin startup v1";
    const string Title = "Nexora Plugin Setup";
    const string Prog = "AutoCAD.Application.17";
    internal static string Command(string folder) {
        string p = folder.Replace('\\','/');
        return "(progn (load \"" + p + "/Nexora.lsp\") (nx:toolbar \"" + p + "\"))";
    }
    static string Startup(string folder) {
        return Marker + "\r\n" + Command(folder) + "\r\n";
    }
    static bool Owned(string text) {
        if (text == null) return false;
        string[] lines = text.TrimEnd('\r','\n').Replace("\r","").Split('\n');
        if (lines.Length != 2 || lines[0] != Marker) return false;
        string[] parts = lines[1].Split('"');
        return parts.Length == 5 && lines[1] == Command(parts[3]);
    }
    static void Write(string path, byte[] bytes) {
        if (bytes == null) { File.Delete(path); return; }
        string tmp = path + "." + Guid.NewGuid().ToString("N");
        try {
            File.WriteAllBytes(tmp,bytes);
            if (File.Exists(path)) File.Replace(tmp,path,null);
            else File.Move(tmp,path);
        } finally { File.Delete(tmp); }
    }
    internal static void Change(string root, string hook, bool remove, Action<string> activate) {
        string backup = hook + ".nexora-original";
        byte[] prior = File.Exists(hook) ? File.ReadAllBytes(hook) : null;
        string text = prior == null ? null : Encoding.Default.GetString(prior);
        bool ours = text == Startup(root);
        if (text != null && !Owned(text))
            throw new Exception("Your custom.mnl contains other startup code. Setup left it unchanged. Use the manual instructions in README.md.");
        if (remove && !ours) throw new Exception("This profile does not use this installation.");
        if (Encoding.Default.GetString(Encoding.Default.GetBytes(root)) != root || Command(root).Length > 250)
            throw new Exception("AutoCAD 2007 cannot use this installation path. Use the manual setup in a short folder.");
        byte[] restore = File.Exists(backup) ? File.ReadAllBytes(backup) : null;
        if (restore != null && (!ours || !Owned(Encoding.Default.GetString(restore))))
            throw new Exception("An earlier startup backup needs review. No changes made.\n" + backup);
        string oldRoot = remove && restore != null ? Encoding.Default.GetString(restore).Split('"')[3] : null;
        if (oldRoot != null && !File.Exists(Path.Combine(oldRoot,"Nexora.lsp")))
            throw new Exception("The original installation is missing. Check the startup backup before removing.\n" + backup);
        string owner = Path.Combine(root,".nexora-profile");
        if (Directory.Exists(root) && (!File.Exists(owner) || !String.Equals(File.ReadAllText(owner),hook,StringComparison.OrdinalIgnoreCase)))
            throw new Exception("This folder belongs to another installation or profile. Nothing was replaced.\n" + root);
        string stage = root + "." + Guid.NewGuid().ToString("N");
        string old = stage + ".old";
        bool installed = false, saved = false, changed = false;
        try {
            if (!remove) {
                using (var stream = Assembly.GetExecutingAssembly().GetManifestResourceStream("plugin.zip"))
                using (var zip = new ZipArchive(stream)) zip.ExtractToDirectory(stage);
                File.WriteAllText(Path.Combine(stage,".nexora-profile"),hook);
                if (!ours && prior != null) { Write(backup,prior); saved = true; }
            }
            if (Directory.Exists(root)) Directory.Move(root,old);
            if (!remove) { Directory.Move(stage,root); installed = true; }
            Write(hook,remove ? restore : Encoding.Default.GetBytes(Startup(root)));
            changed = true;
            activate(remove ? oldRoot : root);
        } catch {
            if (changed) Write(hook,prior);
            if (installed) Directory.Move(root,stage);
            if (Directory.Exists(old)) Directory.Move(old,root);
            if (saved) File.Delete(backup);
            throw;
        } finally {
            if (Directory.Exists(stage)) Directory.Delete(stage,true);
        }
        if (remove && restore != null) File.Delete(backup);
        if (Directory.Exists(old)) Directory.Delete(old,true);
    }

    static void Run(bool remove) {
        dynamic cad;
        try { cad = Marshal.GetActiveObject(Prog); }
        catch (COMException) {
            Type type = Type.GetTypeFromProgID(Prog);
            if (type == null) throw new Exception("Install AutoCAD 2007 and open a drawing first.");
            cad = Activator.CreateInstance(type);
            cad.Visible = true;
        }
        if (!cad.GetAcadState().IsQuiescent || cad.Documents.Count == 0)
            throw new Exception("Open a drawing, finish any active command and retry.");
        dynamic group = cad.MenuGroups.Item("CUSTOM");
        string menu = group.MenuFileName;
        string hook = Path.Combine(Path.GetDirectoryName(menu),"custom.mnl");
        string root = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),"Nexora","AutoCAD2007");
        Change(root,hook,remove,delegate(string path) {
            if (path == null) {
                foreach (dynamic bar in group.Toolbars)
                    if (bar.Name == "Nexora Plugin") { bar.Delete(); break; }
                return;
            }
            cad.ActiveDocument.SendCommand(Command(path)+"\r");
            dynamic toolbar = group.Toolbars.Item("Nexora Plugin");
            if (toolbar.Count < 15 || !((string)toolbar.Item("R - Resize").Macro).Contains(path.Replace('\\','/')))
                throw new Exception("Toolbar verification failed. Restart AutoCAD and retry.");
        });
    }

    [STAThread] static void Main() {
        Application.EnableVisualStyles();
        bool first;
        using (var mutex = new Mutex(true,"Local\\NexoraAutoCAD2007Setup",out first)) {
            if (!first) return;
            var form = new Form { Text=Title, ClientSize=new Size(490,266), StartPosition=FormStartPosition.CenterScreen,
                FormBorderStyle=FormBorderStyle.FixedDialog, MaximizeBox=false, Font=new Font("Segoe UI",10), BackColor=Color.White };
            var header = new Label { Text="Nexora Plugin", Font=new Font("Segoe UI",18,FontStyle.Bold), ForeColor=Color.FromArgb(18,70,95), Bounds=new Rectangle(96,15,370,40) };
            form.Icon = Icon.ExtractAssociatedIcon(Application.ExecutablePath);
            var logo = new PictureBox { Image=Image.FromStream(Assembly.GetExecutingAssembly().GetManifestResourceStream("Logo.png")), Bounds=new Rectangle(24,17,64,64) };
            var credit = new Label { Text="Created by HARSHAL OZA", Font=new Font("Segoe UI",10,FontStyle.Bold), ForeColor=Color.FromArgb(0,103,119), Bounds=new Rectangle(99,55,350,27) };
            var info = new Label { Text="AutoCAD 2007   /   Windows   /   15 tools\n\nSetup opens AutoCAD if needed and installs the toolbar for your current profile. Finish any active command first.", Bounds=new Rectangle(24,100,445,98) };
            var install = new Button { Text="Install or repair", Bounds=new Rectangle(24,209,175,38), BackColor=Color.FromArgb(0,103,119), ForeColor=Color.White, FlatStyle=FlatStyle.Flat };
            var remove = new Button { Text="Remove", Bounds=new Rectangle(210,209,112,38) };
            var close = new Button { Text="Close", Bounds=new Rectangle(354,209,110,38) };
            form.Controls.AddRange(new Control[]{logo,header,credit,info,install,remove,close});
            form.AcceptButton=install; form.CancelButton=close;
            close.Click += delegate { form.Close(); };
            EventHandler action = delegate(object sender,EventArgs args) {
                bool uninstall = sender == remove;
                if (uninstall && MessageBox.Show(form,"Remove the installed copy and restore the previous Nexora startup if present?",Title,MessageBoxButtons.YesNo) != DialogResult.Yes) return;
                form.UseWaitCursor=true;
                install.Enabled=remove.Enabled=false;
                try {
                    Run(uninstall);
                    MessageBox.Show(form,uninstall ? "Nexora installation removed." : "Nexora is ready. Look for the toolbar at the top of AutoCAD.",Title);
                    form.Close();
                } catch (Exception ex) {
                    MessageBox.Show(form,ex.Message+"\n\nIf AutoCAD is starting, wait for a drawing to open and try again.",Title,MessageBoxButtons.OK,MessageBoxIcon.Warning);
                } finally { form.UseWaitCursor=false; install.Enabled=remove.Enabled=true; }
            };
            install.Click+=action; remove.Click+=action;
            Application.Run(form);
        }
    }
}

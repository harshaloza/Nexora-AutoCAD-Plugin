using System;
using System.IO;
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
[assembly: AssemblyProduct("Nexora Plugin for AutoCAD 2004-2026")]
[assembly: AssemblyVersion("2.0.1.0")]

class Setup {
    const string Marker = "; Nexora Plugin startup v1";
    const string Title = "Nexora Plugin Setup 2.0.1";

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
    internal static void Change(string root, string hook, bool remove, Action<string> activate, Release release) {
        bool bundle=release.Bundle;
        string backup = hook + ".nexora-original";
        byte[] prior = !bundle && File.Exists(hook) ? File.ReadAllBytes(hook) : null;
        string text = prior == null ? null : Encoding.Default.GetString(prior);
        bool ours = text == Startup(root);
        if (text != null && !Owned(text))
            throw new Exception("Your custom.mnl contains other startup code. Setup left it unchanged. Use the manual instructions in README.md.");
        if (remove && !bundle && !ours) throw new Exception("This profile does not use this installation.");
        if (Encoding.Default.GetString(Encoding.Default.GetBytes(root)) != root || Command(root).Length > 250)
            throw new Exception("AutoCAD cannot use this installation path. Use the manual setup in a short folder.");
        byte[] restore = !bundle && File.Exists(backup) ? File.ReadAllBytes(backup) : null;
        if (restore != null && (!ours || !Owned(Encoding.Default.GetString(restore))))
            throw new Exception("An earlier startup backup needs review. No changes made.\n" + backup);
        string oldRoot = remove && restore != null ? Encoding.Default.GetString(restore).Split('"')[3] : null;
        if (oldRoot != null && !File.Exists(Path.Combine(oldRoot,"Nexora.lsp")))
            throw new Exception("The original installation is missing. Check the startup backup before removing.\n" + backup);
        if(remove && !Directory.Exists(root)) throw new Exception("No installed files were found for this release.");
        string owner = Path.Combine(root,".nexora-profile");
        if (Directory.Exists(root) && (!File.Exists(owner) || !String.Equals(File.ReadAllText(owner),hook,StringComparison.OrdinalIgnoreCase)))
            throw new Exception("This folder belongs to another installation or profile. Nothing was replaced.\n" + root);
        string stage = root + "." + Guid.NewGuid().ToString("N");
        string old = stage + ".old";
        bool installed = false, saved = false, changed = false;
        try {
            if (!remove) {
                Payload.Extract(stage);
                release.Prepare(stage,root);
                File.WriteAllText(Path.Combine(stage,".nexora-profile"),hook);
                if (!ours && prior != null) { Write(backup,prior); saved = true; }
            }
            if (Directory.Exists(root)) Directory.Move(root,old);
            if (!remove) { Directory.Move(stage,root); installed = true; }
            if(!bundle) Write(hook,remove ? restore : Encoding.Default.GetBytes(Startup(root)));
            changed = !bundle;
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

    static void Run(bool remove, Release target) {
        string root=target.Folder;
        if(target.Offline) {
            foreach(var process in System.Diagnostics.Process.GetProcessesByName("acad"))
                using(process) if(!process.HasExited)
                    throw new Exception("Save your work and close AutoCAD before changing the installed ribbon.");
            string startup="NexoraBundle"+target.Year;
            if(!target.Bundle) {
                startup=File.ReadAllText(Path.Combine(root,".nexora-profile"));
                if(!Path.IsPathRooted(startup) || !String.Equals(Path.GetExtension(startup),".mnl",StringComparison.OrdinalIgnoreCase)
                    || !File.Exists(startup) || File.ReadAllText(startup,Encoding.Default)!=Startup(root))
                    throw new Exception("The installed startup file has changed. Check your profile before continuing.");
            }
            Change(root,startup,remove,delegate(string path){},target);
            return;
        }
        string Prog=target.Prog;
        object cad;
        try { cad = Marshal.GetActiveObject(Prog); }
        catch (COMException) {
            // Launching a legacy COM server can stall for minutes on startup.
            throw new Exception("Open AutoCAD "+target.Year+" with a drawing first. Wait for the command prompt, then retry with the same Windows privileges.");
        }
        target.CheckHost((string)Com.Get(cad,"Version"));
        if (!(bool)Com.Get(Com.Get(cad,"GetAcadState"),"IsQuiescent") || (int)Com.Get(Com.Get(cad,"Documents"),"Count") == 0)
            throw new Exception("Open a drawing, finish any active command and retry.");
        object group=null;
        foreach(object candidate in Com.Each(cad,"MenuGroups")) {
            string name=(string)Com.Get(candidate,"Name");
            if(name=="CUSTOM" || name=="NEXORALEGACY") { group=candidate; break; }
        }
        if(group==null) {
            if(remove) throw new Exception("Open the AutoCAD profile used for installation.");
            string folder=Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),@"Nexora\Menus\"+target.Year);
            Directory.CreateDirectory(folder);
            string partial=Path.Combine(folder,"NexoraLegacy.mns");
            if(!File.Exists(partial)) File.WriteAllText(partial,"***MENUGROUP=NEXORALEGACY\r\n***TOOLBARS\r\n",Encoding.ASCII);
            group=Com.Get(Com.Get(cad,"MenuGroups"),"Load",partial);
        }
        string menu = (string)Com.Get(group,"MenuFileName");
        string hook = Path.ChangeExtension(menu,".mnl");

        Change(root,hook,remove,delegate(string path) {
            if (path == null) {
                foreach (object bar in Com.Each(group,"Toolbars"))
                    if ((string)Com.Get(bar,"Name") == "Nexora Plugin") { Com.Get(bar,"Delete"); break; }
                return;
            }
            Com.Get(Com.Get(cad,"ActiveDocument"),"SendCommand",Command(path)+"\r");
            object toolbar = Com.Get(Com.Get(group,"Toolbars"),"Item","Nexora Plugin");
            if ((int)Com.Get(toolbar,"Count") < 15 || !((string)Com.Get(Com.Get(toolbar,"Item","R - Resize"),"Macro")).Contains(path.Replace('\\','/')))
                throw new Exception("Toolbar verification failed. Restart AutoCAD and retry.");
        },target);
    }

    [STAThread] static void Main() {
        Application.EnableVisualStyles();
        bool first;
        using (var mutex = new Mutex(true,"Local\\NexoraUniversalSetup",out first)) {
            if (!first) return;
            var form = new Form { Text=Title, ClientSize=new Size(510,337), StartPosition=FormStartPosition.CenterScreen,
                FormBorderStyle=FormBorderStyle.FixedDialog, MaximizeBox=false, Font=new Font("Segoe UI",10), BackColor=Color.White };
            var header = new Label { Text="Nexora Plugin  v2.0.1", Font=new Font("Segoe UI",18,FontStyle.Bold), ForeColor=Color.FromArgb(18,70,95), Bounds=new Rectangle(96,15,370,40) };
            form.Icon = Icon.ExtractAssociatedIcon(Application.ExecutablePath);
            var logo = new PictureBox { Image=Image.FromStream(Assembly.GetExecutingAssembly().GetManifestResourceStream("Logo.png")), Bounds=new Rectangle(24,17,64,64) };
            var credit = new Label { Text="Created by HARSHAL OZA", Font=new Font("Segoe UI",10,FontStyle.Bold), ForeColor=Color.FromArgb(0,103,119), Bounds=new Rectangle(99,55,350,27) };
            var label=new Label {Text="Detected AutoCAD versions",Bounds=new Rectangle(24,98,460,23)};
            var list=new ComboBox {DropDownStyle=ComboBoxStyle.DropDownList,Bounds=new Rectangle(24,125,458,32)};
            var info=new Label {Bounds=new Rectangle(24,166,460,101)};
            list.SelectedIndexChanged+=delegate {
                var target=(Release)list.SelectedItem;
                info.Text=(target.Offline ? "Close AutoCAD before setup. Start it again to load the Nexora tab and toolbar." :
                    "Open this version with a drawing and finish any command. Setup uses its current profile.")+
                    "\n\nInstall one release at a time. "+(target.Year<2007 ? "DXF export uses the 2004 format." : "DXF export targets the 2007 format.");
            };
            foreach(var item in Release.Detect()) list.Items.Add(item);
            if(list.Items.Count>0) list.SelectedIndex=0;
            else info.Text="No full AutoCAD 2004-2026 installation found. Start AutoCAD once, then reopen Setup. LT is not supported.";
            var install = new Button { Text="Install or repair", Bounds=new Rectangle(24,280,175,38), BackColor=Color.FromArgb(0,103,119), ForeColor=Color.White, FlatStyle=FlatStyle.Flat };
            var remove = new Button { Text="Remove", Bounds=new Rectangle(210,280,112,38) };
            var close = new Button { Text="Close", Bounds=new Rectangle(354,280,110,38) };
            form.Controls.AddRange(new Control[]{logo,header,credit,label,list,info,install,remove,close});
            install.Enabled=remove.Enabled=list.Items.Count>0;
            form.AcceptButton=install; form.CancelButton=close;
            close.Click += delegate { form.Close(); };
            bool running=false;
            form.FormClosing += delegate(object sender,FormClosingEventArgs e) { if(running) e.Cancel=true; };
            var progress=new ProgressBar { Bounds=new Rectangle(24,246,458,12), Style=ProgressBarStyle.Marquee, Visible=false };
            form.Controls.Add(progress);
            progress.BringToFront();
            var timer=new System.Windows.Forms.Timer { Interval=8000 };
            timer.Tick+=delegate {
                timer.Stop();
                info.Text="Still waiting for AutoCAD or file access. Check AutoCAD for an open prompt or dialog and finish any active command.";
            };
            EventHandler action = delegate(object sender,EventArgs args) {
                bool uninstall = sender == remove;
                if (uninstall && MessageBox.Show(form,"Remove the installed copy and restore the previous Nexora startup if present?",Title,MessageBoxButtons.YesNo) != DialogResult.Yes) return;
                if(running) return;
                var target=(Release)list.SelectedItem;
                string instructions=info.Text;
                info.Text=(uninstall ? "Removing" : "Installing")+" Nexora for AutoCAD "+target.Year+"...";
                running=true;
                install.Enabled=remove.Enabled=list.Enabled=close.Enabled=false;
                progress.Visible=true;
                timer.Start();
                // Keep AutoCAD COM calls on one STA, separate from the WinForms message loop.
                var worker=new Thread(new ThreadStart(delegate {
                    string error=null;
                    try { Run(uninstall,target); }
                    catch(Exception ex) { error=ex.Message; }
                    form.BeginInvoke(new Action(delegate {
                        timer.Stop();
                        progress.Visible=false;
                        info.Text=instructions;
                        running=false;
                        install.Enabled=remove.Enabled=list.Enabled=close.Enabled=true;
                        if(error!=null) {
                            MessageBox.Show(form,error,Title,MessageBoxButtons.OK,MessageBoxIcon.Warning);
                            return;
                        }
                        MessageBox.Show(form,uninstall ? "Nexora installation removed." : "Nexora installed for AutoCAD "+target.Year+". Restart that release to load the tools.",Title);
                        form.Close();
                    }));
                }));
                worker.SetApartmentState(ApartmentState.STA);
                worker.Start();
            };
            install.Click+=action; remove.Click+=action;
            Application.Run(form);
        }
    }
}

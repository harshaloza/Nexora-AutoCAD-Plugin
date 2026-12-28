using System;
using System.IO;
using System.Reflection;
using System.Windows.Input;
using System.Windows.Media.Imaging;
using Autodesk.AutoCAD.Runtime;
using Autodesk.Windows;
using Acad = Autodesk.AutoCAD.ApplicationServices.Application;

[assembly: ExtensionApplication(typeof(Nexora.Ribbon))]
namespace Nexora {
    public sealed class Ribbon : IExtensionApplication {
        const string Id = "NEXORA_PLUGIN_2";
        static readonly string Root = Path.GetDirectoryName(typeof(Ribbon).Assembly.Location).Replace('\\','/');
        static readonly string[] Panels = { "Prepare", "Profiles", "Lead & resize", "Wire EDM", "Drawing" };
        static readonly string[] Keys = { "SPBC", "XEK", "NGR", "TAW", "LFDVQ" };
        DateTime next;
        public void Initialize() { Acad.Idle += Refresh; }
        public void Terminate() { Acad.Idle -= Refresh; }

        // Wait for the ribbon to be created and rebuild only if the workspace removed our tab.
        void Refresh(object sender, EventArgs args) {
            if (DateTime.UtcNow < next) return;
            next = DateTime.UtcNow.AddSeconds(2);
            try {
#if ACAD2009
                var palette=Autodesk.AutoCAD.Ribbon.RibbonServices.RibbonPaletteSet;
                if (palette == null) return;
                var control=palette.RibbonControl;
#else
                var control = ComponentManager.Ribbon;
#endif
                if (control == null) return;
                foreach (RibbonTab item in control.Tabs) if (item.Id == Id) return;
                var tab = new RibbonTab { Title="Nexora", Id=Id };
                string[] rows = File.ReadAllLines(Path.Combine(Root,"Buttons.tsv"));
                for (int i=0;i<Keys.Length;i++) {
                    var source = new RibbonPanelSource { Title=Panels[i] };
                    foreach (char key in Keys[i]) {
                        string[] row = Array.Find(rows, delegate(string r){return r[0] == key;}).Split('\t');
                        string macro = row[3] == "-" ? "_."+row[2] :
                            "(progn (setq nx:root \""+Root+"\") (load (strcat nx:root \"/Commands/"+row[3]+".lsp\")) (c:"+row[2]+"))";
                        var button = new RibbonButton {
                            Id=Id+"_"+key, Text=row[1], ShowText=true, ShowImage=true,
                            Size=RibbonItemSize.Large, Orientation=System.Windows.Controls.Orientation.Vertical,
                            ToolTip=row[4],
                            Image=Image(key,16), LargeImage=Image(key,32)
                        };
#if ACAD2009
                        button.Click += delegate { new Launch(macro).Execute(null); };
                        if (source.Rows.Count == 0) source.Rows.Add(new RibbonRow());
                        source.Rows[0].Items.Add(button);
#else
                        button.CommandHandler=new Launch(macro);
                        source.Items.Add(button);
#endif
                    }
                    tab.Panels.Add(new RibbonPanel { Source=source });
                }
                control.Tabs.Add(tab);
            } catch (System.Exception ex) {
                Acad.Idle -= Refresh;
                var doc = Acad.DocumentManager.MdiActiveDocument;
                if (doc != null) doc.Editor.WriteMessage("\nNexora ribbon: "+ex.Message);
            }
        }

        static BitmapImage Image(char key,int size) {
            var image=new BitmapImage();
            image.BeginInit();
            image.CacheOption=BitmapCacheOption.OnLoad;
            image.DecodePixelWidth=size;
            image.UriSource=new Uri(Path.Combine(Root,"Docs/Buttons/"+key+".png"),UriKind.Absolute);
            image.EndInit();
            image.Freeze();
            return image;
        }

        sealed class Launch : ICommand {
            readonly string macro;
            public Launch(string command){macro=command;}
            public bool CanExecute(object parameter){return true;}
            public event EventHandler CanExecuteChanged { add {} remove {} }
            public void Execute(object parameter) {
                var doc=Acad.DocumentManager.MdiActiveDocument;
                if(doc!=null && doc.Editor.IsQuiescent)
                    doc.SendStringToExecute(macro+"\n",true,false,false);
            }
        }
    }
}

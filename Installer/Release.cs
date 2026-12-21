using System;
using System.IO;
using System.Collections.Generic;

using System.Text;
using Microsoft.Win32;
using System.Xml.Linq;

internal sealed class Release {
    static readonly string[] Versions = {
        "16.0","16.1","16.2","17.0","17.1","17.2","18.0","18.1","18.2",
        "19.0","19.1","20.0","20.1","21.0","22.0","23.0","23.1","24.0",
        "24.1","24.2","24.3","25.0","25.1"
    };
    internal readonly int Year;
    internal string Version { get { return Versions[Year-2004]; } }
    internal bool Bundle { get { return Year>=2013; } }
    internal string Prog {
        get {
            string exact="AutoCAD.Application."+Version;
            return Type.GetTypeFromProgID(exact)!=null ? exact : "AutoCAD.Application."+Version.Split('.')[0];
        }
    }
    internal bool Offline {
        get { return Bundle || (Year>=2009 && File.Exists(Path.Combine(Folder,".nexora-profile"))); }
    }
    internal string Folder {
        get {
            return Bundle
                ? Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData),
                               "Autodesk","ApplicationPlugins","Nexora"+Year+".bundle")
                : Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
                               "Nexora","AutoCAD"+Year);
        }
    }
    internal Release(int year) { Year=year; }
    public override string ToString() {
        return "AutoCAD "+Year+(Year<2009 ? "    Classic toolbar" : "    Ribbon + classic toolbar")
            +(File.Exists(Path.Combine(Folder,".nexora-profile")) ? "    (installed)" : "");
    }
    internal static List<Release> Detect() {
        var results=new List<Release>();
        for (int year=2026;year>=2004;year--) {
            var r=new Release(year);
            if (File.Exists(Path.Combine(r.Folder,".nexora-profile")) || Registered(r.Version))
                results.Add(r);
        }
        return results;
    }
    static bool Registered(string version) {
        foreach (var view in new[]{RegistryView.Registry64,RegistryView.Registry32}) {
            if(view==RegistryView.Registry64 && !Environment.Is64BitOperatingSystem) continue;
            using(var machine=RegistryKey.OpenBaseKey(RegistryHive.LocalMachine,view))
            using(var key=machine.OpenSubKey(@"SOFTWARE\Autodesk\AutoCAD\R"+version)) {
                if(key==null) continue;
                foreach(string name in key.GetSubKeyNames()) {
                    if(!name.StartsWith("ACAD-",StringComparison.OrdinalIgnoreCase)) continue;
                    using(var product=key.OpenSubKey(name)) {
                        string dir=product==null ? null : product.GetValue("AcadLocation") as string;
                        if(!String.IsNullOrEmpty(dir) && File.Exists(Path.Combine(dir,"acad.exe"))) return true;
                    }
                }
            }
        }
        return false;
    }
    internal void CheckHost(string version) {
        if(!version.StartsWith(Version,StringComparison.Ordinal))
            throw new Exception("Connected to a different AutoCAD release. Open only AutoCAD "+Year+" and retry.");
    }
    internal void Prepare(string stage,string root) {
        foreach(var dll in Directory.GetFiles(stage,"NexoraRibbon*.dll"))
            if(Path.GetFileName(dll)!="NexoraRibbon"+Year+".dll") File.Delete(dll);
        if(Year>=2009 && !File.Exists(Path.Combine(stage,"NexoraRibbon"+Year+".dll")))
            throw new Exception("Ribbon module missing for "+Year);
        if(!Bundle) return;
        var requirements=new XElement("RuntimeRequirements",new XAttribute("OS","Win32|Win64"),
            new XAttribute("Platform","AutoCAD"),new XAttribute("SeriesMin","R"+Version),
            new XAttribute("SeriesMax","R"+Version));
        var app=new XElement("ApplicationPackage",new XAttribute("SchemaVersion","1.0"),
            new XAttribute("AutodeskProduct","AutoCAD"),new XAttribute("Name","Nexora "+Year),
            new XAttribute("AppVersion","2.0.0"),new XAttribute("Author","HARSHAL OZA"),
            new XAttribute("ProductCode","{430F5C26-1A07-495B-92CD-CA68A9D4"+Year+"}"),
            new XElement("CompanyDetails",new XAttribute("Name","HARSHAL OZA")),
            new XElement("Components",requirements,
                new XElement("ComponentEntry",new XAttribute("AppName","NexoraToolbar"+Year),
                    new XAttribute("ModuleName","./Startup.lsp"),new XAttribute("PerDocument","True"),
                    new XAttribute("LoadOnAutoCADStartup","True")),
                new XElement("ComponentEntry",new XAttribute("AppName","NexoraRibbon"+Year),
                    new XAttribute("ModuleName","./NexoraRibbon"+Year+".dll"),
                    new XAttribute("LoadOnAutoCADStartup","True"))));
        app.Save(Path.Combine(stage,"PackageContents.xml"));
        File.WriteAllText(Path.Combine(stage,"Startup.lsp"),Setup.Command(root)+"\r\n(princ)\r\n",Encoding.Default);
    }
}

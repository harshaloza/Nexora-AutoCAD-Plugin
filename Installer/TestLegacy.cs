// Runs the package checks inside the framework that each legacy installer targets.
// Uses temporary folders only. Does not modify any AutoCAD profile.
using System;
using System.Collections;
using System.IO;
using System.Reflection;
using System.Xml.Linq;

static class TestLegacy {
    const BindingFlags Static=BindingFlags.Static|BindingFlags.NonPublic;
    const BindingFlags Instance=BindingFlags.Instance|BindingFlags.NonPublic;
    static void Check(bool ok,string message) { if(!ok) throw new Exception(message); }

    static int Main(string[] args) {
        string temp=Path.Combine(Path.GetTempPath(),Guid.NewGuid().ToString());
        try {
            Assembly exe=Assembly.LoadFrom(args[0]);
            Check(exe.ImageRuntimeVersion==args[1],"Built for "+exe.ImageRuntimeVersion);
            Check(typeof(object).Assembly.ImageRuntimeVersion==args[1],"Running on "+Environment.Version);
            foreach(AssemblyName name in exe.GetReferencedAssemblies())
                Check(name.Version<=new Version(args[2]),"Needs newer "+name);
            Type release=exe.GetType("Release",true), com=exe.GetType("Com",true), key=exe.GetType("MachineKey",true);
            foreach(object found in (IEnumerable)release.GetMethod("Detect",Static).Invoke(null,null)) Console.WriteLine("Detected "+found);

            // Registry reader against a key present on every Windows installation.
            object windows=key.GetMethod("Open",Static).Invoke(null,new object[]{@"SOFTWARE\Microsoft\Windows",true});
            Check(((IList)key.GetMethod("SubKeys",Instance).Invoke(windows,null)).Contains("CurrentVersion"),"Registry enumeration failed");
            object current=key.GetMethod("Open",Static).Invoke(null,new object[]{@"SOFTWARE\Microsoft\Windows\CurrentVersion",true});
            Check(Directory.Exists((string)key.GetMethod("Text",Instance).Invoke(current,new object[]{"ProgramFilesDir"})),"Registry read failed");

            // Late-bound calls against a COM server present on every Windows installation.
            MethodInfo get=com.GetMethod("Get",Static);
            object dict=Activator.CreateInstance(Type.GetTypeFromProgID("Scripting.Dictionary",true));
            get.Invoke(null,new object[]{dict,"Add",new object[]{"tool","R"}});
            Check((int)get.Invoke(null,new object[]{dict,"Count",new object[0]})==1,"COM property failed");
            Check((string)get.Invoke(null,new object[]{dict,"Item",new object[]{"tool"}})=="R","COM indexed property failed");
            object fso=Activator.CreateInstance(Type.GetTypeFromProgID("Scripting.FileSystemObject",true));
            int drives=0;
            foreach(object drive in (IEnumerable)com.GetMethod("Each",Static).Invoke(null,new object[]{fso,"Drives"}))
                if(((string)get.Invoke(null,new object[]{drive,"DriveLetter",new object[0]})).Length==1) drives++;
            Check(drives>0,"COM enumeration failed");

            MethodInfo change=exe.GetType("Setup",true).GetMethod("Change",Static);
            Action<string> noop=delegate(string path){};
            Directory.CreateDirectory(temp);
            for(int year=2004;year<=2026;year++) {
                object target=release.GetConstructors(Instance)[0].Invoke(new object[]{year});
                string folder=Path.Combine(temp,"Nexora "+year), hook=Path.Combine(temp,"custom.mnl");
                object[] install={folder,hook,false,noop,target}, remove={folder,hook,true,noop,target};
                change.Invoke(null,install);
                string[] rows=File.ReadAllLines(folder+"/Buttons.tsv");
                Check(rows.Length==15,"Expected 15 tools");
                foreach(string row in rows) {
                    string[] cells=row.Split('\t');
                    Check(File.Exists(folder+"/Docs/Buttons/"+cells[0]+".png") && File.Exists(folder+"/Icons/"+cells[0]+".bmp"),"Missing icon "+cells[0]);
                    Check(cells[3]=="-" || File.ReadAllText(folder+"/Commands/"+cells[3]+".lsp").Contains("(defun c:"+cells[2]+" "),"Missing "+cells[3]);
                }
                string[] modules=Directory.GetFiles(folder,"*.dll");
                Check(modules.Length==(year<2009 ? 0 : 1),"Wrong ribbon count "+year);
                if(year>=2009) Check(Path.GetFileName(modules[0])=="NexoraRibbon"+year+".dll","Wrong ribbon "+year);
                if(year>=2013) {
                    var package=XDocument.Load(folder+"/PackageContents.xml");
                    string version="R"+release.GetProperty("Version",Instance).GetValue(target,null);
                    foreach(var item in package.Descendants("RuntimeRequirements"))
                        Check((string)item.Attribute("SeriesMin")==version && (string)item.Attribute("SeriesMax")==version,"Wrong series "+year);
                    foreach(var item in package.Descendants("ComponentEntry"))
                        Check(File.Exists(Path.Combine(folder,(string)item.Attribute("ModuleName"))),"Missing component "+year);
                } else Check(File.Exists(hook),"Missing startup "+year);
                // Compare every extracted file with the reference extraction made by PowerShell.
                string source=args[3];
                foreach(string file in Directory.GetFiles(source,"*",SearchOption.AllDirectories)) {
                    string relative=file.Substring(source.Length+1);
                    if(relative.StartsWith("NexoraRibbon") && relative!="NexoraRibbon"+year+".dll") continue;
                    Check(Convert.ToBase64String(File.ReadAllBytes(file))==Convert.ToBase64String(File.ReadAllBytes(Path.Combine(folder,relative))),"Damaged "+relative);
                }
                File.Delete(folder+"/Commands/NXLEAD.lsp");
                change.Invoke(null,install);
                Check(File.Exists(folder+"/Commands/NXLEAD.lsp"),"Repair failed "+year);
                change.Invoke(null,remove);
                Check(!Directory.Exists(folder) && !File.Exists(hook),"Removal failed "+year);
            }
            Console.WriteLine("Passed on .NET runtime "+Environment.Version+": 23 package layouts, registry and COM checks.");
            return 0;
        } catch(Exception ex) {
            Console.WriteLine("FAILED: "+ex);
            return 1;
        } finally { if(Directory.Exists(temp)) Directory.Delete(temp,true); }
    }
}

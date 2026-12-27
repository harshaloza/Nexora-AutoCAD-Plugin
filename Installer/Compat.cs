// Replacements for newer framework features, so one source builds for .NET 3.5 and 4.x.
using System;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using System.IO.Compression;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Text;

// Late-bound COM calls without the C# 4 "dynamic" runtime.
internal static class Com {
    internal static object Get(object target,string name,params object[] args) {
        try {
            return target.GetType().InvokeMember(name,BindingFlags.GetProperty|BindingFlags.InvokeMethod,null,target,args);
        } catch(TargetInvocationException ex) {
            // Show AutoCAD's own message, not the reflection wrapper.
            if(ex.InnerException==null) throw;
            throw new Exception(ex.InnerException.Message,ex.InnerException);
        }
    }
    internal static IEnumerable Each(object target,string name) { return (IEnumerable)Get(target,name); }
}

// Extracts the embedded plugin.zip. ZipArchive needs .NET 4.5.
internal static class Payload {
    internal static void Extract(string folder) {
        byte[] zip;
        using(var stream=Assembly.GetExecutingAssembly().GetManifestResourceStream("plugin.zip")) {
            zip=new byte[stream.Length];
            Fill(stream,zip);
        }
        int end=zip.Length-22;
        while(end>=0 && BitConverter.ToUInt32(zip,end)!=0x06054b50) end--;
        if(end<0) throw new InvalidDataException("The installer payload is damaged. Download setup again.");
        int count=BitConverter.ToUInt16(zip,end+10), entry=BitConverter.ToInt32(zip,end+16);
        Directory.CreateDirectory(folder);
        for(int i=0;i<count;i++) {
            if(BitConverter.ToUInt32(zip,entry)!=0x02014b50)
                throw new InvalidDataException("The installer payload is damaged. Download setup again.");
            int method=BitConverter.ToUInt16(zip,entry+10), packed=BitConverter.ToInt32(zip,entry+20);
            int size=BitConverter.ToInt32(zip,entry+24), nameLength=BitConverter.ToUInt16(zip,entry+28);
            int local=BitConverter.ToInt32(zip,entry+42);
            string name=Encoding.UTF8.GetString(zip,entry+46,nameLength).Replace('/','\\');
            entry+=46+nameLength+BitConverter.ToUInt16(zip,entry+30)+BitConverter.ToUInt16(zip,entry+32);
            string path=Path.Combine(folder,name);
            if(name.EndsWith("\\")) { Directory.CreateDirectory(path); continue; }
            int start=local+30+BitConverter.ToUInt16(zip,local+26)+BitConverter.ToUInt16(zip,local+28);
            var data=new byte[size];
            using(var raw=new MemoryStream(zip,start,packed)) {
                if(method==0) Fill(raw,data);
                else if(method==8) using(var inflate=new DeflateStream(raw,CompressionMode.Decompress)) Fill(inflate,data);
                else throw new InvalidDataException("Unsupported compression in the installer payload.");
            }
            Directory.CreateDirectory(Path.GetDirectoryName(path));
            File.WriteAllBytes(path,data);
        }
    }
    static void Fill(Stream stream,byte[] data) {
        for(int offset=0;offset<data.Length;) {
            int read=stream.Read(data,offset,data.Length-offset);
            if(read==0) throw new EndOfStreamException("The installer payload is incomplete. Download setup again.");
            offset+=read;
        }
    }
}

// Reads HKLM in an explicit 32-bit or 64-bit view. RegistryKey.OpenBaseKey needs .NET 4.
internal sealed class MachineKey : IDisposable {
    const int Read=0x20019, View64=0x100, View32=0x200;
    static readonly IntPtr LocalMachine=new IntPtr(unchecked((int)0x80000002));
    [DllImport("advapi32.dll",CharSet=CharSet.Unicode)]
    static extern int RegOpenKeyEx(IntPtr key,string name,int options,int access,out IntPtr result);
    [DllImport("advapi32.dll",CharSet=CharSet.Unicode)]
    static extern int RegEnumKeyEx(IntPtr key,int index,StringBuilder name,ref int length,IntPtr reserved,IntPtr type,IntPtr typeLength,IntPtr time);
    [DllImport("advapi32.dll",CharSet=CharSet.Unicode)]
    static extern int RegQueryValueEx(IntPtr key,string name,IntPtr reserved,out int type,byte[] data,ref int length);
    [DllImport("advapi32.dll")]
    static extern int RegCloseKey(IntPtr key);

    IntPtr handle;
    MachineKey(IntPtr key) { handle=key; }
    // On 32-bit Windows both views return the same key.
    internal static MachineKey Open(string path,bool wow64) {
        IntPtr key;
        return RegOpenKeyEx(LocalMachine,path,0,Read|(wow64 ? View64 : View32),out key)==0 ? new MachineKey(key) : null;
    }
    internal List<string> SubKeys() {
        var names=new List<string>();
        for(int i=0;;i++) {
            var name=new StringBuilder(256);
            int length=name.Capacity;
            if(RegEnumKeyEx(handle,i,name,ref length,IntPtr.Zero,IntPtr.Zero,IntPtr.Zero,IntPtr.Zero)!=0) return names;
            names.Add(name.ToString());
        }
    }
    internal string Text(string name) {
        int type, length=0;
        if(RegQueryValueEx(handle,name,IntPtr.Zero,out type,null,ref length)!=0 || (type!=1 && type!=2)) return null;
        var data=new byte[length];
        if(RegQueryValueEx(handle,name,IntPtr.Zero,out type,data,ref length)!=0) return null;
        string text=Encoding.Unicode.GetString(data,0,length).TrimEnd('\0');
        return type==2 ? Environment.ExpandEnvironmentVariables(text) : text;
    }
    public void Dispose() {
        if(handle!=IntPtr.Zero) RegCloseKey(handle);
        handle=IntPtr.Zero;
    }
}

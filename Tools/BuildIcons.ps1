# Run in Windows PowerShell to regenerate the toolbar bitmaps and guide.
Set-Location (Split-Path $PSScriptRoot -Parent)
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Drawing.Text;
public class NexoraIcons {
 static Color C(string s){return ColorTranslator.FromHtml("#"+s);}
 static string navy="102338",white="F4FAFF",blue="60BCFF",mint="43E3BC",gold="FFDC59",red="FF6973",violet="C0A1FF",pink="FF85C7",orange="FFA85C";
 static Graphics g;
 static Pen Ink(string col,float w){return new Pen(C(col),w){StartCap=LineCap.Round,EndCap=LineCap.Round,LineJoin=LineJoin.Round};}
 static void L(string col,float w,params float[] xy){
  PointF[] pts=new PointF[xy.Length/2];for(int i=0;i<pts.Length;i++)pts[i]=new PointF(xy[2*i],xy[2*i+1]);using(Pen p=Ink(col,w))g.DrawLines(p,pts);
 }
 static void Dot(string col,float x,float y,float r){using(Brush b=new SolidBrush(C(col)))g.FillEllipse(b,x-r,y-r,r*2,r*2);}
 static void Arc(string col,float x,float y,float r,float a,float sweep){using(Pen p=Ink(col,1.9f))g.DrawArc(p,x-r,y-r,2*r,2*r,a,sweep);}
 static void Text(string s,string col,float x,float y,float size,bool bold){
  using(Font font=new Font("Segoe UI",size,bold?FontStyle.Bold:FontStyle.Regular,GraphicsUnit.Pixel))
  using(Brush b=new SolidBrush(C(col)))g.DrawString(s,font,b,x,y,StringFormat.GenericTypographic);
 }
 static Bitmap Icon(char id,int size){
  Bitmap img=new Bitmap(size,size,PixelFormat.Format24bppRgb);
  using(g=Graphics.FromImage(img)){
   g.Clear(C(navy));g.SmoothingMode=SmoothingMode.AntiAlias;g.TextRenderingHint=TextRenderingHint.AntiAliasGridFit;
   g.ScaleTransform(size/24f,size/24f);
   string a=blue;
   switch(id){
    case 'Q':
     L(mint,2,4,9,4,3,21,3,21,20,12,20);
     L(gold,1.6f,9,11,16,11);L(gold,1.6f,12.5f,7.5f,12.5f,14.5f);break;
    case 'V':
     L(white,1.6f,5,9,5,2,16,2,21,7,21,21,12,21);
     L(white,1.5f,16,2,16,7,21,7);
     L(red,2,9,9,18,9,18,16,12,16,12,12,9,12,9,9);break;
    case 'S':
     using(Pen p=Ink(a,2.2f))g.DrawBezier(p,3,9,9,-10,15,29,21,6);
     Dot(white,3,9,1.6f);Dot(white,21,6,1.6f);Dot(white,12,9,1.4f);break;
    case 'P':a=mint;
     L(white,1.5f,3,9,7,3,14,3,21,10);Arc(a,13,6,9,40,60);
     Dot(a,7,3,1.8f);Dot(a,14,3,1.8f);break;
    case 'D':a=orange;
     L(white,1.7f,6,10,6,3,15,3,19,7,19,9);L(a,2,11,14,21,14);L(a,2,17,10,21,14,17,18);break;
    case 'B':a=violet;
     L(a,2,6,10,6,4,20,4,20,17,13,17);L(white,1.8f,10,8,16,10,12,13,10,8);break;
    case 'X':a=red;
     L(a,2,3,8,3,3,8,3);L(a,2,16,3,21,3,21,8);L(a,2,21,14,21,19,16,19);
     L(white,1.7f,8,6,16,14);L(white,1.7f,16,6,8,14);break;
    case 'T':a=mint;
     L(a,2,4,10,7,4,17,4,22,17,13,17);L(white,1.6f,10,8,15,8);L(white,1.6f,12,12,17,12);break;
    case 'A':
     L(a,2,5,9,13,9,20,16);L(white,2,15,15,20,16,19,11);L(white,1.7f,5,4,13,4);break;
    case 'W':a=gold;
     L(a,2,3,5,17,5);L(pink,2,11,17,21,17);L(white,1.8f,10,2,18,20);Dot(mint,14,11,2);break;
    case 'E':a=violet;
     L(a,2,3,5,10,5,18,16,21,16);Dot(white,10,5,2);
     L(white,2.8f,11,13,20,4);Dot(a,20,4,1.7f);break;
    case 'R':
     L(mint,2,5,10,5,3,21,3,21,19,12,19);
     Arc(blue,13,11,5,0,360);L(white,1.7f,9,15,18,6,14,6);L(white,1.7f,18,6,18,10);break;
    case 'G':
     Arc(red,13,11,9,185,272);L(red,2,4,10,13,10,13,20);
     Arc(blue,7,5,2.6f,0,360);L(white,1.7f,7,5,7,10);Dot(mint,7,10,1.7f);break;
    case 'N':
     L(gold,2,7,3,21,3,21,20,12,20); L(white,2,5,10,21,10);
     Dot(mint,5,10,2.4f);Dot(red,21,10,2.2f);break;
    case 'F':
     L(blue,1.8f,5,10,5,2,16,2,21,7,21,21,12,21);
     L(blue,1.5f,16,2,16,7,21,7);L(mint,2.4f,10,12,13,15,18,10);break;
    case 'L':
     L(mint,2,4,6,13,2,22,6,13,10,4,6);
     L(blue,2,5,11,13,15,22,11);L(white,2,11,19,13,20,22,16);break;
    case 'C':
     L(blue,2,5,10,5,3,12,3);L(blue,2,18,3,21,3,21,20,12,20);
     Dot(red,12,3,1.8f);Dot(red,18,3,1.8f);L(mint,2.4f,10,11,13,14,18,8);break;
    case 'K':a=red;
     Arc(a,13,11,7,-22,314);L(a,2,16,4.6f,19,1.8f,22,5,19.5f,8.4f);L(white,1.6f,13,11,20,4);break;
   }
   using(Brush back=new SolidBrush(C(navy)))g.FillRectangle(back,0,11,10,13);
   Text(id.ToString(),white,0.8f,9.3f,id=='W'?10:12,true);
  }
  return img;
 }
 public static void Make(string root,string[] labels){
  string keys="SPDBXTAWEKLFNGRCVQ";
  Bitmap sheet=new Bitmap(970,568);
  using(Graphics board=Graphics.FromImage(sheet)){
   board.Clear(C("F3F6FA"));g=board;g.TextRenderingHint=TextRenderingHint.AntiAliasGridFit;
   Text("NEXORA   /   AUTOCAD 2007", "246A83",24,14,15,true);
   Text("Toolbar guide",navy,24,35,30,true);
   for(int i=0;i<keys.Length;i++){
    char key=keys[i];
    if(key=='V'||key=='Q')using(Bitmap pic=Icon(key,52))pic.Save(root+"/Docs/Buttons/"+key+".png",ImageFormat.Png);
    using(Bitmap sm=Icon(key,16))sm.Save(root+"/Icons/Small/"+key+".bmp",ImageFormat.Bmp);
    using(Bitmap lg=Icon(key,24)){lg.Save(root+"/Icons/"+key+".bmp",ImageFormat.Bmp);board.DrawImageUnscaled(lg,418+i*30,36);}
    int x=24+(i/6)*316,y=94+(i%6)*78;
    using(Bitmap pic=Icon(key,52))board.DrawImageUnscaled(pic,x,y);
    g=board;Text(labels[i].Split('|')[0],navy,x+64,y+2,17,true);
    Text(labels[i].Split('|')[1],"415B71",x+64,y+28,14,false);
   }
  }
  sheet.Save(root+"/Docs/Toolbar.png",ImageFormat.Png);sheet.Dispose();
 }
}
"@
$labels = @(
'Spline to Arcs|Convert drawing splines'
'Polyline to Arcs|Convert dense polylines'
'Export DXF 2007|Save curves and annotations'
'Create Boundary|Pick inside a closed area'
'Explode|Separate joined segments'
'Taper Note|Place a framed cutting note'
'Profile Arrow|Label a cutting profile'
'WireCut Preview|Simulate wire movement'
'Edit Polyline|Run native PEDIT'
'Circle and Tab|Yellow circle PEDIT or red tab'
'Set ByLayer|Reset curve display properties'
'ByLayer Defaults|Set defaults for new objects'
'Lead In|Join a lead and one profile'
'Auto Lead|Pick a hole and one edge'
'Resize|Circles, squares and rectangles'
'Profile Check|Find gaps and open ends'
'PDF 1:1|Export a window at actual size'
'Center Square|Draw from the center'
)
[NexoraIcons]::Make((Get-Location).Path,$labels)

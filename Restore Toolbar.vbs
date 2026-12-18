On Error Resume Next
Set app = GetObject(, "AutoCAD.Application.17")
If Err.Number <> 0 Then
 MsgBox "Open AutoCAD 2007 first."
 WScript.Quit
End If
On Error GoTo 0
Set fs = CreateObject("Scripting.FileSystemObject")
root = fs.GetParentFolderName(WScript.ScriptFullName)
Set bars = app.MenuGroups.Item("CUSTOM").Toolbars
On Error Resume Next
Set bar = bars.Item("To Arcs")
If Err.Number <> 0 Then
 Err.Clear
 Set bar = bars.Add("To Arcs")
End If
On Error GoTo 0
Sub InstallButton(title, cmd, icon)
 Dim btn, item, macro, pic, sourceFile
 sourceFile = "SPLARC.lsp"
 If cmd = "NXDXF" Then sourceFile = "NXDXF.lsp"
 macro = "(progn (load """ & Replace(root,"\","/") & "/" & sourceFile & """) (c:" & cmd & "))" & vbCr
 Set btn = Nothing
 For Each item In bar
  If item.Name = title Then Set btn = item
 Next
 If btn Is Nothing Then Set btn = bar.AddToolbarButton(CLng(bar.Count),title,title,macro)
 btn.Macro = macro
 pic = root & "\" & icon & ".bmp"
 btn.SetBitmaps pic,pic
End Sub
InstallButton "Splines to Arcs","SPLARC","S"
InstallButton "Dense Polylines to Arcs","DENSEARCS","P"
InstallButton "Selected curves to DXF 2007","NXDXF","D"
bar.Visible = True


Option Explicit
Dim app, fs, root, menu, hook, file, line, marker, name
On Error Resume Next
Set app = GetObject(, "AutoCAD.Application.17")
If Err.Number <> 0 Then
 MsgBox "Open AutoCAD 2007 with a drawing first."
 WScript.Quit 1
End If
On Error GoTo 0
Set fs = CreateObject("Scripting.FileSystemObject")
root = fs.GetParentFolderName(WScript.ScriptFullName)
For Each name In Array("Nexora.lsp","Commands\SPLARC.lsp","Commands\NXDXF.lsp","Icons\S.bmp","Icons\P.bmp","Icons\D.bmp","Commands\NXBOUND.lsp","Icons\B.bmp","Icons\X.bmp","Icons\T.bmp","Commands\NXTAPER.lsp","Dialogs\NXTAPER.dcl","Commands\NXPROFILE.lsp","Icons\A.bmp","Icons\W.bmp","Dialogs\NXWIRE.dcl","Commands\NXWIRE.lsp","Preview\WireView.html","Icons\E.bmp","Commands\CircleTools.lsp","Icons\K.bmp","Dialogs\NXKTAB.dcl","Commands\NXBYLAYER.lsp","Icons\L.bmp","Icons\F.bmp","Commands\NXLEAD.lsp","Icons\N.bmp","Icons\G.bmp","Icons\R.bmp","Commands\NXRESIZE.lsp","Dialogs\NXRESIZE.dcl","Commands\NXCHECK.lsp","Icons\C.bmp","Commands\NXPDF.lsp","Icons\V.bmp","Commands\NXSQUARE.lsp","Icons\Q.bmp","Commands\NexoraSquare.dll")
 If Not fs.FileExists(fs.BuildPath(root,name)) Then
  MsgBox "Missing " & name & ". Keep the original subfolders intact."
  WScript.Quit 1
 End If
Next
menu = app.MenuGroups.Item("CUSTOM").MenuFileName
hook = fs.BuildPath(fs.GetParentFolderName(menu),"custom.mnl")
marker = "; Nexora Plugin startup v1"
If fs.FileExists(hook) Then
 Set file = fs.OpenTextFile(hook,1)
 If file.AtEndOfStream Then WScript.Quit 1
 If file.ReadLine <> marker Then
  MsgBox "Existing custom.mnl left unchanged. See README for manual setup."
  WScript.Quit 1
 End If
 file.Close
End If
root = Replace(root,"\","/")
line = "(progn (load """ & root & "/Nexora.lsp"") (nx:toolbar """ & root & """))"
Set file = fs.CreateTextFile(hook,True)
file.WriteLine marker
file.WriteLine line
file.Close
If app.GetAcadState.IsQuiescent Then app.ActiveDocument.SendCommand line & vbCr

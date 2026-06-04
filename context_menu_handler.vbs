' RootLine Nomen Context Menu Handler (VBScript)
' This script launches the RootLine Nomen application silently without any console windows
'
' This script is designed for use with the built executable distribution.
' It expects the application to be in the same directory as this script.

Dim objShell, exePath, filePath, args

Set objShell = CreateObject("WScript.Shell")

' Get the directory where this script is located (same as the .exe)
scriptPath = WScript.ScriptFullName
scriptDir = Left(scriptPath, InStrRev(scriptPath, "\"))
exePath = scriptDir & "RootLineNomen.exe"

' Get the file path from command line argument
If WScript.Arguments.Count > 0 Then
    filePath = WScript.Arguments(0)
    ' Build command - run the executable with the file path
    args = Chr(34) & exePath & Chr(34) & " " & Chr(34) & filePath & Chr(34)
    ' Run hidden (0 = hidden window, False = don't wait)
    objShell.Run args, 0, False
End If

Set objShell = Nothing

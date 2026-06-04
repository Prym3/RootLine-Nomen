"""
Context Menu Manager for Windows Explorer Integration
Handles registration and cleanup of the RootLine Nomen context menu option.
"""

import sys
import os
import winreg
from pathlib import Path


class ContextMenuManager:
    """Manages Windows Explorer context menu registration for RootLine Nomen"""
    def __init__(self, app_name="RootLineNomen"):
        self.app_name = app_name
        self.menu_text = "RootLine Nomen"
        self.registry_path = f"Software\\Classes\\*\\shell\\{app_name}"
        self.command_path = f"{self.registry_path}\\command"
    def get_app_path(self):
        """Get the absolute path to the main.py script"""
        if getattr(sys, 'frozen', False):
            return sys.executable
        else:
            return str(Path(__file__).parent.parent.parent / "main.py")
    def get_icon_path(self):
        """Get the path to the application icon"""
        if getattr(sys, 'frozen', False):
            base_path = Path(sys.executable).parent
        else:
            base_path = Path(__file__).parent.parent.parent
        icon_path = base_path / "icon.ico"
        if icon_path.exists():
            return str(icon_path)
        return None
    def _create_vbs_script(self):
        """Create the VBScript handler for context menu (silent execution)"""
        try:
            if getattr(sys, 'frozen', False):
                base_path = Path(sys.executable).parent
                exe_path = sys.executable
            else:
                base_path = Path(__file__).parent.parent.parent
                exe_path = str(base_path / "main.py")
            vbs_path = base_path / "context_menu_handler.vbs"
            vbs_content = f"""' RootLine Nomen Context Menu Handler (VBScript)
' This script launches the RootLine Nomen application silently without any console windows
'
' This script is designed for use with the built executable distribution.
' It expects the application to be in the same directory as this script.

Dim objShell, exePath, filePath, args

Set objShell = CreateObject("WScript.Shell")

' Get the directory where this script is located (same as the .exe)
scriptPath = WScript.ScriptFullName
scriptDir = Left(scriptPath, InStrRev(scriptPath, "\\"))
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
"""
            with open(vbs_path, 'w') as f:
                f.write(vbs_content)
            return str(vbs_path)
        except Exception as e:
            print(f"Failed to create VBScript: {e}")
            return None
    def register(self):
        """Register the context menu in Windows registry (HKCU)"""
        try:
            vbs_script_path = self._create_vbs_script()
            if not vbs_script_path:
                return False
            icon_path = self.get_icon_path()
            registry_paths = [
                f"Software\\Classes\\*\\shell\\{self.app_name}",
                f"Software\\Classes\\Directory\\shell\\{self.app_name}",
                f"Software\\Classes\\Directory\\Background\\shell\\{self.app_name}"
            ]
            for reg_path in registry_paths:
                command_path = f"{reg_path}\\command"
                with winreg.CreateKey(winreg.HKEY_CURRENT_USER, reg_path) as key:
                    winreg.SetValue(key, "", winreg.REG_SZ, self.menu_text)
                    if icon_path:
                        winreg.SetValueEx(key, "Icon", 0, winreg.REG_SZ, icon_path)
                    winreg.SetValueEx(key, "Position", 0, winreg.REG_SZ, "Top")
                    winreg.SetValueEx(key, "MultiSelectModel", 0, winreg.REG_SZ, "Player")
                if "Background" in reg_path:
                    command = f'wscript.exe //nologo "{vbs_script_path}" "%V"'
                else:
                    command = f'wscript.exe //nologo "{vbs_script_path}" "%1"'
                with winreg.CreateKey(winreg.HKEY_CURRENT_USER, command_path) as key:
                    winreg.SetValue(key, "", winreg.REG_SZ, command)
            return True
        except Exception as e:
            print(f"Failed to register context menu: {e}")
            return False
    def unregister(self):
        """Remove the context menu from Windows registry"""
        try:
            registry_paths = [
                f"Software\\Classes\\*\\shell\\{self.app_name}",
                f"Software\\Classes\\Directory\\shell\\{self.app_name}",
                f"Software\\Classes\\Directory\\Background\\shell\\{self.app_name}"
            ]
            for reg_path in registry_paths:
                command_path = f"{reg_path}\\command"
                try:
                    winreg.DeleteKey(winreg.HKEY_CURRENT_USER, command_path)
                except FileNotFoundError:
                    pass
                try:
                    winreg.DeleteKey(winreg.HKEY_CURRENT_USER, reg_path)
                except FileNotFoundError:
                    pass
            return True
        except Exception as e:
            print(f"Failed to unregister context menu: {e}")
            return False
    def is_registered(self):
        """Check if the context menu is currently registered"""
        try:
            winreg.OpenKey(winreg.HKEY_CURRENT_USER, f"Software\\Classes\\*\\shell\\{self.app_name}")
            return True
        except FileNotFoundError:
            return False

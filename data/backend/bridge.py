
import sys
import os
import re
import shutil
import json
import ctypes
from pathlib import Path
from typing import List, Dict, Optional, Any

from PySide6.QtCore import QObject, Slot, Signal, Property, QUrl
from PySide6.QtWidgets import QFileDialog, QApplication

class FileOrganizer:
    def __init__(self):
        self.current_folder = None
        self.preview_data = []
        self.last_file_path = None
        self.last_folder_path = None
    def get_placeholder_path(self):
        """Get the path to the placeholder file (any extension) relative to the executable"""
        if getattr(sys, 'frozen', False):
            base_path = os.path.dirname(sys.executable)
        else:
            base_path = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
        base_dir = Path(base_path)
        search_dirs = [base_dir, base_dir / 'data']
        for search_dir in search_dirs:
            if search_dir.exists():
                for file_path in search_dir.iterdir():
                    if file_path.is_file() and file_path.stem.lower() == 'placeholder':
                        return file_path
        return None
    def get_valid_start_directory(self, path: str = None) -> str:
        """Get a valid directory path, trying parent if path doesn't exist"""
        if not path or not path.strip():
            return os.getcwd()
        if "|" in path:
            path = path.split("|")[0].strip()
        path = path.strip()
        if os.sep == '\\':
            path = path.replace('/', '\\')
        try:
            path = os.path.normpath(path)
        except Exception:
            pass
        if os.path.exists(path) and os.path.isdir(path):
            return path
        if os.path.exists(path) and os.path.isfile(path):
            parent = os.path.dirname(path)
            if parent and os.path.exists(parent) and os.path.isdir(parent):
                return parent
        current_path = path
        for _ in range(10):
            try:
                parent_dir = os.path.dirname(current_path)
            except Exception:
                break
            if not parent_dir or parent_dir == current_path:
                break
            try:
                parent_dir = os.path.normpath(parent_dir)
            except Exception:
                break
            if os.path.exists(parent_dir) and os.path.isdir(parent_dir):
                return parent_dir
            current_path = parent_dir
        return os.getcwd()

    def get_file_count(self, file_paths: str) -> int:
        """Get the count of files from the file paths string"""
        if not file_paths:
            return 0
        return len(file_paths.split("|"))
    def windows_explorer_sort_key(self, name: str):
        """Create a sort key that matches Windows Explorer's natural sorting using native API"""
        try:
            class SortKey:
                def __init__(self, s):
                    self.s = s
                def __lt__(self, other):
                    return ctypes.windll.shlwapi.StrCmpLogicalW(ctypes.c_wchar_p(self.s), ctypes.c_wchar_p(other.s)) < 0
            return SortKey(name)
        except Exception:
            parts = re.split(r'(\d+)', name)
            converted_parts = []
            for part in parts:
                if part.isdigit():
                    converted_parts.append(int(part))
                else:
                    converted_parts.append(part.lower())
            return converted_parts
    def get_files_in_folder(self, folder_path: str, recursive: bool = True, 
                           include_extensions: List[str] = None, 
                           exclude_extensions: List[str] = None) -> List[Path]:
        """Get all files in folder with optional filtering"""
        folder = Path(folder_path)
        files = []
        try:
            if recursive:
                pattern = "**/*"
                for file_path in folder.glob(pattern):
                    if file_path.is_file():
                        if include_extensions:
                            if file_path.suffix.lower().lstrip('.') not in [ext.lower().lstrip('.') for ext in include_extensions]:
                                continue
                        if exclude_extensions:
                            if file_path.suffix.lower().lstrip('.') in [ext.lower().lstrip('.') for ext in exclude_extensions]:
                                continue
                        files.append(file_path)
            else:
                for item in folder.iterdir():
                    if item.is_file():
                        if include_extensions:
                            if item.suffix.lower().lstrip('.') not in [ext.lower().lstrip('.') for ext in include_extensions]:
                                continue
                        if exclude_extensions:
                            if item.suffix.lower().lstrip('.') in [ext.lower().lstrip('.') for ext in exclude_extensions]:
                                continue
                        files.append(item)
        except (PermissionError, OSError):
            return []
        return sorted(files, key=lambda p: self.windows_explorer_sort_key(p.name))

    def walk_directories_windows_order(self, root_path: Path, recursive: bool = True):
        folders = []
        def walk_dir(current_path: Path):
            try:
                all_items = list(current_path.iterdir())
                subdirs = [d for d in all_items if d.is_dir()]
            except (PermissionError, OSError):
                return
            subdirs.sort(key=lambda p: self.windows_explorer_sort_key(p.name))
            for subdir in subdirs:
                folders.append(subdir)
                if recursive:
                    walk_dir(subdir)
        if recursive:
            walk_dir(root_path)
        else:
            folders = [root_path] if root_path.is_dir() else []
        return folders

    def generate_basic_pattern_name(self, folder_index: int, prefix: str = "", suffix: str = "") -> str:
        number = folder_index
        name_parts = []
        if prefix:
            name_parts.append(prefix)
        name_parts.append(str(number))
        if suffix:
            name_parts.append(suffix)
        return "".join(name_parts)

    def generate_folder_numbering(self, folder_path: str, numbering_type: str, 
                                custom_prefix: str = "", custom_number: str = "", 
                                custom_suffix: str = "", recursive: bool = True,
                                include_extensions: List[str] = None,
                                exclude_extensions: List[str] = None,
                                move_to_root: bool = False, add_placeholder: bool = False) -> List[Dict]:
        if "|" in folder_path:
            root_paths = [Path(p.strip()) for p in folder_path.split("|") if p.strip()]
        else:
            root_paths = [Path(folder_path)]
        results = []
        global_folder_counter = 1
        global_file_counter = 1
        for root_folder in root_paths:
            if not root_folder.exists():
                continue
            if recursive:
                folders = self.walk_directories_windows_order(root_folder, recursive=True)
                if root_folder.is_dir():
                    folders.insert(0, root_folder)
            else:
                folders = [root_folder] if root_folder.is_dir() else []
            folder_numbers = {}
            for folder_path_item in folders:
                files = self.get_files_in_folder(str(folder_path_item), False, include_extensions, exclude_extensions)
                if not files:
                    continue
                folder_number = str(global_folder_counter)
                global_folder_counter += 1
                folder_numbers[folder_path_item] = folder_number
                folder_name = folder_path_item.name
                base_number = folder_number
                file_counter = 1
                for file_path in files:
                    file_extension = file_path.suffix
                    if numbering_type == "auto":
                        base_new_name = f"{base_number}.{file_counter}{file_extension}"
                    elif numbering_type == "custom":
                        pattern_name = self.generate_basic_pattern_name(file_counter, custom_prefix, custom_suffix)
                        base_new_name = f"{base_number}.{pattern_name}{file_extension}"
                    else:
                        base_new_name = f"{folder_name} {base_number}.{file_counter}{file_extension}"
                    new_name = base_new_name
                    if move_to_root:
                        destination_path = root_folder / new_name
                    else:
                        destination_path = file_path.parent / new_name
                    try:
                        rel_path = file_path.relative_to(root_folder)
                        if len(rel_path.parts) > 1:
                            relative_folder = str(rel_path.parent)
                        else:
                            relative_folder = "Root"
                        display_name = file_path.name
                    except ValueError:
                        relative_folder = "Unknown"
                        display_name = file_path.name

                    results.append({
                        "original_path": str(file_path),
                        "new_name": new_name,
                        "destination_path": str(destination_path),
                        "folder": folder_name,
                        "relative_folder": relative_folder,
                        "original_name": display_name,
                        "file_index": file_counter,
                        "move_to_root": move_to_root,
                        "is_placeholder": False
                    })
                    file_counter += 1
                    global_file_counter += 1
                if add_placeholder and files:
                    placeholder_source = self.get_placeholder_path()
                    if placeholder_source and placeholder_source.exists():
                        placeholder_extension = placeholder_source.suffix
                        placeholder_file_counter = file_counter
                        if numbering_type == "auto":
                            placeholder_name = f"{base_number}.{placeholder_file_counter}{placeholder_extension}"
                        elif numbering_type == "custom":
                            pattern_name = self.generate_basic_pattern_name(placeholder_file_counter, custom_prefix, custom_suffix)
                            placeholder_name = f"{base_number}.{pattern_name}{placeholder_extension}"
                        else:
                            placeholder_name = f"{folder_name} {base_number}.{placeholder_file_counter}{placeholder_extension}"
                        if move_to_root:
                            destination_path = root_folder / placeholder_name
                        else:
                            destination_path = folder_path_item / placeholder_name
                        try:
                            rel_path_to_folder = folder_path_item.relative_to(root_folder)
                            if rel_path_to_folder == Path("."):
                                relative_folder = "Root"
                            else:
                                relative_folder = str(rel_path_to_folder)
                            display_name = f"{placeholder_name} (New)"
                        except Exception:
                            relative_folder = "Unknown"
                            display_name = placeholder_name

                        results.append({
                            "original_path": str(placeholder_source),
                            "new_name": placeholder_name,
                            "destination_path": str(destination_path),
                            "folder": folder_name,
                            "relative_folder": relative_folder,
                            "original_name": display_name,
                            "file_index": placeholder_file_counter,
                            "move_to_root": move_to_root,
                            "is_placeholder": True
                        })
        return results

    def generate_renamer_preview(self, input_path: str, name_pattern: str, 
                               start_number: int = 1, number_padding: int = 2,
                               renaming_type: str = "normal", decimal_first_number: str = "1",
                               add_placeholder: bool = False,
                               casing: str = "original", date_option: str = "none", 
                               date_format: str = "YYYY-MM-DD", new_extension: str = "") -> List[Dict]:
        results = []
        if "|" in input_path:
            file_paths = input_path.split("|")
            files = [Path(p) for p in file_paths if Path(p).exists()]
            files.sort(key=lambda p: self.windows_explorer_sort_key(p.name))
            target_dir = Path(file_paths[0]).parent
        else:
            folder = Path(input_path)
            if folder.exists() and folder.is_dir():
                files = [f for f in folder.iterdir() if f.is_file()]
                files.sort(key=lambda p: self.windows_explorer_sort_key(p.name))
            elif folder.exists() and folder.is_file():
                files = [folder]
            else:
                return results
            target_dir = folder
        import datetime
        for i, file_path in enumerate(files):
            original_name_full = file_path.name
            original_stem = file_path.stem
            if renaming_type == "original":
                base_name = original_stem
            elif renaming_type == "decimal":
                second_number = i
                if str(decimal_first_number).isalpha():
                    base_name = f"{decimal_first_number}{second_number}"
                else:
                    base_name = f"{decimal_first_number}.{second_number}"
            else:
                number = start_number + i
                base_name = str(number)
            if casing == "lowercase":
                base_name = base_name.lower()
            elif casing == "uppercase":
                base_name = base_name.upper()
            elif casing == "title":
                base_name = base_name.title()
            if date_option != "none":
                try:
                    mtime = file_path.stat().st_mtime
                    dt_obj = datetime.datetime.fromtimestamp(mtime)
                    date_str = date_format.replace("YYYY", "%Y").replace("MM", "%m").replace("DD", "%d")
                    formatted_date = dt_obj.strftime(date_str)
                    if date_option == "start":
                        base_name = f"{formatted_date}_{base_name}"
                    elif date_option == "end":
                        base_name = f"{base_name}_{formatted_date}"
                except Exception:
                    pass
            if new_extension:
                ext = new_extension if new_extension.startswith(".") else f".{new_extension}"
            else:
                ext = file_path.suffix
                if casing == "lowercase":
                    ext = ext.lower()
                elif casing == "uppercase":
                    ext = ext.upper()

            new_name = f"{base_name}{ext}"
            results.append({
                "original_path": str(file_path),
                "new_name": new_name,
                "original_name": original_name_full,
                "is_placeholder": False
            })
        if add_placeholder and results:
             placeholder_source = self.get_placeholder_path()
             if placeholder_source and placeholder_source.exists():
                placeholder_ext = new_extension if new_extension.startswith(".") else f".{new_extension}" if new_extension else placeholder_source.suffix
                placeholder_number = len(files) + 1
                placeholder_name = f"Placeholder_{placeholder_number}{placeholder_ext}"
                results.append({
                    "original_path": str(placeholder_source),
                    "new_name": placeholder_name,
                    "original_name": placeholder_source.name,
                    "is_placeholder": True,
                    "target_directory": str(target_dir)
                })
        return results

    def execute_organization(self, preview_data: List[Dict], dry_run: bool = True, progress_callback=None, add_placeholder: bool = False, delete_empty_folders: bool = False) -> Dict:
        results = {
            "success": 0,
            "failed": 0,
            "errors": [],
            "new_paths": [],
            "placeholder_added": False,
            "folders_deleted": 0,
            "undo_operations": []
        }
        regular_items = [item for item in preview_data if not item.get("is_placeholder", False)]
        placeholder_items = [item for item in preview_data if item.get("is_placeholder", False)]
        folders = {}
        original_folders = set()
        for item in regular_items:
            folder_name = item.get("folder", "unknown")
            if folder_name not in folders:
                folders[folder_name] = []
            folders[folder_name].append(item)
            try:
                original_folders.add(str(Path(item["original_path"]).parent))
            except:
                pass
        placeholder_by_folder = {}
        for placeholder_item in placeholder_items:
            folder_name = placeholder_item.get("folder", "unknown")
            placeholder_by_folder[folder_name] = placeholder_item
        total_items = len(regular_items) + len(placeholder_items) if add_placeholder else len(regular_items)
        processed_items = 0
        for folder_name, folder_items in folders.items():
            for item in folder_items:
                try:
                    original_path = Path(item["original_path"])
                    new_name = item["new_name"]
                    if "destination_path" in item:
                        new_path = Path(item["destination_path"])
                    else:
                        new_path = original_path.parent / new_name
                    if not dry_run:
                        if new_path != original_path:
                            if new_path.exists():
                                counter = 1
                                base_name = new_path.stem
                                extension = new_path.suffix
                                while new_path.exists():
                                    new_name = f"{base_name}_{counter}{extension}"
                                    new_path = new_path.parent / new_name
                                    counter += 1
                            new_path.parent.mkdir(parents=True, exist_ok=True)
                            original_path.rename(new_path)
                    results["success"] += 1
                    results["new_paths"].append(str(new_path))
                    results["undo_operations"].append({"from": str(new_path), "to": str(original_path)})
                except Exception as e:
                    results["failed"] += 1
                    results["errors"].append(f"Error: {str(e)}")
                processed_items += 1
                if progress_callback:
                    progress_callback(processed_items, total_items)
            if add_placeholder and folder_name in placeholder_by_folder and not dry_run:
                placeholder_item = placeholder_by_folder[folder_name]
                try:
                    placeholder_source = Path(placeholder_item["original_path"])
                    if "destination_path" in placeholder_item:
                        placeholder_dest = Path(placeholder_item["destination_path"])
                    else:
                        target_dir = Path(placeholder_item.get("target_directory", placeholder_source.parent))
                        placeholder_dest = target_dir / placeholder_item["new_name"]
                    if placeholder_dest.exists():
                         counter = 1
                         base_name = placeholder_dest.stem
                         extension = placeholder_dest.suffix
                         while placeholder_dest.exists():
                             placeholder_new_name = f"{base_name}_{counter}{extension}"
                             placeholder_dest = placeholder_dest.parent / placeholder_new_name
                             counter += 1
                    placeholder_dest.parent.mkdir(parents=True, exist_ok=True)
                    if placeholder_source.exists():
                        shutil.copy2(placeholder_source, placeholder_dest)
                        results["success"] += 1
                        results["new_paths"].append(str(placeholder_dest))
                        results["placeholder_added"] = True
                        results["undo_operations"].append({"from": str(placeholder_dest), "to": None})
                    else:
                        results["failed"] += 1
                except Exception as e:
                    results["failed"] += 1
                    results["errors"].append(str(e))
                processed_items += 1
                if progress_callback:
                    progress_callback(processed_items, total_items)
        if delete_empty_folders and not dry_run:
            sorted_folders = sorted(list(original_folders), key=lambda x: len(x), reverse=True)
            for folder_path in sorted_folders:
                try:
                    p = Path(folder_path)
                    if p.exists() and p.is_dir():
                        if not any(p.iterdir()):
                            p.rmdir()
                            results["folders_deleted"] += 1
                            parent = p.parent
                            while parent and parent.exists() and parent.is_dir():
                                if parent == parent.parent: 
                                    break
                                if not any(parent.iterdir()):
                                    parent.rmdir()
                                    results["folders_deleted"] += 1
                                    parent = parent.parent
                                else:
                                    break
                except Exception:
                    pass
        return results

class Bridge(QObject):
    statusChanged = Signal(str)
    progressChanged = Signal(int, str)
    contextMenuFilesReceived = Signal('QVariant')
    quickActionCompleted = Signal(str, int)
    def __init__(self):
        super().__init__()
        self.organizer = FileOrganizer()
        self._last_incremental_value = "1"
        self._undo_stack = []
    lastIncrementalValueChanged = Signal()
    canUndoChanged = Signal()
    @Property(bool, notify=canUndoChanged)
    def canUndo(self):
        return len(self._undo_stack) > 0
    @Slot(result='QVariant')
    def undoLastOperation(self):
        """Undo the last rename operation"""
        if not self._undo_stack:
            return {"success": False, "message": "Nothing to undo"}
        ops = self._undo_stack.pop()
        self.canUndoChanged.emit()
        success_count = 0
        restored_paths = []
        for op in reversed(ops):
            src = Path(op["from"])
            dst = op["to"]
            try:
                if dst is None:
                    if src.exists():
                        src.unlink()
                        success_count += 1
                else:
                    dst_path = Path(dst)
                    if not dst_path.parent.exists():
                        dst_path.parent.mkdir(parents=True, exist_ok=True)
                    if src.exists() and not dst_path.exists():
                        src.rename(dst_path)
                        success_count += 1
                        restored_paths.append(str(dst_path))
            except Exception as e:
                print(f"Undo error for {src} -> {dst}: {e}")
        self.canUndoChanged.emit()
        return {
            "success": True, 
            "message": f"Undid {success_count} operations",
            "restored_paths": restored_paths
        }
    @Property(str, notify=lastIncrementalValueChanged)
    def lastIncrementalValue(self):
        return self._last_incremental_value
    @lastIncrementalValue.setter
    def lastIncrementalValue(self, value):
        if self._last_incremental_value != value:
            self._last_incremental_value = value
            self.lastIncrementalValueChanged.emit()
    @Slot(str, result=str)
    def incrementValue(self, current_value):
        """Increment a number or letter to the next value"""
        if not current_value:
            return "1"
        try:
            num = int(current_value)
            return str(num + 1)
        except ValueError:
            pass
        if len(current_value) == 1 and current_value.isalpha():
            char = current_value
            if char == 'Z':
                return 'A'
            elif char == 'z':
                return 'a'
            else:
                return chr(ord(char) + 1)
        if current_value[-1].isdigit():
            base = current_value[:-1]
            try:
                last_num = int(current_value[-1])
                if last_num == 9:
                    return current_value[:-1] + "10"
                return base + str(last_num + 1)
            except ValueError:
                pass
        return "1"
    @Slot(list, result=str)
    def determineContextMode(self, file_paths):
        """Determine if context should be organizer (folder) or renamer (files)"""
        if not file_paths:
            return "renamer"
        all_dirs = True
        for p in file_paths:
            try:
                path = Path(p)
                if not path.exists() or not path.is_dir():
                    all_dirs = False
                    break
            except Exception:
                all_dirs = False
                break
        if all_dirs and len(file_paths) > 0:
            return "organizer"
        return "renamer"

    @Slot(list)
    def receiveContextMenuFiles(self, file_paths):
        """Receive files from context menu and emit to QML"""
        self.contextMenuFilesReceived.emit(file_paths)
    @Slot(str, 'QVariant', 'QVariant', result='QVariant')
    def executeQuickAction(self, action, file_paths, params=None):
        """Execute a quick action on the provided files"""
        try:
            from pathlib import Path
            files = [Path(fp) for fp in file_paths if Path(fp).exists() and Path(fp).is_file()]
            if not files:
                return {"success": False, "error": "No valid files provided"}
            if params is None:
                params = {}
            success_count = 0
            if action == "number_123":
                undo_ops = []
                for i, file_path in enumerate(files, start=1):
                    new_name = f"{i}{file_path.suffix}"
                    new_path = file_path.parent / new_name
                    counter = 1
                    while new_path.exists() and new_path != file_path:
                        new_name = f"{i}_{counter}{file_path.suffix}"
                        new_path = file_path.parent / new_name
                        counter += 1
                    if new_path != file_path:
                        orig_path = str(file_path)
                        file_path.rename(new_path)
                        success_count += 1
                        undo_ops.append({"from": str(new_path), "to": orig_path})
                if undo_ops:
                    self._undo_stack.append(undo_ops)
                    self.canUndoChanged.emit()
            elif action == "custom_number":
                start = params.get("start", 1)
                padding = params.get("padding", 2)
                undo_ops = []
                for i, file_path in enumerate(files, start=start):
                    number_str = str(i).zfill(padding)
                    new_name = f"{number_str}{file_path.suffix}"
                    new_path = file_path.parent / new_name
                    counter = 1
                    while new_path.exists() and new_path != file_path:
                        new_name = f"{number_str}_{counter}{file_path.suffix}"
                        new_path = file_path.parent / new_name
                        counter += 1
                    if new_path != file_path:
                        orig_path = str(file_path)
                        file_path.rename(new_path)
                        success_count += 1
                        undo_ops.append({"from": str(new_path), "to": orig_path})
                if undo_ops:
                    self._undo_stack.append(undo_ops)
                    self.canUndoChanged.emit()
            elif action == "add_prefix":
                prefix = "File_"
                undo_ops = []
                for file_path in files:
                    new_name = f"{prefix}{file_path.name}"
                    new_path = file_path.parent / new_name
                    if new_path != file_path and not new_path.exists():
                        orig_path = str(file_path)
                        file_path.rename(new_path)
                        success_count += 1
                        undo_ops.append({"from": str(new_path), "to": orig_path})
                if undo_ops:
                    self._undo_stack.append(undo_ops)
                    self.canUndoChanged.emit()
            elif action == "custom_prefix":
                prefix = params.get("prefix", "")
                if not prefix:
                    return {"success": False, "error": "No prefix provided"}
                undo_ops = []
                for file_path in files:
                    new_name = f"{prefix}{file_path.name}"
                    new_path = file_path.parent / new_name
                    if new_path != file_path and not new_path.exists():
                        orig_path = str(file_path)
                        file_path.rename(new_path)
                        success_count += 1
                        undo_ops.append({"from": str(new_path), "to": orig_path})
                if undo_ops:
                    self._undo_stack.append(undo_ops)
                    self.canUndoChanged.emit()
            elif action == "add_suffix":
                suffix = "_renamed"
                undo_ops = []
                for file_path in files:
                    new_name = f"{file_path.stem}{suffix}{file_path.suffix}"
                    new_path = file_path.parent / new_name
                    if new_path != file_path and not new_path.exists():
                        orig_path = str(file_path)
                        file_path.rename(new_path)
                        success_count += 1
                        undo_ops.append({"from": str(new_path), "to": orig_path})
                if undo_ops:
                    self._undo_stack.append(undo_ops)
                    self.canUndoChanged.emit()
            elif action == "custom_suffix":
                suffix = params.get("suffix", "")
                if not suffix:
                    return {"success": False, "error": "No suffix provided"}
                undo_ops = []
                for file_path in files:
                    new_name = f"{file_path.stem}{suffix}{file_path.suffix}"
                    new_path = file_path.parent / new_name
                    if new_path != file_path and not new_path.exists():
                        orig_path = str(file_path)
                        file_path.rename(new_path)
                        success_count += 1
                        undo_ops.append({"from": str(new_path), "to": orig_path})
                if undo_ops:
                    self._undo_stack.append(undo_ops)
                    self.canUndoChanged.emit()
            elif action == "uppercase":
                undo_ops = []
                for file_path in files:
                    new_name = f"{file_path.stem.upper()}{file_path.suffix}"
                    new_path = file_path.parent / new_name
                    if new_path != file_path and not new_path.exists():
                        orig_path = str(file_path)
                        file_path.rename(new_path)
                        success_count += 1
                        undo_ops.append({"from": str(new_path), "to": orig_path})
                if undo_ops:
                    self._undo_stack.append(undo_ops)
                    self.canUndoChanged.emit()
            elif action == "lowercase":
                undo_ops = []
                for file_path in files:
                    new_name = f"{file_path.stem.lower()}{file_path.suffix}"
                    new_path = file_path.parent / new_name
                    if new_path != file_path and not new_path.exists():
                        orig_path = str(file_path)
                        file_path.rename(new_path)
                        success_count += 1
                        undo_ops.append({"from": str(new_path), "to": orig_path})
                if undo_ops:
                    self._undo_stack.append(undo_ops)
                    self.canUndoChanged.emit()
            elif action == "organize_folder":
                undo_ops = []
                for file_path in files:
                    folder_name = file_path.parent.name
                    import re
                    match = re.search(r'\d+', folder_name)
                    folder_num = match.group() if match else "1"
                    counter = 1
                    while True:
                        new_name = f"{folder_num}.{counter}{file_path.suffix}"
                        new_path = file_path.parent / new_name
                        if not new_path.exists():
                            orig_path = str(file_path)
                            file_path.rename(new_path)
                            success_count += 1
                            undo_ops.append({"from": str(new_path), "to": orig_path})
                            break
                        counter += 1
                if undo_ops:
                    self._undo_stack.append(undo_ops)
                    self.canUndoChanged.emit()
            return {
                "success": True,
                "count": success_count,
                "message": f"Successfully renamed {success_count} file(s)"
            }
        except Exception as e:
            return {"success": False, "error": str(e)}
        except Exception as e:
            return {"success": False, "error": str(e)}
    @Slot(str, result=str)
    def selectFolder(self, initial_dir=None):
        start_dir = self.organizer.get_valid_start_directory(initial_dir)
        folder = QFileDialog.getExistingDirectory(None, "Select Folder", start_dir)
        if folder:
            self.organizer.last_folder_path = folder
            return folder
        return ""
    @Slot(str, result=str)
    def selectRenamerPath(self, initial_dir=None):
        start_dir = self.organizer.get_valid_start_directory(initial_dir)
        files, _ = QFileDialog.getOpenFileNames(None, "Select Files", start_dir)
        if files:
            self.organizer.last_file_path = os.path.dirname(files[0])
            return "|".join(files)
        return ""

    @Slot(str, result=str)
    def selectFiles(self, initial_dir=None):
        start_dir = self.organizer.get_valid_start_directory(initial_dir)
        files, _ = QFileDialog.getOpenFileNames(None, "Select Files", start_dir)
        if files:
            self.organizer.last_file_path = os.path.dirname(files[0])
            return "|".join(files)
        return ""
    @Slot(str, result=int)
    def getFileCount(self, file_paths):
        return self.organizer.get_file_count(file_paths)
    @Slot(str, str, str, str, str, bool, bool, str, bool, result='QVariant')
    def generatePreview(self, folder_path, numbering_type, custom_prefix, custom_number, custom_suffix, 
                        include_subfolders, move_to_root, include_extensions, add_placeholder):
        try:
            include_exts = [ext.strip() for ext in include_extensions.split(",") if ext.strip()] if include_extensions else None
            preview = self.organizer.generate_folder_numbering(
                folder_path, numbering_type, custom_prefix, custom_number, custom_suffix,
                include_subfolders, include_exts, None, move_to_root, add_placeholder
            )
            return {"success": True, "data": preview}
        except Exception as e:
            return {"success": False, "error": str(e)}

    @Slot(str, str, int, int, str, str, bool, str, str, str, str, result='QVariant')
    def generateRenamerPreview(self, input_path, name_pattern, start_number, number_padding, renaming_type, 
                             decimal_first_number, add_placeholder, casing, date_option, date_format, new_extension):
        try:
            preview = self.organizer.generate_renamer_preview(
                input_path, name_pattern, start_number, number_padding, renaming_type, decimal_first_number, 
                add_placeholder, casing, date_option, date_format, new_extension
            )
            return {"success": True, "data": preview}
        except Exception as e:
            return {"success": False, "error": str(e)}

    @Slot('QVariant', bool, bool, bool, result='QVariant')
    def executeOrganize(self, preview_data, dry_run=False, add_placeholder=False, delete_empty_folders=False):
        data_list = preview_data
        def callback(processed, total):
            self.progressChanged.emit(int(processed / total * 100), f"Processed {processed}/{total}")
        try:
            result = self.organizer.execute_organization(data_list, dry_run, callback, add_placeholder, delete_empty_folders)
            if not dry_run and result["success"] > 0:
                self._undo_stack.append(result["undo_operations"])
                self.canUndoChanged.emit()
            return result
        except Exception as e:
            return {"success": 0, "failed": 1, "errors": [str(e)]}

    @Slot('QVariant', bool, bool, result='QVariant')
    def executeRename(self, preview_data, dry_run=False, add_placeholder=False):
        """Alias for executeOrganize since the logic is identical"""
        return self.executeOrganize(preview_data, dry_run, add_placeholder)

    @Slot(str, result=bool)
    def isDirectory(self, path):
        """Check if path is a directory"""
        try:
            return Path(path).is_dir()
        except:
            return False



# RootLine Nomen v1.0

A professional file organization and batch renaming tool with intelligent numbering schemes. Features folder consolidation, pattern-based renaming, real-time preview, and Windows Explorer integration. Modern dark-themed interface for managing large file collections efficiently.

## Overview

RootLine Nomen helps you organize and rename files in bulk. Whether you're managing photo collections, document archives, or project files, the application provides two powerful modes:

- **Folder Organizer**: Consolidate files from multiple folders into a single location with intelligent numbering
- **File Renamer**: Apply custom naming patterns to individual files or entire directories

Both modes include comprehensive preview systems so you can verify changes before executing them.

## Features

### Folder Organizer
- **Auto-detect numbering**: Automatically extracts numbers from folder names (e.g., "Chapter 1" → files become "1.1", "1.2")
- **Custom patterns**: Define your own prefix, number, and suffix scheme
- **Original name preservation**: Keep folder names with added sequential numbering
- **Flexible scanning**: Choose root folder only or recursive subfolder scanning
- **File type filtering**: Include or exclude specific file extensions

### File Renamer
- **Pattern-based renaming**: Use `{n}` placeholder for sequential numbering
- **Flexible positioning**: Place numbers anywhere in the pattern (prefix, middle, suffix)
- **Digit padding**: Control zero-padding for consistent sorting (e.g., 001, 002, 003)
- **Batch processing**: Rename multiple files at once

### User Interface
- **Real-time preview**: See exactly what changes will be made before executing
- **Modern dark theme**: Clean, professional interface designed for extended use
- **Windows context menu**: Right-click any file/folder to launch RootLine Nomen directly
- **Single instance**: Prevents multiple instances, routing all launches to the running application

## Installation

### Prerequisites
- Python 3.7+
- Windows 10 or later

### Setup

1. Install dependencies:
   ```bash
   pip install -r requirements.txt
   ```

2. Run the application:
   ```bash
   python main.py
   ```

### Context Menu Integration

The Windows Explorer context menu integration requires the application to be built as a standalone executable. To enable context menu integration:

1. Build the executable using `build.bat` (see Building Executable section)
2. Run the built executable once to register the context menu entry
3. Right-click any file or folder in Windows Explorer
4. Select "RootLine Nomen" from the context menu

**Note**: Context menu registration requires administrator privileges on some systems. If registration fails, run the executable as administrator.

### Command Line Usage

The application supports passing files/folders via command line arguments:

```bash
python main.py file1.txt file2.jpg folder/
```

Or using the `--files` flag with pipe-separated paths:

```bash
python main.py --files "path1|path2|path3"
```

### Headless Mode

The application supports headless operation through Qt's platform plugin. Set the `QT_QPA_PLATFORM` environment variable:

```bash
set QT_QPA_PLATFORM=offscreen
python main.py
```

This allows the application to run without a visible window, useful for automated or server environments.

## Usage

### Folder Organizer

1. Select a source folder
2. Choose numbering method:
   - **Auto-detect**: Extracts numbers from folder names (e.g., "Chapter 1" → files become "1.1", "1.2")
   - **Custom**: Define prefix, number, and suffix
   - **Original**: Keep folder name with added numbering
3. Configure scanning (root only or recursive)
4. Set file type filters (optional)
5. Generate preview and execute

### File Renamer

1. Select files or folder
2. Enter naming pattern using `{n}` for numbering (e.g., `photo_{n}`)
3. Set start number and digit padding
4. Generate preview and execute

## Building Executable

To create a standalone executable:

1. Install Nuitka:
   ```bash
   pip install nuitka
   ```

2. Run build script:
   ```bash
   build.bat
   ```

This creates `dist/RootLineNomen.dist/` with the executable and all dependencies.

## Project Structure

```
RootLine Nomen/
├── main.py                    # Application entry point
├── requirements.txt           # Python dependencies
├── build.bat                  # Nuitka build script
├── context_menu_handler.vbs  # Context menu integration
├── README.md
├── .gitignore
├── icon.ico
├── placeholder.png
└── data/
    ├── qml/                  # QML UI files
    │   ├── Main.qml
    │   ├── Theme.qml
    │   ├── Settings.qml
    │   ├── components/
    │   └── pages/
    └── backend/              # Python backend
        ├── bridge.py
        └── context_menu.py
```

## Requirements

- Python 3.7+
- PySide6>=6.0.0

## License

Creative Commons Attribution-NonCommercial 4.0 International License (CC BY-NC 4.0)

To view a copy of this license, visit: https://creativecommons.org/licenses/by-nc/4.0/

@echo off
echo Building RootLine Nomen with Nuitka...
echo.

python -m nuitka ^
    --standalone ^
    --enable-plugin=pyside6 ^
    --windows-console-mode=disable ^
    --include-qt-plugins=qml ^
    --output-dir=dist ^
    --output-filename=RootLineNomen.exe ^
    --include-data-dir=data=data ^
    --include-data-files=icon.ico=icon.ico ^
    --include-data-files=placeholder.png=placeholder.png ^
    --include-data-files=context_menu_handler.vbs=context_menu_handler.vbs ^
    --follow-imports ^
    --include-package=data ^
    main.py

if %ERRORLEVEL% EQU 0 (
    echo.
    echo Build successful! Executable created in dist/RootLineNomen.dist/
) else (
    echo.
    echo Build failed. Please check the error messages above.
)

pause

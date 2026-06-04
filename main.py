import sys
import os
import argparse
import time
from pathlib import Path
from PySide6.QtGui import QIcon
from PySide6.QtWidgets import QApplication, QFileDialog, QSystemTrayIcon, QMenu, QMessageBox
from PySide6.QtQml import QQmlApplicationEngine, qmlRegisterSingletonType
from PySide6.QtCore import QObject, Slot, Signal, Property, QUrl, QTimer, Qt
from PySide6.QtNetwork import QLocalServer, QLocalSocket

# Add current directory to path so we can import backend modules
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from data.backend.bridge import Bridge
from data.backend.context_menu import ContextMenuManager



def resolve_path(relative_path):
    """
    Resolve absolute path to resource, works for dev and for PyInstaller
    (both one-file and one-dir modes).
    """
    # Check if running as PyInstaller bundle
    if getattr(sys, 'frozen', False):
        # PyInstaller stores temp files in _MEIPASS
        if hasattr(sys, '_MEIPASS'):
            path = os.path.join(sys._MEIPASS, relative_path)
            if os.path.exists(path):
                return path
        # Fallback: check next to executable
        exe_path = os.path.dirname(sys.executable)
        path = os.path.join(exe_path, relative_path)
        if os.path.exists(path):
            return path
    # Development mode: use path relative to script
    base_path = os.path.dirname(os.path.abspath(__file__))
    path = os.path.join(base_path, relative_path)
    return path


class SingleInstanceApp(QObject):
    """Handles single instance detection and IPC"""
    filesReceived = Signal(list)
    def __init__(self, server_name="RootLineNomenApp"):
        super().__init__()
        self.server_name = server_name
        self.server = None
        self.is_primary = False
        self.pending_files = []
        self.batch_timer = QTimer()
        self.batch_timer.setSingleShot(True)
        self.batch_timer.setInterval(500)
        self.batch_timer.timeout.connect(self._emit_batched_files)
    def try_start_primary(self):
        """Try to become primary instance. Returns True if successful."""
        socket = QLocalSocket()
        socket.connectToServer(self.server_name)
        # If server exists, we're a secondary instance
        if socket.waitForConnected(500):
            socket.disconnectFromServer()
            return False
        self.server = QLocalServer()
        QLocalServer.removeServer(self.server_name)
        if self.server.listen(self.server_name):
            self.server.newConnection.connect(self._handle_connection)
            self.is_primary = True
            return True
        return False
    def send_to_primary(self, file_paths):
        """Send file paths to primary instance"""
        socket = QLocalSocket()
        socket.connectToServer(self.server_name)
        if socket.waitForConnected(1000):
        # Join paths with pipe separator for transmission
            message = "|".join(file_paths)
            socket.write(message.encode('utf-8'))
            socket.waitForBytesWritten(1000)
            socket.disconnectFromServer()
            return True
        return False
    def _handle_connection(self):
        """Handle incoming connection from secondary instance"""
        client = self.server.nextPendingConnection()
        if client:
            client.waitForReadyRead(1000)
            data = client.readAll().data().decode('utf-8')
            if data:
                file_paths = data.split("|")
                self._add_files_to_batch(file_paths)
            client.disconnectFromServer()
            client.deleteLater()
    def _add_files_to_batch(self, file_paths):
        """Add files to pending batch and restart timer"""
        # Add to pending batch and restart timer
        self.pending_files.extend(file_paths)
        self.batch_timer.start()
    def _emit_batched_files(self):
        """Emit all batched files"""
        if self.pending_files:
            self.filesReceived.emit(self.pending_files[:])
            self.pending_files.clear()
    def cleanup(self):
        """Cleanup server"""
        if self.server:
            self.server.close()
            QLocalServer.removeServer(self.server_name)


class TrayIconManager(QObject):
    """Manages system tray icon and background operation"""
    showWindowRequested = Signal()
    def __init__(self, app, icon_path=None):
        super().__init__()
        self.app = app
        self.tray_icon = None
        if QSystemTrayIcon.isSystemTrayAvailable():
            self.tray_icon = QSystemTrayIcon()
            if icon_path and Path(icon_path).exists():
                self.tray_icon.setIcon(QIcon(str(icon_path)))
            else:
                self.tray_icon.setIcon(app.windowIcon())
            tray_menu = QMenu()
            show_action = tray_menu.addAction("Show Window")
            show_action.triggered.connect(self.showWindowRequested.emit)
            tray_menu.addSeparator()
            exit_action = tray_menu.addAction("Exit")
            exit_action.triggered.connect(self.exit_app)
            self.tray_icon.setContextMenu(tray_menu)
            self.tray_icon.activated.connect(self._on_tray_activated)
            self.tray_icon.show()
            self.tray_icon.setToolTip("RootLine Nomen - Running in background")
    def _on_tray_activated(self, reason):
        """Handle tray icon activation"""
        if reason == QSystemTrayIcon.ActivationReason.DoubleClick:
            self.showWindowRequested.emit()
    @Slot(str, str)
    def show_message(self, title, message):
        """Show tray notification"""
        if self.tray_icon:
            self.tray_icon.showMessage(title, message, QSystemTrayIcon.MessageIcon.Information, 2000)
    def exit_app(self):
        """Exit the application completely"""
        if self.tray_icon:
            self.tray_icon.hide()
        self.app.quit()


def parse_arguments():
    """Parse command line arguments.
    Supported usage:
      app.exe file1 file2 folder/
      app.exe --files "path1|path2"
      app.exe --context-menu "path"
    """
    parser = argparse.ArgumentParser(description='RootLine Nomen Application')
    parser.add_argument('files', nargs='*',
                       help='Files or folders to process (positional)')
    parser.add_argument('--files', dest='files_flag',
                       help='Pipe-separated list of files/folders to process')
    parser.add_argument('--context-menu', dest='file_path',
                       help='Single file path from context menu (legacy)')
    args, unknown = parser.parse_known_args()
    return args


def get_cli_paths(args):
    """Resolve all CLI-supplied paths into a single cleaned list."""
    paths = []

    for p in (args.files or []):
        p = p.strip().strip('"').strip("'")
        if p:
            paths.append(os.path.abspath(p))

    if args.files_flag:
        for p in args.files_flag.split('|'):
            p = p.strip().strip('"').strip("'")
            if p:
                paths.append(os.path.abspath(p))

    if args.file_path:
        p = args.file_path.strip().strip('"').strip("'")
        if p:
            paths.append(os.path.abspath(p))

    seen = set()
    result = []
    for p in paths:
        if p not in seen:
            seen.add(p)
            result.append(p)
    return result


def main():
    args = parse_arguments()
    cli_paths = get_cli_paths(args)
    is_context_menu = len(cli_paths) > 0
    app = QApplication(sys.argv)
    app.setOrganizationName("RootLineNomen")
    app.setOrganizationDomain("rootline.dev")
    app.setApplicationName("RootLine Nomen")
    # Keep running in background when window closes
    app.setQuitOnLastWindowClosed(False)

    icon_path = Path(resolve_path("icon.ico"))
    if icon_path.exists():
        app.setWindowIcon(QIcon(str(icon_path)))
    # Only allow one instance of the app
    single_instance = SingleInstanceApp()
    # If launched with files (e.g., from context menu)
    if cli_paths:
        if not single_instance.try_start_primary():
            success = single_instance.send_to_primary(cli_paths)
            return 0
        # We're the primary instance, process files after UI loads
        QTimer.singleShot(100, lambda: single_instance.filesReceived.emit(cli_paths))
    else:
        if not single_instance.try_start_primary():
            return 0
    theme_path = resolve_path(os.path.join("data", "qml", "Theme.qml"))
    if not os.path.exists(theme_path):
        QMessageBox.critical(None, "Error", f"Missing resource file:\n{theme_path}\n\nPlease ensure 'data' folder is included.")
        sys.exit(1)
    # Register Theme as singleton for QML access
    qmlRegisterSingletonType(QUrl.fromLocalFile(theme_path), "Theme", 1, 0, "Theme")
    settings_path = resolve_path(os.path.join("data", "qml", "Settings.qml"))
    if not os.path.exists(settings_path):
        QMessageBox.critical(None, "Error", f"Missing resource file:\n{settings_path}\n\nPlease ensure 'data' folder is included.")
        sys.exit(1)
    # Register Settings as singleton for QML access
    qmlRegisterSingletonType(QUrl.fromLocalFile(settings_path), "Settings", 1, 0, "Settings")

    bridge = Bridge()
    context_menu = ContextMenuManager()
    # Register Windows Explorer context menu integration
    context_menu.register()
    tray_manager = TrayIconManager(app, str(icon_path) if icon_path.exists() else None)
    def cleanup():
        context_menu.unregister()
        single_instance.cleanup()
    # Ensure cleanup runs when app quits
    app.aboutToQuit.connect(cleanup)
    # Track the standalone modal window for context menu launches
    active_modal = {"engine": None, "window": None}
    def on_modal_closed():
        """Called when modal window is closed"""
        def cleanup_refs():
            active_modal["engine"] = None
            active_modal["window"] = None
        # Delay cleanup to let signal handlers finish
        QTimer.singleShot(100, cleanup_refs)
    def show_standalone_modal(files):
        """Show standalone modal for context menu files"""
        # Reuse existing modal if it's still valid
        if active_modal["window"] is not None and active_modal["engine"] is not None:
            try:
                active_modal["window"].show()
                # Force window to front
                active_modal["window"].setFlag(Qt.WindowStaysOnTopHint, True)
                active_modal["window"].show()
                # Reset stay-on-top flag
                active_modal["window"].setFlag(Qt.WindowStaysOnTopHint, False)
                active_modal["window"].show()
                active_modal["window"].raise_()
                active_modal["window"].requestActivate()
                QTimer.singleShot(100, lambda: bridge.receiveContextMenuFiles(files))
                return
            except:
                # Window might be invalid, create new one
                active_modal["engine"] = None
                active_modal["window"] = None
        # Create new modal window
        modal_engine = QQmlApplicationEngine()
        modal_engine.rootContext().setContextProperty("bridge", bridge)
        modal_file = resolve_path(os.path.join("data", "qml", "StandaloneModal.qml"))
        modal_engine.load(QUrl.fromLocalFile(str(modal_file)))
        if modal_engine.rootObjects():
            modal_window = modal_engine.rootObjects()[0]
            # Track when modal closes for cleanup
            modal_window.windowClosed.connect(on_modal_closed)
            modal_window.show()
            modal_window.setFlag(Qt.WindowStaysOnTopHint, True)
            modal_window.show()
            modal_window.setFlag(Qt.WindowStaysOnTopHint, False)
            modal_window.show()
            modal_window.raise_()
            modal_window.requestActivate()
            # Keep references to prevent garbage collection
            active_modal["engine"] = modal_engine
            active_modal["window"] = modal_window
            QTimer.singleShot(100, lambda: bridge.receiveContextMenuFiles(files))
    # Main application window (not shown in context menu mode)
    main_engine = None

    def handle_files_received(files):
        """Handle received files: route to main window if active, else modal"""
        # If main window is open, route files there
        if main_engine and main_engine.rootObjects():
            main_window = main_engine.rootObjects()[0]
            if main_window.isVisible():
                main_window.show()
                main_window.setFlag(Qt.WindowStaysOnTopHint, True)
                main_window.show()
                main_window.setFlag(Qt.WindowStaysOnTopHint, False)
                main_window.show()
                main_window.raise_()
                main_window.requestActivate()
                bridge.receiveContextMenuFiles(files)
                return
        # Otherwise show standalone modal
        show_standalone_modal(files)

    # Connect single instance signal to file handler
    single_instance.filesReceived.connect(handle_files_received)
    # Normal launch: show main window
    if not is_context_menu:
        main_engine = QQmlApplicationEngine()
        main_engine.rootContext().setContextProperty("bridge", bridge)
        main_engine.rootContext().setContextProperty("trayManager", tray_manager)
        # Handler to bring window to front from tray
        def show_window():
            if main_engine.rootObjects():
                window = main_engine.rootObjects()[0]
                window.show()
                window.setFlag(Qt.WindowStaysOnTopHint, True)
                window.show()
                window.setFlag(Qt.WindowStaysOnTopHint, False)
                window.show()
                window.raise_()
                window.requestActivate()
        # Connect tray icon to show window
        tray_manager.showWindowRequested.connect(show_window)
        qml_file = resolve_path(os.path.join("data", "qml", "Main.qml"))
        if not os.path.exists(qml_file):
            QMessageBox.critical(None, "Error", f"Missing resource file:\n{qml_file}\n\nPlease ensure 'data' folder is included.")
            sys.exit(1)
        main_engine.load(QUrl.fromLocalFile(str(qml_file)))
        # Failed to load QML, exit
        if not main_engine.rootObjects():
            cleanup()
            sys.exit(-1)
    exit_code = app.exec()
    cleanup()
    sys.exit(exit_code)


if __name__ == "__main__":
    main()



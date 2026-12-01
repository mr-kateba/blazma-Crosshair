// Contract shared between the Nakhla Crosshair overlay and its settings UI.
// Both sides must agree on these values; keep them in sync with
// ui/Services/OverlayService.cs.

#pragma once

// Window class of the overlay. The UI locates the running overlay with
// FindWindowW(NAKHLA_WINDOW_CLASS, nullptr).
#define NAKHLA_WINDOW_CLASS L"NakhlaCrosshairOverlay"

// Registered window message used to drive the overlay from the UI.
// RegisterWindowMessageW returns the same id in every process for this string.
#define NAKHLA_COMMAND_MESSAGE L"Nakhla.Crosshair.Command"

// Only one overlay may run at a time.
#define NAKHLA_MUTEX L"Local\\NakhlaCrosshairOverlaySingleInstance"

// Folder under %APPDATA% holding settings when no portable config.ini exists.
#define NAKHLA_APPDATA_FOLDER L"Nakhla Crosshair"

// The contract shipped by Blazma Crosshair 1.0. Used once at start-up to close an
// old overlay that is still running and to copy its settings over.
#define LEGACY_WINDOW_CLASS    L"BlazmaOverlay"
#define LEGACY_COMMAND_MESSAGE L"Blazma.Command"
#define LEGACY_APPDATA_FOLDER  L"Blazma"
#define LEGACY_INSTALL_FOLDER  L"Programs\\Blazma Crosshair"  // under %LOCALAPPDATA%

// Sent as wParam of NAKHLA_COMMAND_MESSAGE (the legacy overlay uses the same ids).
enum NakhlaCommand {
    NAKHLA_CMD_RELOAD = 0,  // re-read config.ini and repaint
    NAKHLA_CMD_SHOW   = 1,
    NAKHLA_CMD_HIDE   = 2,
    NAKHLA_CMD_TOGGLE = 3,
    NAKHLA_CMD_EXIT   = 4
};

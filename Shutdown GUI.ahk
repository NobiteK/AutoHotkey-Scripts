/*
    Controls:
    Enter - Schedule shutdown
    Esc - Close
*/

#NoEnv
#SingleInstance Force
SendMode Input
SetWorkingDir %A_ScriptDir%

hDlgGui := 0
InitDarkModeApp()

Menu, Tray, NoStandard
Menu, Tray, Add, Open Shutdown Timer, ShowTimer
Menu, Tray, Icon, Open Shutdown Timer, %A_WinDir%\System32\shell32.dll, 4
Menu, Tray, Add, Cancel Shutdown, AbortShutdownTray
Menu, Tray, Icon, Cancel Shutdown, %A_WinDir%\System32\shell32.dll, 132
Menu, Tray, Add
Menu, Tray, Add, Exit, ExitScript
Menu, Tray, Icon, Exit, %A_WinDir%\System32\shell32.dll, 28
Menu, Tray, Tip, Shutdown Timer
Menu, Tray, Icon, %A_WinDir%\System32\timedate.cpl, 0
Menu, Tray, Default, Open Shutdown Timer

Gui, +HwndhMainGui -MinimizeBox -MaximizeBox +AlwaysOnTop
Gui, Color, 0x1E1E1E, 0x141414
Gui, Margin, 14, 14
Gui, Font, cE0E0E0 s10, Segoe UI

Gui, Add, Text, x14 y14 w232 Center cE0E0E0, Set shutdown time (seconds):

dpiScale := A_ScreenDPI / 96
hEditBmp := CreateRoundedBoxBitmap(Round(232 * dpiScale), Round(26 * dpiScale), 0xFF1E1E1E, 0xFF141414, 0xFF666666, 4 * dpiScale)
Gui, Add, Picture, x14 y38 w232 h26 +0x04000000, % "HBITMAP:" hEditBmp
Gui, Add, Edit, vShutdownTime x20 y42 w220 h18 cE0E0E0 -E0x200 -Border +Number hwndhEdit
SendMessage, 0x1501, 1, "Enter seconds...",, ahk_id %hEdit%

Gui, Add, Button, x14  y74  w112 h24 hwndhBtnP1 gSetPreset, ◷ 1h (3600s)
Gui, Add, Button, x134 y74  w112 h24 hwndhBtnP2 gSetPreset, ◷ 2h (7200s)
Gui, Add, Button, x14  y104 w112 h24 hwndhBtnP3 gSetPreset, ◷ 3h (10800s)
Gui, Add, Button, x134 y104 w112 h24 hwndhBtnP4 gSetPreset, ◷ 5h (18000s)

Gui, Add, Button, x14  y140 w112 h28 +Default hwndhBtnOk gSetShutdown, ✓ Schedule
Gui, Add, Button, x134 y140 w112 h28 hwndhBtnAbort gAbortShutdown, × Abort

Gui, Font, c808080 s8, Segoe UI
Gui, Add, Text, x14 y176 w232 h14 Right c808080, Made by NobiteK

ApplyDarkMode(hMainGui, [hEdit, hBtnP1, hBtnP2, hBtnP3, hBtnP4, hBtnOk, hBtnAbort])
Gui, Show, w260 h196 Center, Shutdown Timer
return

SetPreset:
    if (RegExMatch(A_GuiControl, "\d+(?=s\))", presetSec)) {
        GuiControl,, ShutdownTime, %presetSec%
        GuiControl, Focus, ShutdownTime
    }
return

ShowTimer:
    Gui, Show, w260 h196 Center, Shutdown Timer
return

AbortShutdownTray:
    Gosub, AbortShutdown
return

SetShutdown:
    Gui, Submit, NoHide
    if (ShutdownTime = "") {
        ShowDialog("Error", "You must enter time in seconds!", 32515, 0x30)
        return
    }
    RunWait, shutdown -s -t %ShutdownTime%, , Hide UseErrorLevel
    if (ErrorLevel != 0)
        ShowDialog("Error", "Could not schedule shutdown (already scheduled or invalid time).", 32515, 0x30)
    else
        ShowDialog("Set Successfully", "Computer will shutdown in " ShutdownTime " seconds.", 32516, 0x40)
return

AbortShutdown:
    RunWait, shutdown -a, , Hide UseErrorLevel
    if (ErrorLevel != 0)
        ShowDialog("Error", "No scheduled shutdown found!", 32515, 0x30)
    else
        ShowDialog("Cancelled", "Scheduled shutdown has been cancelled.", 32516, 0x40)
return

GuiClose:
GuiEscape:
    ExitApp
return

ExitScript:
    ExitApp
return

InitDarkModeApp() {
    if (hUx := DllCall("LoadLibrary", "Str", "uxtheme.dll", "Ptr")) {
        if (fn := DllCall("GetProcAddress", "Ptr", hUx, "Ptr", 135, "Ptr"))
            DllCall(fn, "Int", 2)
        if (fn := DllCall("GetProcAddress", "Ptr", hUx, "Ptr", 136, "Ptr"))
            DllCall(fn)
    }
}

EnableDarkWindowFrame(hGui) {
    if (hUx := DllCall("GetModuleHandle", "Str", "uxtheme.dll", "Ptr")) {
        if (fn := DllCall("GetProcAddress", "Ptr", hUx, "Ptr", 133, "Ptr"))
            DllCall(fn, "Ptr", hGui, "Int", 1)
    }
    if (DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", hGui, "Int", 20, "Int*", 1, "Int", 4) != 0)
        DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", hGui, "Int", 19, "Int*", 1, "Int", 4)
}

ApplyDarkMode(hGui, explorerHwnds) {
    EnableDarkWindowFrame(hGui)
    for _, hwnd in explorerHwnds
        DllCall("uxtheme\SetWindowTheme", "Ptr", hwnd, "WStr", "DarkMode_Explorer", "Ptr", 0)
    OnMessage(0x0135, "OnCtlColorBtn")
}

OnCtlColorBtn(wParam, lParam, msg, hwnd) {
    global hMainGui, hDlgGui
    static darkBrush := DllCall("gdi32\CreateSolidBrush", "UInt", 0x1E1E1E, "Ptr")
    if (hwnd = hMainGui || (hDlgGui && hwnd = hDlgGui))
        return darkBrush
}

CreateRoundedBoxBitmap(w, h, bgARGB, fillARGB, borderARGB, radius) {
    hGdip := DllCall("LoadLibrary", "Str", "gdiplus.dll", "Ptr")
    VarSetCapacity(si, 24, 0)
    NumPut(1, si, 0, "UInt")
    DllCall("gdiplus\GdiplusStartup", "Ptr*", pToken, "Ptr", &si, "Ptr", 0)

    DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", w, "Int", h, "Int", 0, "Int", 0x26200A, "Ptr", 0, "Ptr*", pBitmap)
    DllCall("gdiplus\GdipGetImageGraphicsContext", "Ptr", pBitmap, "Ptr*", pGraphics)
    DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", pGraphics, "Int", 4)
    DllCall("gdiplus\GdipGraphicsClear", "Ptr", pGraphics, "UInt", bgARGB)

    x := 0.5, y := 0.5, rw := w - 1.0, rh := h - 1.0, d := radius * 2.0
    DllCall("gdiplus\GdipCreatePath", "Int", 0, "Ptr*", pPath)
    DllCall("gdiplus\GdipAddPathArc", "Ptr", pPath, "Float", x, "Float", y, "Float", d, "Float", d, "Float", 180.0, "Float", 90.0)
    DllCall("gdiplus\GdipAddPathArc", "Ptr", pPath, "Float", x + rw - d, "Float", y, "Float", d, "Float", d, "Float", 270.0, "Float", 90.0)
    DllCall("gdiplus\GdipAddPathArc", "Ptr", pPath, "Float", x + rw - d, "Float", y + rh - d, "Float", d, "Float", d, "Float", 0.0, "Float", 90.0)
    DllCall("gdiplus\GdipAddPathArc", "Ptr", pPath, "Float", x, "Float", y + rh - d, "Float", d, "Float", d, "Float", 90.0, "Float", 90.0)
    DllCall("gdiplus\GdipClosePathFigure", "Ptr", pPath)

    DllCall("gdiplus\GdipCreateSolidFill", "UInt", fillARGB, "Ptr*", pBrush)
    DllCall("gdiplus\GdipFillPath", "Ptr", pGraphics, "Ptr", pBrush, "Ptr", pPath)
    DllCall("gdiplus\GdipCreatePen1", "UInt", borderARGB, "Float", 1.0, "Int", 2, "Ptr*", pPen)
    DllCall("gdiplus\GdipDrawPath", "Ptr", pGraphics, "Ptr", pPen, "Ptr", pPath)

    DllCall("gdiplus\GdipCreateHBITMAPFromBitmap", "Ptr", pBitmap, "Ptr*", hBmp, "UInt", bgARGB)

    DllCall("gdiplus\GdipDeletePen", "Ptr", pPen)
    DllCall("gdiplus\GdipDeleteBrush", "Ptr", pBrush)
    DllCall("gdiplus\GdipDeletePath", "Ptr", pPath)
    DllCall("gdiplus\GdipDisposeImage", "Ptr", pBitmap)
    DllCall("gdiplus\GdipDeleteGraphics", "Ptr", pGraphics)
    DllCall("gdiplus\GdiplusShutdown", "Ptr", pToken)
    if (hGdip)
        DllCall("FreeLibrary", "Ptr", hGdip)
    return hBmp
}

ShowDialog(title, msg, iconId, beepType) {
    global hMainGui, hDlgGui
    if (hDlgGui) {
        Gui, MsgDlg:Destroy
        hDlgGui := 0
    }

    Gui, 1:+Disabled
    Gui, MsgDlg:New, +HwndhDlgGui -MinimizeBox -MaximizeBox +AlwaysOnTop +Owner%hMainGui%, %title%
    Gui, MsgDlg:Color, 0x1E1E1E
    Gui, MsgDlg:Margin, 18, 16
    Gui, MsgDlg:Font, cE0E0E0 s10, Segoe UI

    hIcon := DllCall("user32\LoadIcon", "Ptr", 0, "Ptr", iconId, "Ptr")
    Gui, MsgDlg:Add, Picture, x18 y18 w32 h32, % "HICON:" hIcon
    Gui, MsgDlg:Add, Text, x62 y18 w270 cE0E0E0, %msg%
    Gui, MsgDlg:Add, Button, x252 y+18 w80 h26 +Default hwndhDlgOk gMsgDlgClose, OK

    EnableDarkWindowFrame(hDlgGui)
    DllCall("uxtheme\SetWindowTheme", "Ptr", hDlgOk, "WStr", "DarkMode_Explorer", "Ptr", 0)

    Gui, MsgDlg:Show, Hide
    prevDHW := A_DetectHiddenWindows
    DetectHiddenWindows, On
    WinGetPos,,, ww, wh, ahk_id %hDlgGui%
    DetectHiddenWindows, %prevDHW%

    hMon := DllCall("user32\MonitorFromWindow", "Ptr", hMainGui, "UInt", 2, "Ptr")
    VarSetCapacity(mi, 40, 0)
    NumPut(40, mi, 0, "UInt")
    if (hMon && DllCall("user32\GetMonitorInfo", "Ptr", hMon, "Ptr", &mi)) {
        mLeft   := NumGet(mi, 20, "Int")
        mTop    := NumGet(mi, 24, "Int")
        mRight  := NumGet(mi, 28, "Int")
        mBottom := NumGet(mi, 32, "Int")
        wx := Round((mLeft + (mRight - mLeft - ww) // 2) * 96 / A_ScreenDPI)
        wy := Round((mTop + (mBottom - mTop - wh) // 2) * 96 / A_ScreenDPI)
        Gui, MsgDlg:Show, x%wx% y%wy%
    } else {
        Gui, MsgDlg:Show, Center
    }

    DllCall("user32\MessageBeep", "UInt", beepType)
    Gui, 1:Default
    WinWaitClose, ahk_id %hDlgGui%
}

MsgDlgClose:
MsgDlgGuiClose:
MsgDlgGuiEscape:
    Gui, 1:-Disabled
    Gui, MsgDlg:Destroy
    hDlgGui := 0
    if (DllCall("user32\IsWindowVisible", "Ptr", hMainGui))
        WinActivate, ahk_id %hMainGui%
return

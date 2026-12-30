/*
    Controls:
    Selected toggle key or F1 - Toggle ON/OFF
    End - Close Script
*/

#SingleInstance Force
#NoEnv
SetWorkingDir %A_ScriptDir%
DllCall("timeBeginPeriod", UInt, 1)

TEXT_TO_PASTE := ""
INTERVAL      := ""
PRESS_ENTER   := false
hotkeyToggle  := "="

enabled := false
hDlgGui := 0

InitDarkModeApp()
Menu, Tray, NoStandard
Menu, Tray, Add, Toggle, ToggleScript
Menu, Tray, Icon, Toggle, %A_WinDir%\System32\shell32.dll, 132
Menu, Tray, Add
Menu, Tray, Add, Exit, ExitScript
Menu, Tray, Icon, Exit, %A_WinDir%\System32\shell32.dll, 28
Menu, Tray, Tip, AutoMessage [OFF]
Menu, Tray, Icon, %A_WinDir%\System32\main.cpl, 6
Menu, Tray, Default, Toggle

margin := 40
gap    := 10

Gui, Margin, %margin%, %margin%
Gui, Color, 0x1E1E1E, 0x141414
Gui, Font, cE0E0E0 s10, Segoe UI
Gui, +HwndhMainGui +AlwaysOnTop +MinimizeBox -MaximizeBox +OwnDialogs

yPos := margin
dpiScale := A_ScreenDPI / 96

Gui, Add, Text, cE0E0E0 x%margin% y%yPos%, Text:
yPos += 24
hTextBmp := CreateRoundedBoxBitmap(Round(200 * dpiScale), Round(24 * dpiScale), 0xFF1E1E1E, 0xFF141414, 0xFF666666, 4 * dpiScale)
Gui, Add, Picture, x%margin% y%yPos% w200 h24 +0x04000000, % "HBITMAP:" hTextBmp
editX := margin + 5
editY := yPos + 3
Gui, Add, Edit, vTextInput w190 h18 cE0E0E0 -E0x200 -Border x%editX% y%editY% hwndhTextEdit
yPos += gap + 24

Gui, Add, Text, cE0E0E0 x%margin% y%yPos%, Interval (ms):
yPos += 24
hIntBmp := CreateRoundedBoxBitmap(Round(200 * dpiScale), Round(24 * dpiScale), 0xFF1E1E1E, 0xFF141414, 0xFF666666, 4 * dpiScale)
Gui, Add, Picture, x%margin% y%yPos% w200 h24 +0x04000000, % "HBITMAP:" hIntBmp
editY := yPos + 3
Gui, Add, Edit, vIntervalInput w190 h18 cE0E0E0 -E0x200 -Border Number x%editX% y%editY% hwndhEdit
SendMessage, 0x1501, 1, "Minimum: 1 ms",, ahk_id %hEdit%
yPos += gap + 24

Gui, Add, Text, cE0E0E0 x%margin% y%yPos%, Toggle key:
Gui, Add, Text, vToggleIndicator c00AAFF x115 y%yPos% Hidden, [CHOOSE TOGGLE KEY]
yPos += 24
Gui, Add, Button, vHotkeyBtn gSetHotkey w200 h24 +0x4000 x%margin% y%yPos% hwndhHotkeyBtn, %hotkeyToggle%
yPos += gap + 24

Gui, Add, CheckBox, vPressEnterCheck x%margin% y%yPos% w18 h18 hwndhCheck gToggleEnter
GuiControl,, PressEnterCheck, %PRESS_ENTER%
lblX := margin + 22
Gui, Add, Text, x%lblX% y%yPos% h18 +0x0200 cE0E0E0 gToggleEnterLabel, Press Enter after paste

Gui, Add, Progress, vIndicatorBar x8 y8 w12 h12 Background1E1E1E -Border

Gui, Font, c808080 s7, MS Shell Dlg
Gui, Add, Text, x20 y253 w255 h16 Right c808080, Made by NobiteK

ApplyDarkMode(hMainGui, [hTextEdit, hEdit, hHotkeyBtn, hCheck])

winW := 280
winH := 270

SetTitleMatchMode, 3
foundEarlier := false
for _, scriptTitle in ["AutoScroll", "AutoClicker", "AutoMessage"] {
    if (scriptTitle = "AutoMessage")
        continue
    if (earlierHwnd := WinExist(scriptTitle)) {
        WinGetPos, candidateX, candidateY,,, ahk_id %earlierHwnd%
        if (!foundEarlier || candidateX < earlierX) {
            earlierX := candidateX
            earlierY := candidateY
            foundEarlier := true
        }
    }
}
if (foundEarlier) {
    xPos := earlierX - winW - 5
    yPos2 := earlierY
} else {
    SysGet, MonitorCount, MonitorCount
    SysGet, Monitor1, Monitor, 1
    foundSecondMonitor := false
    Loop, %MonitorCount% {
        SysGet, Mon, Monitor, %A_Index%
        if (A_Index != 1 && MonLeft < Monitor1Left) {
            xPos := MonRight - winW - 5
            yPos2 := MonTop + 5
            foundSecondMonitor := true
            break
        }
    }
    if (!foundSecondMonitor) {
        xPos := Monitor1Right - winW - 7
        yPos2 := Monitor1Top + 5
    }
}
Gui, Show, x%xPos% y%yPos2% w%winW% h%winH%, AutoMessage

GuiControl,, IndicatorBar, 100
GuiControl, +cB00000, IndicatorBar

Hotkey, %hotkeyToggle%, ToggleScript, On
Hotkey, F1, ToggleScript, On
Hotkey, End, EndScript, On
return

ToggleEnter:
    GuiControlGet, PressEnterCheck
    PRESS_ENTER := PressEnterCheck
return

ToggleEnterLabel:
    GuiControlGet, PressEnterCheck
    PRESS_ENTER := !PressEnterCheck
    GuiControl,, PressEnterCheck, %PRESS_ENTER%
return

SetHotkey:
    GuiControl, Show, ToggleIndicator
    result := CaptureKeyOrMouse()
    if (result.key != "") {
        if (hotkeyToggle != "F1")
            Hotkey, %hotkeyToggle%, ToggleScript, Off
        hotkeyToggle := result.send
        if (hotkeyToggle != "F1")
            Hotkey, %hotkeyToggle%, ToggleScript, On
        GuiControl,, HotkeyBtn, % result.key
    }
    GuiControl, Hide, ToggleIndicator
return

CaptureKeyOrMouse() {
    global capturedMouseButton
    capturedMouseButton := ""

    try Hotkey, XButton1, CaptureMouseButton, On
    try Hotkey, XButton2, CaptureMouseButton, On

    Input, newKey, L1 T5, {LControl}{RControl}{LShift}{RShift}{LAlt}{RAlt}{LWin}{RWin}{Space}{Enter}{Tab}{Backspace}{Delete}{Insert}{Home}{End}{PgUp}{PgDn}{Up}{Down}{Left}{Right}{F1}{F2}{F3}{F4}{F5}{F6}{F7}{F8}{F9}{F10}{F11}{F12}{Escape}
    localErrorLevel := ErrorLevel

    try Hotkey, XButton1, CaptureMouseButton, Off
    try Hotkey, XButton2, CaptureMouseButton, Off

    if (capturedMouseButton != "")
        return {key: capturedMouseButton, send: capturedMouseButton}

    capturedKey := ""
    sendKey := ""

    if (localErrorLevel = "EndKey:LControl" || localErrorLevel = "EndKey:RControl") {
        capturedKey := "Ctrl", sendKey := "Ctrl"
    } else if (localErrorLevel = "EndKey:LShift" || localErrorLevel = "EndKey:RShift") {
        capturedKey := "Shift", sendKey := "Shift"
    } else if (localErrorLevel = "EndKey:LAlt" || localErrorLevel = "EndKey:RAlt") {
        capturedKey := "Alt", sendKey := "Alt"
    } else if (localErrorLevel = "EndKey:LWin" || localErrorLevel = "EndKey:RWin") {
        capturedKey := "Win", sendKey := "LWin"
    } else if (localErrorLevel = "EndKey:Space") {
        capturedKey := "Space", sendKey := "Space"
    } else if (localErrorLevel = "EndKey:Enter") {
        capturedKey := "Enter", sendKey := "Enter"
    } else if (localErrorLevel = "EndKey:Tab") {
        capturedKey := "Tab", sendKey := "Tab"
    } else if (localErrorLevel = "EndKey:Backspace") {
        capturedKey := "Backspace", sendKey := "Backspace"
    } else if (localErrorLevel = "EndKey:Delete") {
        capturedKey := "Delete", sendKey := "Delete"
    } else if (localErrorLevel = "EndKey:Insert") {
        capturedKey := "Insert", sendKey := "Insert"
    } else if (localErrorLevel = "EndKey:Home") {
        capturedKey := "Home", sendKey := "Home"
    } else if (localErrorLevel = "EndKey:End") {
        capturedKey := "End", sendKey := "End"
    } else if (localErrorLevel = "EndKey:PgUp") {
        capturedKey := "PgUp", sendKey := "PgUp"
    } else if (localErrorLevel = "EndKey:PgDn") {
        capturedKey := "PgDn", sendKey := "PgDn"
    } else if (localErrorLevel = "EndKey:Up") {
        capturedKey := "Up", sendKey := "Up"
    } else if (localErrorLevel = "EndKey:Down") {
        capturedKey := "Down", sendKey := "Down"
    } else if (localErrorLevel = "EndKey:Left") {
        capturedKey := "Left", sendKey := "Left"
    } else if (localErrorLevel = "EndKey:Right") {
        capturedKey := "Right", sendKey := "Right"
    } else if (localErrorLevel = "EndKey:Escape") {
        capturedKey := "Esc", sendKey := "Escape"
    } else if (localErrorLevel = "EndKey:F1" || localErrorLevel = "EndKey:F2" || localErrorLevel = "EndKey:F3"
        || localErrorLevel = "EndKey:F4" || localErrorLevel = "EndKey:F5" || localErrorLevel = "EndKey:F6"
        || localErrorLevel = "EndKey:F7" || localErrorLevel = "EndKey:F8" || localErrorLevel = "EndKey:F9"
        || localErrorLevel = "EndKey:F10" || localErrorLevel = "EndKey:F11" || localErrorLevel = "EndKey:F12") {
        capturedKey := SubStr(localErrorLevel, 8)
        sendKey := capturedKey
    } else if (newKey != "") {
        capturedKey := newKey
        sendKey := newKey
    }

    return {key: capturedKey, send: sendKey}
}

CaptureMouseButton:
    capturedMouseButton := A_ThisHotkey
    Send {Escape}
return

ToggleScript:
    enabled := !enabled
    if (enabled) {
        GuiControlGet, TEXT_TO_PASTE,, TextInput
        GuiControlGet, INTERVAL,, IntervalInput
        GuiControlGet, PressEnterCheck

        if (INTERVAL = "" || !RegExMatch(INTERVAL, "^\d+$") || INTERVAL < 1) {
            ShowDialog("AutoMessage", "Please enter a valid interval in milliseconds (minimum is 1 ms)!", 32515, 0x30)
            enabled := false
            return
        }
        if (TEXT_TO_PASTE = "") {
            ShowDialog("AutoMessage", "Please enter text to paste!", 32515, 0x30)
            enabled := false
            return
        }

        PRESS_ENTER := PressEnterCheck

        Menu, Tray, Icon, % A_WinDir "\System32\shell32.dll", 145
        Menu, Tray, Icon, Toggle, %A_WinDir%\System32\shell32.dll, 145
        Menu, Tray, Tip, AutoMessage [ON]
        SoundBeep, 1000, 150
        GuiControl,, IndicatorBar, 100
        GuiControl, +c00B000, IndicatorBar

        SendInput, %TEXT_TO_PASTE%
        if (PRESS_ENTER)
            SendInput {Enter}
        SetTimer, RePaste, %INTERVAL%
    } else {
        Menu, Tray, Icon, % A_WinDir "\System32\shell32.dll", 132
        Menu, Tray, Icon, Toggle, %A_WinDir%\System32\shell32.dll, 132
        Menu, Tray, Tip, AutoMessage [OFF]
        SoundBeep, 400, 200
        GuiControl,, IndicatorBar, 100
        GuiControl, +cB00000, IndicatorBar
        SetTimer, RePaste, Off
    }
return

RePaste:
    if (!enabled)
        return
    SendInput, %TEXT_TO_PASTE%
    if (PRESS_ENTER)
        SendInput {Enter}
return

GuiClose:
    DllCall("timeEndPeriod", UInt, 1)
    ExitApp
return

GuiMinimize:
    Gui, Hide
return

EndScript:
    DllCall("timeEndPeriod", UInt, 1)
    Menu, Tray, Icon, % A_WinDir "\System32\shell32.dll", 132
    SoundBeep, 1000, 80
    SoundBeep, 800, 80
    SoundBeep, 600, 80
    ExitApp
return

ExitScript:
    DllCall("timeEndPeriod", UInt, 1)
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

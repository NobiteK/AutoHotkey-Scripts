/*
    Controls:
    Q (default) - Toggle scrolling
    End - Exit
*/

#SingleInstance Force
#NoEnv
SetWorkingDir %A_ScriptDir%
DllCall("timeBeginPeriod", UInt, 1)

scrollSteps := 1
scrollInterval := 80
scrollDirection := 1
scrolling := false
hMainGui := 0
hotkeyToggle := "q"
capturedMouseButton := ""

InitDarkModeApp()
Menu, Tray, NoStandard
Menu, Tray, Add, Toggle scrolling, ToggleScroll
Menu, Tray, Icon, Toggle scrolling, %A_WinDir%\System32\shell32.dll, 132
Menu, Tray, Add
Menu, Tray, Add, Exit (End), EndScript
Menu, Tray, Icon, Exit (End), %A_WinDir%\System32\shell32.dll, 28
Menu, Tray, Tip, AutoScroll [OFF]
Menu, Tray, Icon, %A_WinDir%\System32\main.cpl, 0
Menu, Tray, Default, Toggle scrolling

margin := 40
gap := 18
Gui, Margin, %margin%, %margin%
Gui, Color, 0x1E1E1E, 0x141414
Gui, Font, cE0E0E0 s10, Segoe UI
Gui, +HwndhMainGui +AlwaysOnTop +MinimizeBox -MaximizeBox +OwnDialogs

yPos := margin
dpiScale := A_ScreenDPI / 96

Gui, Add, Text, cE0E0E0 x%margin% y%yPos%, Scroll steps (notches):
yPos += 24
hStepsBmp := CreateRoundedBoxBitmap(Round(200 * dpiScale), Round(24 * dpiScale), 0xFF1E1E1E, 0xFF141414, 0xFF666666, 4 * dpiScale)
Gui, Add, Picture, x%margin% y%yPos% w200 h24 +0x04000000, % "HBITMAP:" hStepsBmp
editY := yPos + 3
Gui, Add, Edit, vScrollSteps w190 h18 cE0E0E0 -E0x200 -Border Number x45 y%editY% hwndhStepsEdit, 1
SendMessage, 0x1501, 1, "1-10 wheel notches",, ahk_id %hStepsEdit%
yPos += gap + 24

Gui, Add, Text, cE0E0E0 x%margin% y%yPos%, Interval (ms):
yPos += 24
hIntervalBmp := CreateRoundedBoxBitmap(Round(200 * dpiScale), Round(24 * dpiScale), 0xFF1E1E1E, 0xFF141414, 0xFF666666, 4 * dpiScale)
Gui, Add, Picture, x%margin% y%yPos% w200 h24 +0x04000000, % "HBITMAP:" hIntervalBmp
editY := yPos + 3
Gui, Add, Edit, vScrollInterval w190 h18 cE0E0E0 -E0x200 -Border Number x45 y%editY% hwndhIntervalEdit, 80
SendMessage, 0x1501, 1, "10-1000 ms between scrolls",, ahk_id %hIntervalEdit%
yPos += gap + 24

Gui, Add, Text, cE0E0E0 x%margin% y%yPos%, Direction:
yPos += 24
Gui, Add, Button, vDirectionBtn gToggleDirection w200 h24 x%margin% y%yPos% hwndhDirectionBtn, % Chr(0x2191) "  Up"
yPos += gap + 24

Gui, Add, Text, cE0E0E0 x%margin% y%yPos%, Toggle key:
Gui, Add, Text, vToggleIndicator c00AAFF x115 y%yPos% Hidden, [CHOOSE TOGGLE KEY]
yPos += 24
Gui, Add, Button, vToggleKeyBtn gSetHotkey w200 h24 +0x4000 x%margin% y%yPos% hwndhToggleKeyBtn, Q
Gui, Add, Progress, vIndicatorBar x8 y8 w12 h12 Background1E1E1E -Border

Gui, Font, c808080 s7, MS Shell Dlg
Gui, Add, Text, x20 y306 w255 h16 Right c808080, Made by NobiteK

ApplyDarkMode(hMainGui, [hStepsEdit, hIntervalEdit, hDirectionBtn, hToggleKeyBtn])

winW := 280
winH := yPos + 24 + margin
SetTitleMatchMode, 3
foundEarlier := false
for _, scriptTitle in ["AutoScroll", "AutoClicker", "AutoMessage"] {
    if (scriptTitle = "AutoScroll")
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
Gui, Show, x%xPos% y%yPos2% w%winW% h%winH%, AutoScroll

GuiControl,, IndicatorBar, 100
GuiControl, +cB00000, IndicatorBar
Hotkey, %hotkeyToggle%, ToggleScroll, On
Hotkey, End, EndScript, On
return

ToggleScroll:
    Gui, Submit, NoHide
    if (!RegExMatch(ScrollSteps, "^\d+$") || ScrollSteps < 1 || ScrollSteps > 10 || !RegExMatch(ScrollInterval, "^\d+$") || ScrollInterval < 10 || ScrollInterval > 1000) {
        SoundBeep, 400, 180
        return
    }

    scrollSteps := ScrollSteps + 0
    scrollInterval := ScrollInterval + 0
    scrolling := !scrolling
    if (scrolling) {
        GuiControl,, IndicatorBar, 100
        GuiControl, +c00B000, IndicatorBar
        Menu, Tray, Icon, %A_WinDir%\System32\shell32.dll, 145
        Menu, Tray, Icon, Toggle scrolling, %A_WinDir%\System32\shell32.dll, 145
        Menu, Tray, Tip, AutoScroll [ON]
        SetTimer, ScrollTick, %scrollInterval%
        Gosub, ScrollTick
        SoundBeep, 1000, 100
    } else {
        SetTimer, ScrollTick, Off
        GuiControl,, IndicatorBar, 100
        GuiControl, +cB00000, IndicatorBar
        Menu, Tray, Icon, %A_WinDir%\System32\main.cpl, 0
        Menu, Tray, Icon, Toggle scrolling, %A_WinDir%\System32\shell32.dll, 132
        Menu, Tray, Tip, AutoScroll [OFF]
        SoundBeep, 400, 180
    }
return

SetHotkey:
    GuiControl, Show, ToggleIndicator
    result := CaptureKeyOrMouse()
    if (result.key != "") {
        Hotkey, %hotkeyToggle%, ToggleScroll, Off
        hotkeyToggle := result.send
        Hotkey, %hotkeyToggle%, ToggleScroll, On
        GuiControl,, ToggleKeyBtn, % result.key
    }
    GuiControl, Hide, ToggleIndicator
return

ToggleDirection:
    scrollDirection := -scrollDirection
    if (scrollDirection = 1)
        GuiControl,, DirectionBtn, % Chr(0x2191) "  Up"
    else
        GuiControl,, DirectionBtn, % Chr(0x2193) "  Down"
return

ScrollTick:
    if (!scrolling)
        return
    delta := scrollDirection * scrollSteps * 120
    DllCall("user32\mouse_event", "UInt", 0x0800, "UInt", 0, "UInt", 0, "Int", delta, "UPtr", 0)
return

EndScript:
    DllCall("timeEndPeriod", UInt, 1)
    ExitApp
return

CaptureMouseButton:
    capturedMouseButton := A_ThisHotkey
    Send {Escape}
return

GuiClose:
GuiEscape:
    DllCall("timeEndPeriod", UInt, 1)
    ExitApp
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
    if (localErrorLevel = "EndKey:LControl" || localErrorLevel = "EndKey:RControl")
        capturedKey := "Ctrl", sendKey := "Ctrl"
    else if (localErrorLevel = "EndKey:LShift" || localErrorLevel = "EndKey:RShift")
        capturedKey := "Shift", sendKey := "Shift"
    else if (localErrorLevel = "EndKey:LAlt" || localErrorLevel = "EndKey:RAlt")
        capturedKey := "Alt", sendKey := "Alt"
    else if (localErrorLevel = "EndKey:LWin" || localErrorLevel = "EndKey:RWin")
        capturedKey := "Win", sendKey := "LWin"
    else if (localErrorLevel = "EndKey:Space")
        capturedKey := "Space", sendKey := "Space"
    else if (localErrorLevel = "EndKey:Enter")
        capturedKey := "Enter", sendKey := "Enter"
    else if (localErrorLevel = "EndKey:Tab")
        capturedKey := "Tab", sendKey := "Tab"
    else if (localErrorLevel = "EndKey:Backspace")
        capturedKey := "Backspace", sendKey := "Backspace"
    else if (localErrorLevel = "EndKey:Delete")
        capturedKey := "Delete", sendKey := "Delete"
    else if (localErrorLevel = "EndKey:Insert")
        capturedKey := "Insert", sendKey := "Insert"
    else if (localErrorLevel = "EndKey:Home")
        capturedKey := "Home", sendKey := "Home"
    else if (localErrorLevel = "EndKey:End")
        capturedKey := "End", sendKey := "End"
    else if (localErrorLevel = "EndKey:PgUp")
        capturedKey := "PgUp", sendKey := "PgUp"
    else if (localErrorLevel = "EndKey:PgDn")
        capturedKey := "PgDn", sendKey := "PgDn"
    else if (localErrorLevel = "EndKey:Up")
        capturedKey := "Up", sendKey := "Up"
    else if (localErrorLevel = "EndKey:Down")
        capturedKey := "Down", sendKey := "Down"
    else if (localErrorLevel = "EndKey:Left")
        capturedKey := "Left", sendKey := "Left"
    else if (localErrorLevel = "EndKey:Right")
        capturedKey := "Right", sendKey := "Right"
    else if (localErrorLevel = "EndKey:Escape")
        capturedKey := "Esc", sendKey := "Escape"
    else if (localErrorLevel = "EndKey:F1")
        capturedKey := "F1", sendKey := "F1"
    else if (localErrorLevel = "EndKey:F2")
        capturedKey := "F2", sendKey := "F2"
    else if (localErrorLevel = "EndKey:F3")
        capturedKey := "F3", sendKey := "F3"
    else if (localErrorLevel = "EndKey:F4")
        capturedKey := "F4", sendKey := "F4"
    else if (localErrorLevel = "EndKey:F5")
        capturedKey := "F5", sendKey := "F5"
    else if (localErrorLevel = "EndKey:F6")
        capturedKey := "F6", sendKey := "F6"
    else if (localErrorLevel = "EndKey:F7")
        capturedKey := "F7", sendKey := "F7"
    else if (localErrorLevel = "EndKey:F8")
        capturedKey := "F8", sendKey := "F8"
    else if (localErrorLevel = "EndKey:F9")
        capturedKey := "F9", sendKey := "F9"
    else if (localErrorLevel = "EndKey:F10")
        capturedKey := "F10", sendKey := "F10"
    else if (localErrorLevel = "EndKey:F11")
        capturedKey := "F11", sendKey := "F11"
    else if (localErrorLevel = "EndKey:F12")
        capturedKey := "F12", sendKey := "F12"
    else if (newKey != "")
        capturedKey := newKey, sendKey := newKey

    return {key: capturedKey, send: sendKey}
}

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
    global hMainGui
    static darkBrush := DllCall("gdi32\CreateSolidBrush", "UInt", 0x1E1E1E, "Ptr")
    if (hwnd = hMainGui)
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

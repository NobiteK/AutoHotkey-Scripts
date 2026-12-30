/*
    Controls:
    F or Insert - Toggle ON/OFF
    End         - Close Script
*/

#SingleInstance Force
#NoEnv
SetWorkingDir %A_ScriptDir%
DllCall("timeBeginPeriod", UInt, 1)

clickDelay := ""
mouseButton := "Left Mouse"
enabled := false
hotkeyToggle := "F"

randomEnabled := false
cachedDelay := ""
cachedButton := "Left"
holdEnabled := false
currentHoldHotkey := ""
keyboardKey := ""
settingKeyboardKey := false
capturedMouseButton := ""
hWarnGui := 0

InitDarkModeApp()
Menu, Tray, NoStandard
Menu, Tray, Add, Toggle, ToggleScript
Menu, Tray, Icon, Toggle, %A_WinDir%\System32\shell32.dll, 132
Menu, Tray, Add
Menu, Tray, Add, Exit, ExitScript
Menu, Tray, Icon, Exit, %A_WinDir%\System32\shell32.dll, 28
Menu, Tray, Tip, AutoClicker [OFF]
Menu, Tray, Icon, %A_WinDir%\System32\main.cpl, 0
Menu, Tray, Default, Toggle

margin := 40
gap := 18

Gui, Margin, %margin%, %margin%
Gui, Color, 0x1E1E1E, 0x141414
Gui, Font, cE0E0E0 s10, Segoe UI
Gui, +HwndhMainGui +AlwaysOnTop +MinimizeBox -MaximizeBox +OwnDialogs

yPos := margin

Gui, Add, Text, cE0E0E0 x%margin% y%yPos%, Speed (ms):
Gui, Add, Text, vRndLabel c4CAF50 x120 y%yPos% Hidden, [RND: ON]
yPos += 24
dpiScale := A_ScreenDPI / 96
hSpeedBmp := CreateRoundedBoxBitmap(Round(147 * dpiScale), Round(24 * dpiScale), 0xFF1E1E1E, 0xFF141414, 0xFF666666, 4 * dpiScale)
Gui, Add, Picture, x40 y%yPos% w147 h24 +0x04000000, % "HBITMAP:" hSpeedBmp
editY := yPos + 3
Gui, Add, Edit, vClickDelay w137 h18 cE0E0E0 -E0x200 -Border Number x45 y%editY% hwndhEdit gUpdateDelay
Gui, Add, Button, vRandomBtn x193 y%yPos% w48 h24 hwndhRndBtn gClickRandom, RND

SendMessage, 0x00D3, 3, 0x00020002,, ahk_id %hEdit%
SendMessage, 0x1501, 1, "Minimum: 1 ms",, ahk_id %hEdit%
yPos += gap + 24

Gui, Add, Text, cE0E0E0 x%margin% y%yPos%, Button:
Gui, Add, Text, vHoldLabel c4CAF50 x90 y%yPos% Hidden, [HOLD: ON]
Gui, Add, Text, vChooseIndicator c00AAFF x90 y%yPos% Hidden, [CHOOSE CUSTOM BUTTON]
yPos += 24
buttonChoiceText := mouseButton
Gui, Add, Button, vMouseBtnChoice w147 h24 x%margin% y%yPos% hwndhBtnChoice gOpenButtonMenu
Gui, Add, Button, vHoldBtn x193 y%yPos% w48 h24 hwndhHoldBtn gClickHold, HOLD

yPos += gap + 24

Gui, Add, Text, cE0E0E0 x%margin% y%yPos%, Toggle key:
Gui, Add, Text, vToggleIndicator c00AAFF x115 y%yPos% Hidden, [CHOOSE TOGGLE KEY]
yPos += 24
Gui, Add, Button, vHotkeyBtn gSetHotkey w201 +0x4000 x%margin% y%yPos% hwndhHotkeyBtn, %hotkeyToggle%
Gui, Add, Progress, vIndicatorBar x8 y8 w12 h12 Background1E1E1E -Border

Gui, Font, c808080 s7, MS Shell Dlg
Gui, Add, Text, x20 y243 w255 h16 Right c808080, Made by NobiteK

ApplyDarkMode(hMainGui, [hRndBtn, hBtnChoice, hHoldBtn, hHotkeyBtn, hEdit])
InitButtonPopupMenu()

winW := 280
winH := yPos + 24 + margin

SetTitleMatchMode, 3
foundEarlier := false
for _, scriptTitle in ["AutoScroll", "AutoClicker", "AutoMessage"] {
    if (scriptTitle = "AutoClicker")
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
    yPos := earlierY
} else {
    SysGet, MonitorCount, MonitorCount
    SysGet, Monitor1, Monitor, 1
    foundSecondMonitor := false
    Loop, %MonitorCount% {
        SysGet, Mon, Monitor, %A_Index%
        if (A_Index != 1 && MonLeft < Monitor1Left) {
            xPos := MonRight - winW - 5
            yPos := MonTop + 5
            foundSecondMonitor := true
            break
        }
    }
    if (!foundSecondMonitor) {
        xPos := Monitor1Right - winW - 7
        yPos := Monitor1Top + 5
    }
}
Gui, Show, x%xPos% y%yPos% w%winW% h%winH%, AutoClicker

GuiControl,, IndicatorBar, 100
GuiControl, +cB00000, IndicatorBar

Hotkey, %hotkeyToggle%, ToggleScript, On
Hotkey, Insert, ToggleScript, On
Hotkey, End, EndScript, On
return

UpdateDelay:
    GuiControlGet, cachedDelay,, ClickDelay
return

OpenButtonMenu:
    if (settingKeyboardKey)
        return
    if (A_TickCount - btnMenuClosedAt < 200)
        return
    VarSetCapacity(rcBtn, 16, 0)
    DllCall("user32\GetWindowRect", "Ptr", hBtnChoice, "Ptr", &rcBtn)
    menuX := Round(NumGet(rcBtn, 0, "Int") * 96 / A_ScreenDPI)
    menuY := Round((NumGet(rcBtn, 12, "Int") + 2) * 96 / A_ScreenDPI)
    lastMenuHover := 0
    DllCall("user32\InvalidateRect", "Ptr", hMenuGui, "Ptr", 0, "Int", 1)
    Gui, BtnMenu:Show, x%menuX% y%menuY% w147 h112
return

OnBtnMenuItem:
    Gui, BtnMenu:Hide
    Gui, 1:Default
    btnMenuClosedAt := A_TickCount
    if (settingKeyboardKey)
        return

    selectedButton := Trim(A_GuiControl)
    if (selectedButton = "Right Mouse") {
        cachedButton := "Right"
        keyboardKey := ""
        SetButtonChoiceLabel("Right Mouse")
    } else if (selectedButton = "Middle Mouse") {
        cachedButton := "Middle"
        keyboardKey := ""
        SetButtonChoiceLabel("Middle Mouse")
    } else if (selectedButton = "Left Mouse") {
        cachedButton := "Left"
        keyboardKey := ""
        SetButtonChoiceLabel("Left Mouse")
    } else {
        Gosub, SetKeyboardButton
    }

    if (holdEnabled && currentHoldHotkey != "") {
        oldHotkey := currentHoldHotkey
        if (keyboardKey != "") {
            currentHoldHotkey := keyboardKey
        } else {
            currentHoldHotkey := (cachedButton = "Right" ? "RButton" : (cachedButton = "Middle" ? "MButton" : "LButton"))
        }
        if (oldHotkey != currentHoldHotkey) {
            Hotkey, ~$*%oldHotkey%, HoldAutoFire, Off
            Hotkey, ~$*%currentHoldHotkey%, HoldAutoFire, On
        }
    }
return

SetKeyboardButton:
    wasHoldLabelShown := holdEnabled
    if (holdEnabled)
        GuiControl, Hide, HoldLabel
    GuiControl, Show, ChooseIndicator

    settingKeyboardKey := true

    result := CaptureKeyOrMouse()
    capturedKey := result.key
    sendKey := result.send

    if (capturedKey != "") {
        keyboardKey := sendKey
        cachedButton := "Keyboard"
        SetButtonChoiceLabel(capturedKey)
    } else {
        cachedButton := "Left"
        keyboardKey := ""
        SetButtonChoiceLabel("Left Mouse")
    }

    settingKeyboardKey := false
    GuiControl, Hide, ChooseIndicator
    if (wasHoldLabelShown)
        GuiControl, Show, HoldLabel
return

GuiClose:
    DllCall("timeEndPeriod", UInt, 1)
    ExitApp
return

GuiMinimize:
    Gui, Hide
return

ClickRandom:
    randomEnabled := !randomEnabled
    if (randomEnabled) {
        SendMessage, 0x1501, 1, "Minimum: 10 ms",, ahk_id %hEdit%
        GuiControl, Show, RndLabel
        GuiControl,, ClickDelay,
        cachedDelay := ""
    } else {
        SendMessage, 0x1501, 1, "Minimum: 1 ms",, ahk_id %hEdit%
        GuiControl, Hide, RndLabel
    }
return

ClickHold:
    if (holdEnabled) {
        holdEnabled := false
        GuiControl, Hide, HoldLabel
        GuiControl, Enable, HotkeyBtn
        Hotkey, %hotkeyToggle%, ToggleScript, On
        Hotkey, Insert, ToggleScript, On
        
        if (currentHoldHotkey != "") {
            Hotkey, ~$*%currentHoldHotkey%, HoldAutoFire, Off
            currentHoldHotkey := ""
        }
        
        Menu, Tray, Icon, % A_WinDir "\System32\shell32.dll", 132
        Menu, Tray, Icon, Toggle, %A_WinDir%\System32\shell32.dll, 132
        Menu, Tray, Tip, AutoClicker [OFF]
        SoundBeep, 400, 200
        GuiControl,, IndicatorBar, 100
        GuiControl, +cB00000, IndicatorBar
    } 
    else {
        Gosub, UpdateDelay
        
        if (cachedDelay = "" || !RegExMatch(cachedDelay, "^\d+$") || cachedDelay < 1) {
            ShowWarning("Please enter a valid delay in milliseconds (minimum 1 ms) to enable HOLD mode!")
            return
        }
        if (randomEnabled && cachedDelay < 10) {
            ShowWarning("With RND mode enabled, minimum delay is 10 ms!")
            return
        }

        if (cachedButton = "Keyboard" && keyboardKey = "") {
            ShowWarning("Please set a keyboard key first!")
            return
        }
        
        holdEnabled := true
        GuiControl, Show, HoldLabel
        GuiControl, Disable, HotkeyBtn
        Hotkey, %hotkeyToggle%, ToggleScript, Off
        Hotkey, Insert, ToggleScript, Off
        
        if (enabled) {
            enabled := false
            SetTimer, MaxSpeedClick, Off
            SetTimer, PreciseClick, Off
        }
        
        Menu, Tray, Icon, % A_WinDir "\System32\shell32.dll", 145
        Menu, Tray, Icon, Toggle, %A_WinDir%\System32\shell32.dll, 145
        Menu, Tray, Tip, AutoClicker [HOLD: ON]
        SoundBeep, 1000, 150
        GuiControl,, IndicatorBar, 100
        GuiControl, +c00B000, IndicatorBar
        
        if (cachedButton = "Keyboard") {
            currentHoldHotkey := keyboardKey
        } else {
            currentHoldHotkey := (cachedButton = "Right" ? "RButton" : (cachedButton = "Middle" ? "MButton" : "LButton"))
        }
        Hotkey, ~$*%currentHoldHotkey%, HoldAutoFire, On
    }
return

SetHotkey:
    GuiControl, Show, ToggleIndicator

    result := CaptureKeyOrMouse()

    if (result.key != "") {
        Hotkey, %hotkeyToggle%, ToggleScript, Off
        hotkeyToggle := result.send
        Hotkey, %hotkeyToggle%, ToggleScript, On
        GuiControl,, HotkeyBtn, % result.key
    }

    GuiControl, Hide, ToggleIndicator
return

ToggleScript:
    if (holdEnabled) 
        return
    
    enabled := !enabled
    if (enabled) {
        Gosub, UpdateDelay
        
        if (cachedDelay = "" || !RegExMatch(cachedDelay, "^\d+$") || cachedDelay < 1) {
            ShowWarning("Please enter a valid delay in milliseconds (minimum delay is 1 ms)!")
            enabled := false
            return
        }
        if (randomEnabled && cachedDelay < 10) {
            ShowWarning("With RND mode enabled, minimum delay is 10 ms!")
            enabled := false
            return
        }

        if (cachedButton = "Keyboard" && keyboardKey = "") {
            ShowWarning("Please set a keyboard key first!")
            enabled := false
            return
        }
        
        Menu, Tray, Icon, % A_WinDir "\System32\shell32.dll", 145
        Menu, Tray, Icon, Toggle, %A_WinDir%\System32\shell32.dll, 145
        Menu, Tray, Tip, AutoClicker [ON]
        SoundBeep, 1000, 150
        GuiControl,, IndicatorBar, 100
        GuiControl, +c00B000, IndicatorBar

        if (cachedDelay = 1) {
            SetTimer, MaxSpeedClick, -1
        } else {
            SetTimer, PreciseClick, %cachedDelay%
        }
    } else {
        Menu, Tray, Icon, % A_WinDir "\System32\shell32.dll", 132
        Menu, Tray, Icon, Toggle, %A_WinDir%\System32\shell32.dll, 132
        Menu, Tray, Tip, AutoClicker [OFF]
        SoundBeep, 400, 200
        GuiControl,, IndicatorBar, 100
        GuiControl, +cB00000, IndicatorBar
        SetTimer, MaxSpeedClick, Off
        SetTimer, PreciseClick, Off
    }
return

MaxSpeedClick:
    Loop {
        if (!enabled)
            break
        if (cachedButton = "Keyboard") {
            Send, {%keyboardKey%}
        } else if (cachedButton = "Right") {
            DllCall("mouse_event", "UInt", 0x08, "Int", 0, "Int", 0, "UInt", 0, "UPtr", 0)
            DllCall("mouse_event", "UInt", 0x10, "Int", 0, "Int", 0, "UInt", 0, "UPtr", 0)
        } else if (cachedButton = "Middle") {
            DllCall("mouse_event", "UInt", 0x20, "Int", 0, "Int", 0, "UInt", 0, "UPtr", 0)
            DllCall("mouse_event", "UInt", 0x40, "Int", 0, "Int", 0, "UInt", 0, "UPtr", 0)
        } else {
            DllCall("mouse_event", "UInt", 0x02, "Int", 0, "Int", 0, "UInt", 0, "UPtr", 0)
            DllCall("mouse_event", "UInt", 0x04, "Int", 0, "Int", 0, "UInt", 0, "UPtr", 0)
        }
        DllCall("Sleep", "UInt", 1)

        if (Mod(A_TickCount, 10) = 0)
            Sleep, 0
    }
    if (enabled)
        SetTimer, MaxSpeedClick, -1
return

PreciseClick:
    if (cachedButton = "Keyboard") {
        Send, {%keyboardKey%}
    } else if (cachedButton = "Right") {
        DllCall("mouse_event", "UInt", 0x08, "Int", 0, "Int", 0, "UInt", 0, "UPtr", 0)
        DllCall("mouse_event", "UInt", 0x10, "Int", 0, "Int", 0, "UInt", 0, "UPtr", 0)
    } else if (cachedButton = "Middle") {
        DllCall("mouse_event", "UInt", 0x20, "Int", 0, "Int", 0, "UInt", 0, "UPtr", 0)
        DllCall("mouse_event", "UInt", 0x40, "Int", 0, "Int", 0, "UInt", 0, "UPtr", 0)
    } else {
        DllCall("mouse_event", "UInt", 0x02, "Int", 0, "Int", 0, "UInt", 0, "UPtr", 0)
        DllCall("mouse_event", "UInt", 0x04, "Int", 0, "Int", 0, "UInt", 0, "UPtr", 0)
    }

    if (randomEnabled) {
        min_delay := max(1, Round(cachedDelay * 0.70))
        max_delay := Round(cachedDelay * 1.30)
        Random, randomDelay, %min_delay%, %max_delay%
        DllCall("Sleep", "UInt", randomDelay)
    }
return

HoldAutoFire:
    if (!holdEnabled)
        return
    while GetKeyState(currentHoldHotkey, "P") {
        if (cachedButton = "Keyboard") {
            Send, {%keyboardKey%}
        } else if (cachedButton = "Right") {
            DllCall("mouse_event", "UInt", 0x08, "Int", 0, "Int", 0, "UInt", 0, "UPtr", 0)
            DllCall("mouse_event", "UInt", 0x10, "Int", 0, "Int", 0, "UInt", 0, "UPtr", 0)
        } else if (cachedButton = "Middle") {
            DllCall("mouse_event", "UInt", 0x20, "Int", 0, "Int", 0, "UInt", 0, "UPtr", 0)
            DllCall("mouse_event", "UInt", 0x40, "Int", 0, "Int", 0, "UInt", 0, "UPtr", 0)
        } else {
            DllCall("mouse_event", "UInt", 0x02, "Int", 0, "Int", 0, "UInt", 0, "UPtr", 0)
            DllCall("mouse_event", "UInt", 0x04, "Int", 0, "Int", 0, "UInt", 0, "UPtr", 0)
        }

        if (randomEnabled) {
            min_delay := max(1, Round(cachedDelay * 0.70))
            max_delay := Round(cachedDelay * 1.30)
            Random, randomDelay, %min_delay%, %max_delay%
            DllCall("Sleep", "UInt", randomDelay)
        } else if (cachedDelay = 1) {
            DllCall("Sleep", "UInt", 1)
            if (Mod(A_TickCount, 10) = 0)
                Sleep, 0
        } else {
            DllCall("Sleep", "UInt", cachedDelay)
        }
    }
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

CaptureKeyOrMouse() {
    global capturedMouseButton
    capturedMouseButton := ""
hWarnGui := 0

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
        capturedKey := "Ctrl",  sendKey := "Ctrl"
    } else if (localErrorLevel = "EndKey:LShift" || localErrorLevel = "EndKey:RShift") {
        capturedKey := "Shift", sendKey := "Shift"
    } else if (localErrorLevel = "EndKey:LAlt" || localErrorLevel = "EndKey:RAlt") {
        capturedKey := "Alt",   sendKey := "Alt"
    } else if (localErrorLevel = "EndKey:LWin" || localErrorLevel = "EndKey:RWin") {
        capturedKey := "Win",   sendKey := "LWin"
    } else if (localErrorLevel = "EndKey:Space") {
        capturedKey := "Space", sendKey := "Space"
    } else if (localErrorLevel = "EndKey:Enter") {
        capturedKey := "Enter", sendKey := "Enter"
    } else if (localErrorLevel = "EndKey:Tab") {
        capturedKey := "Tab",   sendKey := "Tab"
    } else if (localErrorLevel = "EndKey:Backspace") {
        capturedKey := "Backspace", sendKey := "Backspace"
    } else if (localErrorLevel = "EndKey:Delete") {
        capturedKey := "Delete", sendKey := "Delete"
    } else if (localErrorLevel = "EndKey:Insert") {
        capturedKey := "Insert", sendKey := "Insert"
    } else if (localErrorLevel = "EndKey:Home") {
        capturedKey := "Home",  sendKey := "Home"
    } else if (localErrorLevel = "EndKey:End") {
        capturedKey := "End",   sendKey := "End"
    } else if (localErrorLevel = "EndKey:PgUp") {
        capturedKey := "PgUp",  sendKey := "PgUp"
    } else if (localErrorLevel = "EndKey:PgDn") {
        capturedKey := "PgDn",  sendKey := "PgDn"
    } else if (localErrorLevel = "EndKey:Up") {
        capturedKey := "Up",    sendKey := "Up"
    } else if (localErrorLevel = "EndKey:Down") {
        capturedKey := "Down",  sendKey := "Down"
    } else if (localErrorLevel = "EndKey:Left") {
        capturedKey := "Left",  sendKey := "Left"
    } else if (localErrorLevel = "EndKey:Right") {
        capturedKey := "Right", sendKey := "Right"
    } else if (localErrorLevel = "EndKey:Escape") {
        capturedKey := "Esc",   sendKey := "Escape"
    } else if (localErrorLevel = "EndKey:F1") {
        capturedKey := "F1",  sendKey := "F1"
    } else if (localErrorLevel = "EndKey:F2") {
        capturedKey := "F2",  sendKey := "F2"
    } else if (localErrorLevel = "EndKey:F3") {
        capturedKey := "F3",  sendKey := "F3"
    } else if (localErrorLevel = "EndKey:F4") {
        capturedKey := "F4",  sendKey := "F4"
    } else if (localErrorLevel = "EndKey:F5") {
        capturedKey := "F5",  sendKey := "F5"
    } else if (localErrorLevel = "EndKey:F6") {
        capturedKey := "F6",  sendKey := "F6"
    } else if (localErrorLevel = "EndKey:F7") {
        capturedKey := "F7",  sendKey := "F7"
    } else if (localErrorLevel = "EndKey:F8") {
        capturedKey := "F8",  sendKey := "F8"
    } else if (localErrorLevel = "EndKey:F9") {
        capturedKey := "F9",  sendKey := "F9"
    } else if (localErrorLevel = "EndKey:F10") {
        capturedKey := "F10", sendKey := "F10"
    } else if (localErrorLevel = "EndKey:F11") {
        capturedKey := "F11", sendKey := "F11"
    } else if (localErrorLevel = "EndKey:F12") {
        capturedKey := "F12", sendKey := "F12"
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

    OnMessage(0x0006, "OnMenuActivate")
    OnMessage(0x004E, "OnButtonCustomDraw")
    OnMessage(0x0135, "OnCtlColorBtn")
    OnMessage(0x0138, "OnMenuCtlColorStatic")
    OnMessage(0x0200, "OnMenuMouseMove")
}

InitButtonPopupMenu() {
    global hMainGui, hMenuGui, btnMenuItems, lastMenuHover, btnMenuClosedAt
    btnMenuItems := []
    lastMenuHover := 0
    btnMenuClosedAt := 0

    Gui, BtnMenu:New, +HwndhMenuGui -Caption +Border +AlwaysOnTop +ToolWindow +Owner%hMainGui%
    Gui, BtnMenu:Color, 0x242424
    Gui, BtnMenu:Margin, 4, 4
    Gui, BtnMenu:Font, cE0E0E0 s10, Segoe UI

    for idx, label in ["Left Mouse", "Right Mouse", "Middle Mouse", "Custom Button"] {
        itemY := 4 + (idx - 1) * 26
        Gui, BtnMenu:Add, Text, x4 y%itemY% w139 h26 +0x0200 +0x0100 hwndhItem gOnBtnMenuItem, % "  " label
        btnMenuItems.Push(hItem)
    }

    DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", hMenuGui, "Int", 33, "Int*", 2, "Int", 4)
    DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", hMenuGui, "Int", 34, "Int*", 0x3E3E3E, "Int", 4)
    Gui, 1:Default
}

BtnMenuGuiEscape:
    Gui, BtnMenu:Hide
    btnMenuClosedAt := A_TickCount
return

OnMenuActivate(wParam, lParam, msg, hwnd) {
    global hMenuGui, btnMenuClosedAt
    if (hwnd = hMenuGui && (wParam & 0xFFFF) = 0) {
        Gui, BtnMenu:Hide
        btnMenuClosedAt := A_TickCount
    }
}

OnMenuCtlColorStatic(wParam, lParam, msg, hwnd) {
    global hMenuGui, lastMenuHover
    static brNormal := DllCall("gdi32\CreateSolidBrush", "UInt", 0x242424, "Ptr")
    static brHover  := DllCall("gdi32\CreateSolidBrush", "UInt", 0x383838, "Ptr")
    if (hwnd = hMenuGui) {
        hovered := (lParam = lastMenuHover)
        DllCall("gdi32\SetTextColor", "Ptr", wParam, "UInt", hovered ? 0xFFFFFF : 0xE0E0E0)
        DllCall("gdi32\SetBkColor", "Ptr", wParam, "UInt", hovered ? 0x383838 : 0x242424)
        return hovered ? brHover : brNormal
    }
}

OnMenuMouseMove(wParam, lParam, msg, hwnd) {
    global hMenuGui, btnMenuItems, lastMenuHover
    if (hwnd != hMenuGui) {
        isMenuCtrl := false
        for _, hItem in btnMenuItems {
            if (hwnd = hItem) {
                isMenuCtrl := true
                break
            }
        }
        if (!isMenuCtrl)
            return
    }

    MouseGetPos,,,, hUnder, 2
    if (hUnder = lastMenuHover)
        return

    oldHover := lastMenuHover
    lastMenuHover := 0
    for _, hItem in btnMenuItems {
        if (hUnder = hItem) {
            lastMenuHover := hUnder
            break
        }
    }
    if (oldHover)
        DllCall("user32\InvalidateRect", "Ptr", oldHover, "Ptr", 0, "Int", 1)
    if (lastMenuHover)
        DllCall("user32\InvalidateRect", "Ptr", lastMenuHover, "Ptr", 0, "Int", 1)
}

SetButtonChoiceLabel(text) {
    global hBtnChoice, buttonChoiceText
    buttonChoiceText := text
    DllCall("user32\InvalidateRect", "Ptr", hBtnChoice, "Ptr", 0, "Int", 1)
}

OnButtonCustomDraw(wParam, lParam, msg, hwnd) {
    global hBtnChoice, buttonChoiceText
    hwndFrom := NumGet(lParam + 0, 0, "Ptr")
    code := NumGet(lParam + 0, 2 * A_PtrSize, "Int")
    if (hwndFrom != hBtnChoice || code != -12)
        return

    stage := NumGet(lParam + 0, 3 * A_PtrSize, "UInt")
    if (stage = 1)
        return 0x10

    if (stage = 2) {
        hdc := NumGet(lParam + 0, 4 * A_PtrSize, "Ptr")
        pRect := lParam + 5 * A_PtrSize

        hFont := DllCall("user32\SendMessage", "Ptr", hBtnChoice, "UInt", 0x0031, "Ptr", 0, "Ptr", 0, "Ptr")
        oldFont := hFont ? DllCall("gdi32\SelectObject", "Ptr", hdc, "Ptr", hFont, "Ptr") : 0
        DllCall("gdi32\SetBkMode", "Ptr", hdc, "Int", 1)
        DllCall("gdi32\SetTextColor", "Ptr", hdc, "UInt", 0xE0E0E0)

        VarSetCapacity(rcText, 16, 0)
        NumPut(NumGet(pRect + 0, 0, "Int") + 8,  rcText, 0, "Int")
        NumPut(NumGet(pRect + 0, 4, "Int"),      rcText, 4, "Int")
        NumPut(NumGet(pRect + 0, 8, "Int") - 18, rcText, 8, "Int")
        NumPut(NumGet(pRect + 0, 12, "Int"),     rcText, 12, "Int")
        DllCall("user32\DrawText", "Ptr", hdc, "Str", buttonChoiceText, "Int", -1, "Ptr", &rcText, "UInt", 0x8024)

        NumPut(NumGet(pRect + 0, 8, "Int") - 9, rcText, 8, "Int")
        DllCall("user32\DrawText", "Ptr", hdc, "Str", "▾", "Int", -1, "Ptr", &rcText, "UInt", 0x26)

        if (oldFont)
            DllCall("gdi32\SelectObject", "Ptr", hdc, "Ptr", oldFont)
        return 0
    }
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

OnCtlColorBtn(wParam, lParam, msg, hwnd) {
    global hMainGui, hWarnGui
    static darkBrush := DllCall("gdi32\CreateSolidBrush", "UInt", 0x1E1E1E, "Ptr")
    if (hwnd = hMainGui || (hWarnGui && hwnd = hWarnGui))
        return darkBrush
}

ShowWarning(msg) {
    global hMainGui, hWarnGui
    if (hWarnGui) {
        Gui, WarnDlg:Destroy
        hWarnGui := 0
    }

    Gui, 1:+Disabled
    Gui, WarnDlg:New, +HwndhWarnGui -MinimizeBox -MaximizeBox +AlwaysOnTop +Owner%hMainGui%, AutoClicker
    Gui, WarnDlg:Color, 0x1E1E1E
    Gui, WarnDlg:Margin, 18, 16
    Gui, WarnDlg:Font, cE0E0E0 s10, Segoe UI

    hIcon := DllCall("user32\LoadIcon", "Ptr", 0, "Ptr", 32515, "Ptr")
    Gui, WarnDlg:Add, Picture, x18 y18 w32 h32, % "HICON:" hIcon
    Gui, WarnDlg:Add, Text, x62 y18 w290 cE0E0E0, %msg%
    Gui, WarnDlg:Add, Button, x272 y+18 w80 h26 +Default hwndhWarnOk gWarnDlgClose, OK

    EnableDarkWindowFrame(hWarnGui)
    DllCall("uxtheme\SetWindowTheme", "Ptr", hWarnOk, "WStr", "DarkMode_Explorer", "Ptr", 0)

    Gui, WarnDlg:Show, Hide
    prevDHW := A_DetectHiddenWindows
    DetectHiddenWindows, On
    WinGetPos,,, ww, wh, ahk_id %hWarnGui%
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
        Gui, WarnDlg:Show, x%wx% y%wy%
    } else {
        Gui, WarnDlg:Show, Center
    }

    DllCall("user32\MessageBeep", "UInt", 0x30)
    Gui, 1:Default
    WinWaitClose, ahk_id %hWarnGui%
}

WarnDlgClose:
WarnDlgGuiClose:
WarnDlgGuiEscape:
    Gui, 1:-Disabled
    Gui, WarnDlg:Destroy
    hWarnGui := 0
    if (DllCall("user32\IsWindowVisible", "Ptr", hMainGui))
        WinActivate, ahk_id %hMainGui%
return

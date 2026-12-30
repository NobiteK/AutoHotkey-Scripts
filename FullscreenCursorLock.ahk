/*
    Controls:
    LCtrl + LAlt + L - Toggle cursor lock
    LCtrl + LAlt + Q - Close script
*/
#Requires AutoHotkey v2.0
#SingleInstance Force
ProcessSetPriority("High")

global AppName := "AutoCursorLock"
global isEnabled := true
global edgeMargin := 5
global osdGui := ""
global startupLnk := A_Startup "\" AppName ".lnk"

InitDarkModeApp()
try TraySetIcon("shell32.dll", 48)
A_IconTip := AppName " - Active (Fullscreen)"

BuildTrayMenu() {
    A_TrayMenu.Delete()
    
    A_TrayMenu.Add("Cursor lock", ToggleLock)
    A_TrayMenu.Check("Cursor lock")
    try A_TrayMenu.SetIcon("Cursor lock", "shell32.dll", 48)
    
    A_TrayMenu.Add()
    
    MarginMenu := Menu()
    MarginMenu.Add("2 px", (*) => SetMargin(2, MarginMenu))
    MarginMenu.Add("5 px", (*) => SetMargin(5, MarginMenu))
    MarginMenu.Add("10 px", (*) => SetMargin(10, MarginMenu))
    MarginMenu.Check("5 px")
    A_TrayMenu.Add("Edge margin", MarginMenu)
    try A_TrayMenu.SetIcon("Edge margin", "shell32.dll", 142)
    
    A_TrayMenu.Add("Run at startup", ToggleStartup)
    if FileExist(startupLnk) {
        A_TrayMenu.Check("Run at startup")
    }
    try A_TrayMenu.SetIcon("Run at startup", "shell32.dll", 166)
    
    A_TrayMenu.Add()
    
    A_TrayMenu.Add("Keyboard shortcuts...", ShowHelp)
    try A_TrayMenu.SetIcon("Keyboard shortcuts...", "shell32.dll", 24)
    
    A_TrayMenu.Add("Restart", (*) => Reload())
    try A_TrayMenu.SetIcon("Restart", "shell32.dll", 239)
    
    A_TrayMenu.Add()
    A_TrayMenu.Add("Exit", QuitScript)
    try A_TrayMenu.SetIcon("Exit", "shell32.dll", 28)
    
    A_TrayMenu.Default := "Cursor lock"
}

BuildTrayMenu()

global hHook := DllCall("SetWindowsHookEx", "Int", 14, "Ptr", CallbackCreate(MouseProc, "Fast"), "Ptr", 0, "UInt", 0, "Ptr")

SetMargin(px, menuObj) {
    global edgeMargin := px
    menuObj.Uncheck("2 px")
    menuObj.Uncheck("5 px")
    menuObj.Uncheck("10 px")
    if (px = 2)
        menuObj.Check("2 px")
    else if (px = 5)
        menuObj.Check("5 px")
    else
        menuObj.Check("10 px")
        ShowOSD("EDGE MARGIN: " px " PX", "33AAFF")
}

ToggleStartup(*) {
    global startupLnk, AppName
    if FileExist(startupLnk) {
        FileDelete(startupLnk)
        A_TrayMenu.Uncheck("Run at startup")
        ShowOSD("STARTUP: OFF", "FFAA00")
    } else {
        FileCreateShortcut(A_ScriptFullPath, startupLnk, A_ScriptDir, "", AppName)
        A_TrayMenu.Check("Run at startup")
        ShowOSD("STARTUP: ON", "00FF66")
    }
}

ShowHelp(*) {
    MsgBox(
        "Keyboard shortcuts for " AppName ":`n`n"
        "LCtrl + LAlt + L  Toggle cursor lock`n"
        "LCtrl + LAlt + Q  Close script`n"
        "Double-click tray icon  Toggle cursor lock`n`n"
        "Lock applies to fullscreen apps on the primary monitor.",
        AppName " - Shortcuts",
        "Iconi"
    )
}

ToggleLock(*) {
    global isEnabled := !isEnabled
    if (isEnabled) {
        A_TrayMenu.Check("Cursor lock")
        try A_TrayMenu.SetIcon("Cursor lock", "shell32.dll", 48)
        try TraySetIcon("shell32.dll", 48)
        A_IconTip := AppName " - Active (Fullscreen)"
        ShowOSD("CURSOR LOCK: ON", "00FF66")
        SetTimer(() => (SoundBeep(750, 90), SoundBeep(1000, 110)), -1)
    } else {
        A_TrayMenu.Uncheck("Cursor lock")
        try A_TrayMenu.SetIcon("Cursor lock", "shell32.dll", 132)
        try TraySetIcon("shell32.dll", 132)
        A_IconTip := AppName " - Paused"
        ShowOSD("CURSOR LOCK: OFF", "FF4444")
        SetTimer(() => (SoundBeep(750, 90), SoundBeep(450, 130)), -1)
    }
}

QuitScript(*) {
    global hHook, isEnabled := false
    if (hHook) {
        DllCall("UnhookWindowsHookEx", "Ptr", hHook)
        hHook := 0
    }
    SetTimer(() => ExitApp(), -10)
    SoundBeep(400, 120)
}

ShowOSD(text, colorHex) {
    global osdGui
    if IsObject(osdGui) {
        osdGui.Destroy()
    }
    osdGui := Gui("+AlwaysOnTop -Caption +ToolWindow +E0x20")
    osdGui.BackColor := "121212"
    osdGui.SetFont("s10 Bold c" colorHex, "Segoe UI")
    osdGui.Add("Text", "x14 y7", text)
    osdGui.Show("x20 y20 NoActivate")
    SetTimer(HideOSD, -1500)
}

HideOSD() {
    global osdGui
    if IsObject(osdGui) {
        osdGui.Destroy()
        osdGui := ""
    }
}

IsFullscreenPrimary() {
    hwnd := WinExist("A")
    if (!hwnd) {
        return false
    }
    winClass := WinGetClass(hwnd)
    if (winClass = "Progman" || winClass = "WorkerW" || winClass = "Shell_TrayWnd") {
        return false
    }
    WinGetPos(&winX, &winY, &winW, &winH, hwnd)
    MonitorGet(MonitorGetPrimary(), &left, &top, &right, &bottom)
    return (winX <= left && winY <= top && winW >= (right - left) && winH >= (bottom - top))
}

MouseProc(nCode, wParam, lParam) {
    global isEnabled, edgeMargin
    if (isEnabled && nCode >= 0 && wParam = 0x0200) {
        if IsFullscreenPrimary() {
            x := NumGet(lParam, 0, "Int")
            y := NumGet(lParam, 4, "Int")
            
            MonitorGet(MonitorGetPrimary(), &left, &top, &right, &bottom)
            
            if (x < left + edgeMargin || x >= right - edgeMargin || y < top + edgeMargin || y >= bottom - edgeMargin) {
                newX := Max(left + edgeMargin, Min(x, right - edgeMargin - 1))
                newY := Max(top + edgeMargin, Min(y, bottom - edgeMargin - 1))
                DllCall("SetCursorPos", "Int", newX, "Int", newY)
                return 1
            }
        }
    }
    return DllCall("CallNextHookEx", "Ptr", 0, "Int", nCode, "UInt", wParam, "Ptr", lParam)
}

<^<!l:: {
    ToggleLock()
}
<^<!q::QuitScript()

InitDarkModeApp() {
    hUx := DllCall("LoadLibrary", "Str", "uxtheme.dll", "Ptr")
    if hUx {
        fn := DllCall("GetProcAddress", "Ptr", hUx, "Ptr", 135, "Ptr")
        if fn
            DllCall(fn, "Int", 2)
        fn := DllCall("GetProcAddress", "Ptr", hUx, "Ptr", 136, "Ptr")
        if fn
            DllCall(fn)
    }
}

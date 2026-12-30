/*
    Controls:
    \ - Toggle ON/OFF
    Mouse 4 (side button) - Spam
    Home - Exit
*/

#SingleInstance Force
#NoEnv
SetWorkingDir %A_ScriptDir%

InitDarkModeApp()
Menu, Tray, NoStandard
Menu, Tray, Add, Toggle, ToggleScript
Menu, Tray, Icon, Toggle, % A_WinDir "\System32\shell32.dll", 132
Menu, Tray, Add
Menu, Tray, Add, Exit, ExitScript
Menu, Tray, Icon, Exit, % A_WinDir "\System32\shell32.dll", 28
Menu, Tray, Tip, DoorSpam [OFF]
Menu, Tray, Icon, % A_WinDir "\System32\shell32.dll", 132
Menu, Tray, Default, Toggle

enabled := false

\::
enabled := !enabled
if (enabled) {
    Menu, Tray, Icon, % A_WinDir "\System32\shell32.dll", 145
    Menu, Tray, Icon, Toggle, % A_WinDir "\System32\shell32.dll", 145
    Menu, Tray, Tip, DoorSpam [ON]
    SoundBeep, 1000, 150
} else {
    Menu, Tray, Icon, % A_WinDir "\System32\shell32.dll", 132
    Menu, Tray, Icon, Toggle, % A_WinDir "\System32\shell32.dll", 132
    Menu, Tray, Tip, DoorSpam [OFF]
    SoundBeep, 400, 200
}
return

*~$XButton1::
if (!enabled)
    return

while (GetKeyState("XButton1", "P")) {
    Send, e
    Sleep, 10
}
return

Home::
Menu, Tray, Icon, % A_WinDir "\System32\shell32.dll", 132
SoundBeep, 1000, 80
SoundBeep, 800, 80
SoundBeep, 600, 80
ExitApp
return

ToggleScript:
    GoSub, \
return

ExitScript:
    GoSub, Home
return

InitDarkModeApp() {
    if (hUx := DllCall("LoadLibrary", "Str", "uxtheme.dll", "Ptr")) {
        if (fn := DllCall("GetProcAddress", "Ptr", hUx, "Ptr", 135, "Ptr"))
            DllCall(fn, "Int", 2)
        if (fn := DllCall("GetProcAddress", "Ptr", hUx, "Ptr", 136, "Ptr"))
            DllCall(fn)
    }
}

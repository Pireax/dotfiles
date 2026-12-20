#Requires AutoHotkey v2.0
#SingleInstance force
#Include <led>

SetCapsLockState "AlwaysOff"

pressedOtherKeyWhileDown := false

OnKeyDown(InputHookObject, VK, SC) {
    global pressedOtherKeyWhileDown
    if GetKeyState("CapsLock", "P") {
        pressedOtherKeyWhileDown := true
    }
    OutputDebug "OnKeyDown - pressedOtherKeyWhileDown: " pressedOtherKeyWhileDown
}

SpecialSend(SendStr) {
    global pressedOtherKeyWhileDown
    pressedOtherKeyWhileDown := true
    Send SendStr
    OutputDebug "SpecialSend"
}

ih := InputHook("L0 V")
ih.KeyOpt("{All}", "N")
ih.OnKeyDown := OnKeyDown

CapsLock::{
    ih.Start()
    KeyboardLED(4, "on")
    OutputDebug "CapsLock pressed"
}

CapsLock up::{
    global pressedOtherKeyWhileDown
    ih.Stop()
    if pressedOtherKeyWhileDown {
        pressedOtherKeyWhileDown := false
    } else {
        OutputDebug "CapsLock up - Send {Esc}"
		Send "{Esc}"
    }
    KeyboardLED(4, "off")
    OutputDebug "CapsLock up"
}

#HotIf GetKeyState("CapsLock", "P")
    h::SpecialSend "{Blind}{Left}"
    j::SpecialSend "{Blind}{Down}"
    k::SpecialSend "{Blind}{Up}"
    l::SpecialSend "{Blind}{Right}"
    
    +h::SpecialSend "{Blind}{Left}"
    +j::SpecialSend "{Blind}{Down}"
    +k::SpecialSend "{Blind}{Up}"
    +l::SpecialSend "{Blind}{Right}"

    b::SpecialSend "^{Left}"
    w::SpecialSend "^{Right}"

    +b::SpecialSend "{Blind}^{Left}"
    +w::SpecialSend "{Blind}^{Right}"

    !w::SpecialSend "+^{Right}{Backspace}"
    !b::SpecialSend "+^{Left}{Backspace}"

    x::SpecialSend "{Delete}"

    0::SpecialSend "{Home}"
    4::SpecialSend "{End}"
    6::SpecialSend "{Home}^{Right}"
    -::SpecialSend "{Home}^{Right}"

    u::SpecialSend "{PgUp}"
    d::SpecialSend "{PgDn}"

    v::SpecialSend "{Raw}" A_Clipboard
#HotIf

ShellRunAsUser(filePath, arguments := "", directory := "", verb := "", show := 1) {
   static VT_UI4 := 0x13, SWC_DESKTOP := 0x8
   ShellWindows := ComObject("Shell.Application").Windows
   Shell := ShellWindows.Item( ComValue(VT_UI4, SWC_DESKTOP) ).Document.Application
   Shell.ShellExecute(filePath, arguments, directory, verb, show)
}

; !q::!F4

!Enter::ShellRunAsUser("pwsh", "-wd ~")
!c::{
    if WinActive("ahk_exe Notion Calendar.exe")
        WinClose
    else
        ShellRunAsUser("C:\Users\Pim\AppData\Local\Programs\cron-web\Notion Calendar.exe")
}


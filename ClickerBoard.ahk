#NoEnv
#Persistent
#SingleInstance Force
SetBatchLines, -1
#MaxHotkeysPerInterval 99999
#HotkeyInterval 99999

Global clickIndex := 0
Global soundPath := "C:\clickerkey\click.mp3" ; Path to the sound file to play
Global playProbability := 100 ; Chance (1-100) to play the sound on input
Global enableMouse := 0 ; Set to 1 to trigger on mouse clicks and scroll wheel, 0 to disable
Global pressedKeys := {}

Global ih := InputHook("V")
ih.KeyOpt("{All}", "N")
ih.OnKeyDown := Func("OnKeyDown")
ih.OnKeyUp := Func("OnKeyUp")
ih.Start()

Gosub, ApplyMouseSettings
Return

ApplyMouseSettings:
state := enableMouse ? "On" : "Off"
MouseKeys := ["~*LButton", "~*RButton", "~*MButton", "~*XButton1", "~*XButton2", "~*WheelUp", "~*WheelDown"]
For index, key in MouseKeys
    Hotkey, %key%, OnMouseEvent, %state% UseErrorLevel
return

OnKeyDown(ih, VK, SC) {
    Global pressedKeys
    
    keyID := VK . "_" . SC
    
    if (pressedKeys[keyID])
        return 
        
    pressedKeys[keyID] := true
    TryPlaySound()
}

OnKeyUp(ih, VK, SC) {
    Global pressedKeys
    keyID := VK . "_" . SC
    
    pressedKeys.Delete(keyID)
}

OnMouseEvent() {
    TryPlaySound()
}

TryPlaySound() {
    Global playProbability, soundPath, clickIndex
    
    if (soundPath == "")
        return
        
    if (playProbability < 100) {
        Random, rand, 1, 100
        if (rand > playProbability)
            return
    }

    clickIndex := Mod(clickIndex + 1, 60)
    alias := "ClickSound" . clickIndex
    DllCall("winmm.dll\mciSendString", "Str", "close " . alias, "Ptr", 0, "UInt", 0, "Ptr", 0)
    DllCall("winmm.dll\mciSendString", "Str", "open """ . soundPath . """ alias " . alias, "Ptr", 0, "UInt", 0, "Ptr", 0)
    DllCall("winmm.dll\mciSendString", "Str", "play " . alias, "Ptr", 0, "UInt", 0, "Ptr", 0)
}
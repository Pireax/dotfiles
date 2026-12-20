/*

    Keyboard LED control for AutoHotkey_V2
        http://www.autohotkey.com/forum/viewtopic.php?p=468000#468000

    KeyboardLED(LEDvalue, "Cmd", Kbd)
        LEDvalue  - ScrollLock=1, NumLock=2, CapsLock=4
        Cmd       - on/off/switch
        Kbd       - index of keyboard (probably 0 or 2)

*/

KeyboardLED(LEDvalue, Cmd, Kbd:=0)
{
  static h_devices := Map()
  loop 10 {
    if h_devices.Get(Kbd, 0)
      break
    fn := SetUnicodeStr("\Device\KeyboardClass" Kbd)
    h_devices[Kbd] := NtCreateFile(fn, 0+0x00000100+0x00000080+0x00100000, 1, 1, 0x00000040+0x00000020, 0)
  }
  
  if Cmd= "switch"  ;switches every LED according to LEDvalue
   KeyLED:= LEDvalue
  else if Cmd= "on"  ;forces all choosen LED's to ON (LEDvalue= 0 ->LED's according to keystate)
   KeyLED:= LEDvalue | (GetKeyState("ScrollLock", "T") + 2*GetKeyState("NumLock", "T") + 4*GetKeyState("CapsLock", "T"))
  else if Cmd= "off"  ;forces all choosen LED's to OFF (LEDvalue= 0 ->LED's according to keystate)
    {
    LEDvalue:= LEDvalue ^ 7
    KeyLED:= LEDvalue & (GetKeyState("ScrollLock", "T") + 2*GetKeyState("NumLock", "T") + 4*GetKeyState("CapsLock", "T"))
    }
  
  success := DllCall("DeviceIoControl"
              ,  "ptr", h_devices[Kbd]
              , "uint", CTL_CODE( 0x0000000b     ; FILE_DEVICE_KEYBOARD
                        , 2
                        , 0             ; METHOD_BUFFERED
                        , 0  )          ; FILE_ANY_ACCESS
              , "int*", KeyLED << 16
              , "uint", 4
              ,  "ptr", 0
              , "uint", 0
              ,  "ptr*", output_actual := 0
              ,  "ptr", 0 )
  
  ;NtCloseFile(h_device)
  return success
}

CTL_CODE( p_device_type, p_function, p_method, p_access )
{
  Return ( p_device_type << 16 ) | ( p_access << 14 ) | ( p_function << 2 ) | p_method
}

NtCreateFile(wfilename,desiredaccess,sharemode,createdist,flags,fattribs)
{
  objattrib := Buffer(6*A_PtrSize)
  io := Buffer(2*A_PtrSize)
  pus := Buffer(2*A_PtrSize)
  DllCall("ntdll\RtlInitUnicodeString","ptr",pus,"ptr",wfilename)
  NumPut("UInt", 6*A_PtrSize, objattrib, 0) ; OBJECT_ATTRIBUTES.Length
  NumPut("UPtr", pus.ptr, objattrib, 2*A_PtrSize) ; OBJECT_ATTRIBUTES.ObjectName
  fh := 0
  status:=DllCall("ntdll\ZwCreateFile", "ptr*", &fh, "UInt", desiredaccess, "ptr",objattrib
                  ,"ptr",io,"ptr",0,"UInt",fattribs,"UInt",sharemode,"UInt",createdist
                  ,"UInt",flags,"ptr",0,"UInt",0, "UInt")
  return fh
}

NtCloseFile(handle)
{
  return DllCall("ntdll\ZwClose","ptr",handle)
}

SetUnicodeStr(str_)
{
  out := Buffer(2 * StrPut(str_, "utf-16"))
  StrPut(str_, out.ptr, "utf-16")
  return out
}
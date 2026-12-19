;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

; <summary>
; MinI
; </summary>
; <param name="a">integer</param>
; <param name="b">integer</param>
; <returns>Returns integer.</returns>
Procedure.i MinI(a.i, b.i)
  If a < b
    ProcedureReturn a
  EndIf

  ProcedureReturn b
EndProcedure

; <summary>
; MaxI
; </summary>
; <param name="a">integer</param>
; <param name="b">integer</param>
; <returns>Returns integer.</returns>
Procedure.i MaxI(a.i, b.i)
  If a > b
    ProcedureReturn a
  EndIf

  ProcedureReturn b
EndProcedure

; <summary>
; ClampI
; </summary>
; <param name="v">integer</param>
; <param name="lo">integer</param>
; <param name="hi">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ClampI(v.i, lo.i, hi.i)
  If v < lo
    ProcedureReturn lo
  EndIf

  If v > hi
    ProcedureReturn hi
  EndIf

  ProcedureReturn v
EndProcedure

; <summary>
; EaseOutQuad100
; </summary>
; <param name="t">integer</param>
; <returns>Returns integer.</returns>
Procedure.i EaseOutQuad100(t.i)
  Protected u.i

  If t <= 0 : ProcedureReturn 0 : EndIf
  If t >= 100 : ProcedureReturn 100 : EndIf

  u = 100 - t

  ProcedureReturn 100 - (u * u) / 100
EndProcedure

; <summary>
; EaseInQuad100
; </summary>
; <param name="t">integer</param>
; <returns>Returns integer.</returns>
Procedure.i EaseInQuad100(t.i)
  If t <= 0 : ProcedureReturn 0 : EndIf
  If t >= 100 : ProcedureReturn 100 : EndIf

  ProcedureReturn (t * t) / 100
EndProcedure

; <summary>
; SoundFilePath
; Resolve WAV next to executable (Output/) or ./Sound (IDE compile dir).
; </summary>
; <returns>Returns string.</returns>
Procedure.s SoundFilePath(fileName.s)
  Protected localPath.s = soundPath + fileName
  Protected exePath.s = GetPathPart(ProgramFilename()) + "Sound/" + fileName

  If FileSize(exePath) >= 0
    ProcedureReturn exePath
  EndIf

  If FileSize(localPath) >= 0
    ProcedureReturn localPath
  EndIf

  ProcedureReturn ""
EndProcedure

; <summary>
; LoadGameSounds
; Skip missing files (common on Linux when cwd differs from the binary dir).
; </summary>
Procedure LoadGameSounds()
  Protected p.s

  p = SoundFilePath("100.wav")
  If p <> "" : LoadSound(#SOUND_MOVE, p) : EndIf
  p = SoundFilePath("101.wav")
  If p <> "" : LoadSound(#SOUND_ROTATE, p) : EndIf
  p = SoundFilePath("102.wav")
  If p <> "" : LoadSound(#SOUND_LOCK, p) : EndIf
  p = SoundFilePath("103.wav")
  If p <> "" : LoadSound(#SOUND_CLEAR, p) : EndIf
  p = SoundFilePath("104.wav")
  If p <> "" : LoadSound(#SOUND_TETRIS, p) : EndIf
  p = SoundFilePath("105.wav")
  If p <> "" : LoadSound(#SOUND_HOLD, p) : EndIf
  p = SoundFilePath("106.wav")
  If p <> "" : LoadSound(#SOUND_LEVELUP, p) : EndIf
  p = SoundFilePath("200.wav")
  If p <> "" : LoadSound(#SOUND_GAMEOVER, p) : EndIf

  soundSystemReady = #True
EndProcedure

; <summary>
; PlaySoundSafe
; </summary>
; <param name="soundId">integer</param>
; <returns>Returns void.</returns>
Procedure PlaySoundSafe(soundId.i)
  If soundEnabled = #False Or replayPlaying Or soundSystemReady = #False
    ProcedureReturn
  EndIf

  If IsSound(soundId) <> 0
    PlaySound(soundId)
  EndIf
EndProcedure

; <summary>
; ClearKindText
; </summary>
; <param name="n">integer</param>
; <param name="tspin">integer</param>
; <returns>Returns string.</returns>
Procedure.s ClearKindText(n.i, tspin.i)
  Protected t.s

  If tspin = #TSPIN_FULL
    Select n
      Case 0 : t = "T-SPIN"
      Case 1 : t = "T-SPIN SINGLE"
      Case 2 : t = "T-SPIN DOUBLE"
      Case 3 : t = "T-SPIN TRIPLE"
      Default : t = "T-SPIN"
    EndSelect
  ElseIf tspin = #TSPIN_MINI
    Select n
      Case 0 : t = "T-SPIN MINI"
      Case 1 : t = "T-SPIN MINI SINGLE"
      Case 2 : t = "T-SPIN MINI DOUBLE"
      Default : t = "T-SPIN MINI"
    EndSelect
  Else
    Select n
      Case 1 : t = "SINGLE"
      Case 2 : t = "DOUBLE"
      Case 3 : t = "TRIPLE"
      Case 4 : t = "TETRIS"
      Default : t = ""
    EndSelect
  EndIf

  ProcedureReturn t
EndProcedure

; <summary>
; UpdateStatus
; </summary>
Procedure UpdateStatus()
  Protected msg.s

  Select gameState
    Case #STATE_PLAYING, #STATE_SPAWNWAIT
      msg = "Level " + Str(level + 1)
      If backToBack
        msg + "  B2B"
      EndIf
      If comboCount > 0
        msg + "  Combo x" + Str(comboCount)
      EndIf
      SetGadgetText(#LBL_STATUS, msg)
    Case #STATE_PAUSED
      SetGadgetText(#LBL_STATUS, "Paused")
    Case #STATE_LINECLEAR, #STATE_LINEFALL
      If clearMsg <> ""
        SetGadgetText(#LBL_STATUS, clearMsg)
      Else
        SetGadgetText(#LBL_STATUS, "Line Clear")
      EndIf
    Case #STATE_GAMEOVER
      SetGadgetText(#LBL_STATUS, "Game Over — Score " + Str(score))
  EndSelect
EndProcedure

; <summary>
; LoadUIFont
; </summary>
Procedure LoadUIFont()
  uiFont = LoadFont(#PB_Any, "Microsoft JhengHei UI", 12, #PB_Font_HighQuality)

  If uiFont = 0
    uiFont = LoadFont(#PB_Any, "Microsoft JhengHei", 12, #PB_Font_HighQuality)
  EndIf

  If uiFont = 0
    uiFont = LoadFont(#PB_Any, "Segoe UI", 12, #PB_Font_HighQuality)
  EndIf

  If uiFont = 0
    uiFont = LoadFont(#PB_Any, "Noto Sans CJK TC", 12, #PB_Font_HighQuality)
  EndIf

  If uiFont = 0
    uiFont = LoadFont(#PB_Any, "Ubuntu", 12, #PB_Font_HighQuality)
  EndIf

  If uiFont = 0
    uiFont = LoadFont(#PB_Any, "DejaVu Sans", 12, #PB_Font_HighQuality)
  EndIf

  If uiFont = 0
    uiFont = LoadFont(#PB_Any, "Sans", 12, #PB_Font_HighQuality)
  EndIf

  If uiFont
    SetGadgetFont(#BTN_RESTART, FontID(uiFont))
    SetGadgetFont(#BTN_PAUSE, FontID(uiFont))
    SetGadgetFont(#BTN_SETTINGS, FontID(uiFont))
    SetGadgetFont(#BTN_RECORDS, FontID(uiFont))
    SetGadgetFont(#CHK_SOUND, FontID(uiFont))
    SetGadgetFont(#CHK_MUSIC, FontID(uiFont))
    SetGadgetFont(#LBL_VERSION, FontID(uiFont))
    SetGadgetFont(#LBL_HELP, FontID(uiFont))
  EndIf

  statusFont = LoadFont(#PB_Any, "Microsoft JhengHei UI", 14, #PB_Font_HighQuality | #PB_Font_Bold)

  If statusFont = 0
    statusFont = LoadFont(#PB_Any, "Microsoft JhengHei", 14, #PB_Font_HighQuality | #PB_Font_Bold)
  EndIf

  If statusFont = 0
    statusFont = LoadFont(#PB_Any, "Segoe UI", 14, #PB_Font_HighQuality | #PB_Font_Bold)
  EndIf

  If statusFont = 0
    statusFont = LoadFont(#PB_Any, "Ubuntu", 14, #PB_Font_HighQuality | #PB_Font_Bold)
  EndIf

  If statusFont = 0
    statusFont = LoadFont(#PB_Any, "DejaVu Sans", 14, #PB_Font_HighQuality | #PB_Font_Bold)
  EndIf

  If statusFont
    SetGadgetFont(#LBL_STATUS, FontID(statusFont))
  EndIf

  panelFont = LoadFont(#PB_Any, "Consolas", 14, #PB_Font_HighQuality | #PB_Font_Bold)
  
  If panelFont = 0
    panelFont = LoadFont(#PB_Any, "Cascadia Mono", 14, #PB_Font_HighQuality | #PB_Font_Bold)
  EndIf

  If panelFont = 0
    panelFont = LoadFont(#PB_Any, "Courier New", 14, #PB_Font_HighQuality | #PB_Font_Bold)
  EndIf
EndProcedure

; <summary>
; PrefsFilePath
; </summary>
Procedure.s PrefsFilePath()
  ProcedureReturn GetPathPart(ProgramFilename()) + #PREF_FILENAME
EndProcedure

; <summary>
; LoadPrefs
; </summary>
Procedure LoadPrefs()
  If OpenPreferences(PrefsFilePath()) = 0
    ProcedureReturn
  EndIf

  PreferenceGroup("Audio")
  soundEnabled = ReadPreferenceInteger("Enabled", 1)
  musicEnabled = ReadPreferenceInteger("MusicEnabled", 1)
  musicVolume = ReadPreferenceInteger("MusicVolume", #MUSIC_VOLUME_DEFAULT)

  PreferenceGroup("Score")
  highScore = ReadPreferenceInteger("HighScore", 0)

  PreferenceGroup("Input")
  dasDelayMs = ReadPreferenceInteger("DasDelay", #DAS_DELAY_DEFAULT)
  dasRepeatMs = ReadPreferenceInteger("DasRepeat", #DAS_REPEAT_DEFAULT)

  ClosePreferences()

  If soundEnabled <> 0
    soundEnabled = #True
  Else
    soundEnabled = #False
  EndIf

  If musicEnabled <> 0
    musicEnabled = #True
  Else
    musicEnabled = #False
  EndIf

  If highScore < 0
    highScore = 0
  EndIf

  musicVolume = ClampI(musicVolume, 0, 100)
  dasDelayMs = ClampI(dasDelayMs, 80, 400)
  dasRepeatMs = ClampI(dasRepeatMs, 16, 120)
EndProcedure

; <summary>
; ApplyPrefsToUi
; </summary>
Procedure ApplyPrefsToUi()
  SetGadgetState(#CHK_SOUND, soundEnabled)
  SyncMusicUi()
EndProcedure

; <summary>
; SavePrefs
; </summary>
Procedure SavePrefs()
  If IsGadget(#CHK_SOUND)
    soundEnabled = GetGadgetState(#CHK_SOUND)
  EndIf

  If IsGadget(#CHK_MUSIC) And musicLoaded
    musicEnabled = GetGadgetState(#CHK_MUSIC)
  EndIf

  If soundEnabled <> 0
    soundEnabled = #True
  Else
    soundEnabled = #False
  EndIf

  If musicEnabled <> 0
    musicEnabled = #True
  Else
    musicEnabled = #False
  EndIf

  musicVolume = ClampI(musicVolume, 0, 100)
  dasDelayMs = ClampI(dasDelayMs, 80, 400)
  dasRepeatMs = ClampI(dasRepeatMs, 16, 120)

  If CreatePreferences(PrefsFilePath()) = 0
    ProcedureReturn
  EndIf

  PreferenceGroup("Audio")
  WritePreferenceInteger("Enabled", soundEnabled)
  WritePreferenceInteger("MusicEnabled", musicEnabled)
  WritePreferenceInteger("MusicVolume", musicVolume)

  PreferenceGroup("Score")
  WritePreferenceInteger("HighScore", highScore)

  PreferenceGroup("Input")
  WritePreferenceInteger("DasDelay", dasDelayMs)
  WritePreferenceInteger("DasRepeat", dasRepeatMs)

  ClosePreferences()
EndProcedure

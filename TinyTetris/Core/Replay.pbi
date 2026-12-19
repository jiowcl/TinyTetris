;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

; <summary>
; ReplayFilePath
; Last finished run (overwritten each game over).
; </summary>
Procedure.s ReplayFilePath()
  ProcedureReturn GetPathPart(ProgramFilename()) + "TinyTetris_last.replay"
EndProcedure

; <summary>
; ReplayBeginRecording
; </summary>
Procedure ReplayBeginRecording()
  replayRecording = #True
  replayPlaying = #False
  replayCount = 0
  replayIndex = 0
  replayHasFile = #False
EndProcedure

; <summary>
; RecordReplayEvent
; Append one input event at the current SessionNow() time.
; </summary>
Procedure RecordReplayEvent(code.i)
  If replayRecording = #False Or replayPlaying
    ProcedureReturn
  EndIf

  If replayCount >= #REPLAY_MAX_EVENTS
    ProcedureReturn
  EndIf

  replayTime(replayCount) = SessionNow()
  replayCode(replayCount) = code
  replayCount + 1
EndProcedure

; <summary>
; ReplaySaveFile
; Text format: header + "timeMs,CODE" lines.
; </summary>
Procedure ReplaySaveFile()
  Protected f.i
  Protected i.i
  Protected codeName.s

  If replayCount <= 0
    ProcedureReturn
  EndIf

  f = CreateFile(#PB_Any, ReplayFilePath())
  If f = 0
    ProcedureReturn
  EndIf

  WriteStringN(f, "; TinyTetris replay " + #APP_VERSION$)
  WriteStringN(f, "Seed=" + Str(sessionSeed))
  WriteStringN(f, "Das=" + Str(dasDelayMs))
  WriteStringN(f, "Arr=" + Str(dasRepeatMs))
  WriteStringN(f, "Score=" + Str(lastScore))
  WriteStringN(f, "Lines=" + Str(lastLines))
  WriteStringN(f, "Events=" + Str(replayCount))

  For i = 0 To replayCount - 1
    Select replayCode(i)
      Case #REPLAY_LEFT : codeName = "LEFT"
      Case #REPLAY_RIGHT : codeName = "RIGHT"
      Case #REPLAY_ROT_CW : codeName = "ROT_CW"
      Case #REPLAY_ROT_CCW : codeName = "ROT_CCW"
      Case #REPLAY_SOFT : codeName = "SOFT"
      Case #REPLAY_HARD : codeName = "HARD"
      Case #REPLAY_HOLD : codeName = "HOLD"
      Default : codeName = "?"
    EndSelect
    WriteStringN(f, Str(replayTime(i)) + "," + codeName)
  Next

  CloseFile(f)
  replayHasFile = #True
EndProcedure

; <summary>
; ReplayLoadFile
; </summary>
Procedure.b ReplayLoadFile()
  Protected f.i
  Protected line.s, key.s, val.s
  Protected p.i
  Protected codeName.s
  Protected seedOk.i = #False

  replayCount = 0
  replayHasFile = #False
  sessionSeed = -1

  If ReadFile(f, ReplayFilePath()) = 0
    ProcedureReturn #False
  EndIf

  While Eof(f) = 0
    line = Trim(ReadString(f))
    If line = "" Or Left(line, 1) = ";"
      Continue
    EndIf

    p = FindString(line, "=")
    If p > 0
      key = UCase(Trim(Left(line, p - 1)))
      val = Trim(Mid(line, p + 1))
      Select key
        Case "SEED"
          sessionSeed = Val(val)
          seedOk = #True
        Case "DAS" : dasDelayMs = Val(val)
        Case "ARR" : dasRepeatMs = Val(val)
      EndSelect
      Continue
    EndIf

    p = FindString(line, ",")
    If p <= 0
      Continue
    EndIf

    If replayCount >= #REPLAY_MAX_EVENTS
      Break
    EndIf

    replayTime(replayCount) = Val(Left(line, p - 1))
    codeName = UCase(Trim(Mid(line, p + 1)))

    Select codeName
      Case "LEFT" : replayCode(replayCount) = #REPLAY_LEFT
      Case "RIGHT" : replayCode(replayCount) = #REPLAY_RIGHT
      Case "ROT_CW" : replayCode(replayCount) = #REPLAY_ROT_CW
      Case "ROT_CCW" : replayCode(replayCount) = #REPLAY_ROT_CCW
      Case "SOFT" : replayCode(replayCount) = #REPLAY_SOFT
      Case "HARD" : replayCode(replayCount) = #REPLAY_HARD
      Case "HOLD" : replayCode(replayCount) = #REPLAY_HOLD
      Default
        Continue
    EndSelect

    replayCount + 1
  Wend

  CloseFile(f)

  If replayCount > 0 And seedOk
    replayHasFile = #True
    ProcedureReturn #True
  EndIf

  ProcedureReturn #False
EndProcedure

; <summary>
; ReplayApplyEvent
; Inject one recorded input (no sound during replay).
; </summary>
Procedure ReplayApplyEvent(code.i)
  Select code
    Case #REPLAY_LEFT
      TryMove(-1, 0)
    Case #REPLAY_RIGHT
      TryMove(1, 0)
    Case #REPLAY_ROT_CW
      TryRotate(1)
    Case #REPLAY_ROT_CCW
      TryRotate(-1)
    Case #REPLAY_SOFT
      SoftDropStep()
    Case #REPLAY_HARD
      HardDrop()
    Case #REPLAY_HOLD
      HoldPiece()
  EndSelect
EndProcedure

; <summary>
; ReplayTick
; Fire due events based on virtual SessionNow().
; </summary>
Procedure ReplayTick()
  If replayPlaying = #False
    ProcedureReturn
  EndIf

  While replayIndex < replayCount
    If replayTime(replayIndex) > SessionNow()
      Break
    EndIf
    ReplayApplyEvent(replayCode(replayIndex))
    replayIndex + 1
  Wend
EndProcedure

; <summary>
; StartReplayPlayback
; Load last replay and re-simulate with muted recording.
; </summary>
Procedure StartReplayPlayback()
  If ReplayLoadFile() = #False
    MessageRequester("Replay", "No replay file found. Finish a game first.", 0)
    ProcedureReturn
  EndIf

  CloseRecordsPanel()
  StopBgm()
  SetGadgetText(#BTN_PAUSE, "Pause")

  replayPlaying = #True
  replayRecording = #False
  replayIndex = 0
  SessionResetClock()

  RandomSeed(sessionSeed)
  InitGameCore()
  DrawBoard()
  FocusCanvas()
EndProcedure

; <summary>
; StopReplayPlayback
; </summary>
Procedure StopReplayPlayback()
  replayPlaying = #False
  replayIndex = 0
EndProcedure
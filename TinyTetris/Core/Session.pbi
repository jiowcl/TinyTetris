;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

; <summary>
; SessionNow
; Monotonic game clock (ms) for gravity, lock delay, replay timestamps, and FX during play/replay.
; Paused time is excluded from live play; replay uses a virtual clock advanced in GameTick.
; </summary>
Procedure.i SessionNow()
  If replayPlaying
    ProcedureReturn replayClockMs
  EndIf

  ProcedureReturn ElapsedMilliseconds() - sessionStartMs - sessionPauseAccum
EndProcedure

; <summary>
; SessionClockTick
; Advance virtual clock while replaying (called once per main loop iteration).
; </summary>
Procedure SessionClockTick()
  If replayPlaying = #False
    ProcedureReturn
  EndIf

  replayClockMs + 10
EndProcedure

; <summary>
; SessionOnPauseStart
; </summary>
Procedure SessionOnPauseStart()
  If replayPlaying
    ProcedureReturn
  EndIf

  sessionPauseAnchor = ElapsedMilliseconds()
EndProcedure

; <summary>
; SessionOnPauseEnd
; </summary>
Procedure SessionOnPauseEnd()
  If replayPlaying Or sessionPauseAnchor = 0
    ProcedureReturn
  EndIf

  sessionPauseAccum + ElapsedMilliseconds() - sessionPauseAnchor
  sessionPauseAnchor = 0
EndProcedure

; <summary>
; SessionResetClock
; Call at the start of a new live game or replay run.
; </summary>
Procedure SessionResetClock()
  sessionStartMs = ElapsedMilliseconds()
  sessionPauseAccum = 0
  sessionPauseAnchor = 0
  replayClockMs = 0
EndProcedure
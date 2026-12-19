;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

; <summary>
; StatsResetSession
; Clear per-game counters at InitGame / RestartGame.
; </summary>
Procedure StatsResetSession()
  statPieces.i = 0
  statTetris.i = 0
  statTSpinFull.i = 0
  statTSpinMini.i = 0
  statMaxCombo.i = 0
  statB2B.i = 0
  statHolds.i = 0
  statHardDrops.i = 0
  statPlayMs.i = 0
  statFinished.i = #False
EndProcedure

; <summary>
; StatsOnLock
; Count one locked piece.
; </summary>
Procedure StatsOnLock()
  statPieces + 1
EndProcedure

; <summary>
; StatsOnHold
; </summary>
Procedure StatsOnHold()
  statHolds + 1
EndProcedure

; <summary>
; StatsOnHardDrop
; </summary>
Procedure StatsOnHardDrop()
  statHardDrops + 1
EndProcedure

; <summary>
; StatsOnClear
; Update line / T-Spin / combo / B2B counters after AwardClear.
; </summary>
Procedure StatsOnClear(n.i, tspin.i, usedB2B.i, comboBefore.i)
  If n = 4
    statTetris + 1
  EndIf

  If tspin = #TSPIN_FULL
    statTSpinFull + 1
  ElseIf tspin = #TSPIN_MINI
    statTSpinMini + 1
  EndIf

  If comboBefore > statMaxCombo
    statMaxCombo = comboBefore
  EndIf

  If usedB2B
    statB2B + 1
  EndIf
EndProcedure

; <summary>
; StatsFinalizeSession
; Snapshot session into lastSession* for UI / leaderboard (called from FinishGame).
; </summary>
Procedure StatsFinalizeSession()
  statPlayMs = SessionNow()
  statFinished = #True

  lastScore = score
  lastLines = lines
  lastLevel = level
  lastStatPieces = statPieces
  lastStatTetris = statTetris
  lastStatTSpinFull = statTSpinFull
  lastStatTSpinMini = statTSpinMini
  lastStatMaxCombo = statMaxCombo
  lastStatB2B = statB2B
  lastStatHolds = statHolds
  lastStatHardDrops = statHardDrops
  lastStatPlayMs = statPlayMs
EndProcedure

; <summary>
; StatsSessionSummary
; Multi-line text for Records window / overlays.
; </summary>
Procedure.s StatsSessionSummary()
  Protected m.s

  If statFinished = #False And gameState <> #STATE_GAMEOVER
    ProcedureReturn "No finished run yet."
  EndIf

  m = "Score " + Str(lastScore) + "  Lines " + Str(lastLines) + "  Lv " + Str(lastLevel + 1) + #CRLF$
  m + "Time " + Str(lastStatPlayMs / 1000) + "s  Pieces " + Str(lastStatPieces) + #CRLF$
  m + "Tetris " + Str(lastStatTetris) + "  T-Spin " + Str(lastStatTSpinFull) + "  Mini " + Str(lastStatTSpinMini) + #CRLF$
  m + "Max Combo " + Str(lastStatMaxCombo) + "  B2B " + Str(lastStatB2B) + #CRLF$
  m + "Hold " + Str(lastStatHolds) + "  Hard drop " + Str(lastStatHardDrops)

  ProcedureReturn m
EndProcedure
; IDE Options = PureBasic 6.50 (Windows - x64)
; CursorPosition = 94
; FirstLine = 70
; Folding = --
; Optimizer
; EnableAsm
; EnableXP
; DPIAware
; DllProtection
; EnableOnError
; DisableDebugger
; CompileSourceDirectory
; Compiler = PureBasic 6.41 - C Backend (Windows - x64)
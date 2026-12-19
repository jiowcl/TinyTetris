;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

; <summary>
; LeaderboardFilePath
; </summary>
Procedure.s LeaderboardFilePath()
  ProcedureReturn GetPathPart(ProgramFilename()) + "TinyTetris_board.ini"
EndProcedure

; <summary>
; LeaderboardFormatDate
; </summary>
Procedure.s LeaderboardFormatDate()
  ProcedureReturn FormatDate("%yyyy-%mm-%dd %hh:%ii", Date())
EndProcedure

; <summary>
; LeaderboardShiftDown
; Move entries i..count-2 into i+1..count-1.
; </summary>
Procedure LeaderboardShiftDown(fromIdx.i, lastIdx.i)
  Protected i.i

  For i = lastIdx To fromIdx Step -1
    boardScore(i + 1) = boardScore(i)
    boardLines(i + 1) = boardLines(i)
    boardLevel(i + 1) = boardLevel(i)
    boardTimeMs(i + 1) = boardTimeMs(i)
    boardTSpin(i + 1) = boardTSpin(i)
    boardTetris(i + 1) = boardTetris(i)
    boardCombo(i + 1) = boardCombo(i)
    boardDate$(i + 1) = boardDate$(i)
  Next
EndProcedure

; <summary>
; LeaderboardWriteSlot
; </summary>
Procedure LeaderboardWriteSlot(idx.i)
  boardScore(idx) = lastScore
  boardLines(idx) = lastLines
  boardLevel(idx) = lastLevel
  boardTimeMs(idx) = lastStatPlayMs
  boardTSpin(idx) = lastStatTSpinFull + lastStatTSpinMini
  boardTetris(idx) = lastStatTetris
  boardCombo(idx) = lastStatMaxCombo
  boardDate$(idx) = LeaderboardFormatDate()
EndProcedure

; <summary>
; LeaderboardLoad
; </summary>
Procedure LeaderboardLoad()
  Protected i.i, g.i

  boardEntryCount = 0
  For i = 0 To #LEADERBOARD_MAX - 1
    boardScore(i) = 0
    boardLines(i) = 0
    boardLevel(i) = 0
    boardTimeMs(i) = 0
    boardDate$(i) = ""
    boardTSpin(i) = 0
    boardTetris(i) = 0
    boardCombo(i) = 0
  Next

  If OpenPreferences(LeaderboardFilePath()) = 0
    ProcedureReturn
  EndIf

  PreferenceGroup("Board")
  boardEntryCount = ReadPreferenceInteger("Count", 0)
  boardEntryCount = ClampI(boardEntryCount, 0, #LEADERBOARD_MAX)

  For i = 0 To boardEntryCount - 1
    g = i + 1
    boardScore(i) = ReadPreferenceInteger("S" + Str(g), 0)
    boardLines(i) = ReadPreferenceInteger("L" + Str(g), 0)
    boardLevel(i) = ReadPreferenceInteger("V" + Str(g), 0)
    boardTimeMs(i) = ReadPreferenceInteger("T" + Str(g), 0)
    boardTSpin(i) = ReadPreferenceInteger("TS" + Str(g), 0)
    boardTetris(i) = ReadPreferenceInteger("TT" + Str(g), 0)
    boardCombo(i) = ReadPreferenceInteger("C" + Str(g), 0)
    boardDate$(i) = ReadPreferenceString("D" + Str(g), "")
  Next

  ClosePreferences()
EndProcedure

; <summary>
; LeaderboardSave
; </summary>
Procedure LeaderboardSave()
  Protected i.i, g.i

  boardEntryCount = ClampI(boardEntryCount, 0, #LEADERBOARD_MAX)

  If CreatePreferences(LeaderboardFilePath()) = 0
    ProcedureReturn
  EndIf

  PreferenceGroup("Board")
  WritePreferenceInteger("Count", boardEntryCount)

  For i = 0 To boardEntryCount - 1
    g = i + 1
    WritePreferenceInteger("S" + Str(g), boardScore(i))
    WritePreferenceInteger("L" + Str(g), boardLines(i))
    WritePreferenceInteger("V" + Str(g), boardLevel(i))
    WritePreferenceInteger("T" + Str(g), boardTimeMs(i))
    WritePreferenceInteger("TS" + Str(g), boardTSpin(i))
    WritePreferenceInteger("TT" + Str(g), boardTetris(i))
    WritePreferenceInteger("C" + Str(g), boardCombo(i))
    WritePreferenceString("D" + Str(g), boardDate$(i))
  Next

  ClosePreferences()
EndProcedure

; <summary>
; LeaderboardTryAdd
; Insert last finished run; keeps top N sorted by score.
; </summary>
Procedure LeaderboardTryAdd()
  Protected i.i
  Protected insertIdx.i = -1
  Protected shiftLast.i

  If statFinished = #False Or replayPlaying
    ProcedureReturn
  EndIf

  If lastScore <= 0
    ProcedureReturn
  EndIf

  For i = 0 To boardEntryCount - 1
    If lastScore >= boardScore(i)
      insertIdx = i
      Break
    EndIf
  Next

  If insertIdx = -1
    If boardEntryCount < #LEADERBOARD_MAX
      insertIdx = boardEntryCount
      boardEntryCount + 1
    ElseIf lastScore > boardScore(#LEADERBOARD_MAX - 1)
      insertIdx = #LEADERBOARD_MAX - 1
    Else
      ProcedureReturn
    EndIf
    LeaderboardWriteSlot(insertIdx)
    LeaderboardSave()
    ProcedureReturn
  EndIf

  If boardEntryCount < #LEADERBOARD_MAX
    boardEntryCount + 1
    shiftLast = boardEntryCount - 2
  Else
    shiftLast = #LEADERBOARD_MAX - 2
  EndIf

  If shiftLast >= insertIdx
    LeaderboardShiftDown(insertIdx, shiftLast)
  EndIf

  LeaderboardWriteSlot(insertIdx)
  LeaderboardSave()
EndProcedure

; <summary>
; LeaderboardListText
; Plain-text table for the Records window.
; </summary>
Procedure.s LeaderboardListText()
  Protected i.i
  Protected line.s
  Protected out.s

  If boardEntryCount = 0
    ProcedureReturn "No scores yet." + #CRLF$ + "Finish a game to enter the board."
  EndIf

  out = " #   Score    Lines  Lv   T-Spin  Tetris  Combo  Time" + #CRLF$

  For i = 0 To boardEntryCount - 1
    line = Str(i + 1) + ".  "
    line + Str(boardScore(i)) + "  "
    line + Str(boardLines(i)) + "  "
    line + Str(boardLevel(i) + 1) + "  "
    line + Str(boardTSpin(i)) + "  "
    line + Str(boardTetris(i)) + "  "
    line + Str(boardCombo(i)) + "  "
    line + Str(boardTimeMs(i) / 1000) + "s"
    If boardDate$(i) <> ""
      line + "  " + boardDate$(i)
    EndIf
    out + line + #CRLF$
  Next

  ProcedureReturn out
EndProcedure
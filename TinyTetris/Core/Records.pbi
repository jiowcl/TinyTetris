;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

; <summary>
; RefreshRecordsPanel
; </summary>
Procedure RefreshRecordsPanel()
  If IsGadget(#TXT_RECORDS_BOARD) = 0
    ProcedureReturn
  EndIf

  SetGadgetText(#TXT_RECORDS_BOARD, LeaderboardListText())
  SetGadgetText(#TXT_RECORDS_LAST, StatsSessionSummary())

  If replayHasFile
    DisableGadget(#BTN_RECORDS_REPLAY, #False)
  Else
    If FileSize(ReplayFilePath()) > 0
      replayHasFile = #True
      DisableGadget(#BTN_RECORDS_REPLAY, #False)
    Else
      DisableGadget(#BTN_RECORDS_REPLAY, #True)
    EndIf
  EndIf
EndProcedure

; <summary>
; CloseRecordsPanel
; </summary>
Procedure CloseRecordsPanel()
  If IsWindow(#WIN_RECORDS)
    CloseWindow(#WIN_RECORDS)
  EndIf
  recordsOpen = #False
  FocusCanvas()
EndProcedure

; <summary>
; OpenRecordsPanel
; Leaderboard + last-run stats + replay launcher.
; </summary>
Procedure OpenRecordsPanel()
  If recordsOpen And IsWindow(#WIN_RECORDS)
    RefreshRecordsPanel()
    SetActiveWindow(#WIN_RECORDS)
    ProcedureReturn
  EndIf

  LeaderboardLoad()

  If OpenWindow(#WIN_RECORDS, #PB_Ignore, #PB_Ignore, 420, 480, "Records", #PB_Window_SystemMenu | #PB_Window_Tool | #PB_Window_WindowCentered, WindowID(#WIN_MAIN))
    TextGadget(#PB_Any, 15, 12, 200, 18, "Leaderboard (Top " + Str(#LEADERBOARD_MAX) + ")")
    TextGadget(#TXT_RECORDS_BOARD, 15, 32, 390, 180, "")

    TextGadget(#PB_Any, 15, 218, 200, 18, "Last finished run")
    TextGadget(#TXT_RECORDS_LAST, 15, 238, 390, 88, "")

    ButtonGadget(#BTN_RECORDS_REPLAY, 15, 338, 180, 32, "Play Last Replay")
    ButtonGadget(#BTN_RECORDS_CLOSE, 225, 338, 180, 32, "Close")

    TextGadget(#PB_Any, 15, 382, 390, 60, "Replay uses input log + RNG seed (TinyTetris_last.replay). Pause the game before opening Records.")

    If uiFont
      SetGadgetFont(#TXT_RECORDS_BOARD, FontID(uiFont))
      SetGadgetFont(#TXT_RECORDS_LAST, FontID(uiFont))
      SetGadgetFont(#BTN_RECORDS_REPLAY, FontID(uiFont))
      SetGadgetFont(#BTN_RECORDS_CLOSE, FontID(uiFont))
    EndIf

    RefreshRecordsPanel()
    recordsOpen = #True
  EndIf
EndProcedure
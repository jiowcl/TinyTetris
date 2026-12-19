;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

; <summary>
; FocusCanvas
; </summary>
Procedure FocusCanvas()
  SetActiveGadget(#CANVAS)
EndProcedure

; <summary>
; InitInput
; </summary>
Procedure InitInput()
  Protected i.i = 0

  For i = 0 To #KEY_HELD_MAX - 1
    keyHeld(i) = #False
    shortcutHoldAt(i) = 0
  Next

  keyLeft = 0
  keyRight = 0
  keyDown = 0
  keyLeftPrev = 0
  keyRightPrev = 0
  keyDownPrev = 0
  dasDir = 0
  dasAt = 0
  dasRepeating = #False
  softDropAt = 0
EndProcedure

; <summary>
; ClearHeldKeys
; Prevent stuck inputs after focus loss (Alt-Tab, dialogs).
; </summary>
Procedure ClearHeldKeys()
  Protected i.i

  For i = 0 To #KEY_HELD_MAX - 1
    keyHeld(i) = #False
    shortcutHoldAt(i) = 0
  Next
EndProcedure

; <summary>
; RegisterLinuxWindowShortcuts
; GTK may swallow arrows before Canvas; route via window shortcuts (key-repeat friendly).
; </summary>
Procedure RegisterLinuxWindowShortcuts()
  CompilerIf #PB_Compiler_OS = #PB_OS_Linux
    AddKeyboardShortcut(#WIN_MAIN, #PB_Shortcut_Left, #INPUT_MENU_LEFT)
    AddKeyboardShortcut(#WIN_MAIN, #PB_Shortcut_Right, #INPUT_MENU_RIGHT)
    AddKeyboardShortcut(#WIN_MAIN, #PB_Shortcut_Up, #INPUT_MENU_UP)
    AddKeyboardShortcut(#WIN_MAIN, #PB_Shortcut_Down, #INPUT_MENU_DOWN)
    AddKeyboardShortcut(#WIN_MAIN, #PB_Shortcut_A, #INPUT_MENU_A)
    AddKeyboardShortcut(#WIN_MAIN, #PB_Shortcut_D, #INPUT_MENU_D)
    AddKeyboardShortcut(#WIN_MAIN, #PB_Shortcut_W, #INPUT_MENU_W)
    AddKeyboardShortcut(#WIN_MAIN, #PB_Shortcut_S, #INPUT_MENU_S)
  CompilerEndIf
EndProcedure

; <summary>
; HandleInputMenuShortcut
; </summary>
Procedure HandleInputMenuShortcut(menuId.i)
  Protected k.i

  Select menuId
    Case #INPUT_MENU_LEFT : k = #PB_Key_Left
    Case #INPUT_MENU_RIGHT : k = #PB_Key_Right
    Case #INPUT_MENU_UP : k = #PB_Key_Up
    Case #INPUT_MENU_DOWN : k = #PB_Key_Down
    Case #INPUT_MENU_A : k = #PB_Key_A
    Case #INPUT_MENU_D : k = #PB_Key_D
    Case #INPUT_MENU_W : k = #PB_Key_W
    Case #INPUT_MENU_S : k = #PB_Key_S
    Default
      ProcedureReturn
  EndSelect

  SetKeyHeld(k, #True)
  shortcutHoldAt(k) = SessionNow()
  FocusCanvas()
EndProcedure

; <summary>
; ExpireShortcutHeldKeys
; Synthetic KeyUp when OS stops sending shortcut repeat (Linux menu shortcuts).
; </summary>
Procedure ExpireShortcutHeldKeys()
  CompilerIf #PB_Compiler_OS = #PB_OS_Linux
    Protected i.i
    Protected now.i = SessionNow()

    For i = 0 To #KEY_HELD_MAX - 1
      If shortcutHoldAt(i) > 0
        If now - shortcutHoldAt(i) > 100
          SetKeyHeld(i, #False)
          shortcutHoldAt(i) = 0
        EndIf
      EndIf
    Next
  CompilerEndIf
EndProcedure

; <summary>
; NormalizeKeyCode
; Linux/X11 often reports arrow keys as XK_Left ($FF51) etc. instead of #PB_Key_*.
; </summary>
Procedure.i NormalizeKeyCode(keyCode.i)
  Select keyCode
    Case $FF51, 65361
      ProcedureReturn #PB_Key_Left
    Case $FF52, 65362
      ProcedureReturn #PB_Key_Up
    Case $FF53, 65363
      ProcedureReturn #PB_Key_Right
    Case $FF54, 65364
      ProcedureReturn #PB_Key_Down
    Default
      ProcedureReturn keyCode
  EndSelect
EndProcedure

; <summary>
; SetKeyHeld
; Updated from CanvasGadget KeyDown / KeyUp (windowed play; safe on Linux).
; </summary>
Procedure SetKeyHeld(keyCode.i, down.i)
  keyCode = NormalizeKeyCode(keyCode)

  If keyCode < 0 Or keyCode >= #KEY_HELD_MAX
    ProcedureReturn
  EndIf

  If down
    keyHeld(keyCode) = #True
    shortcutHoldAt(keyCode) = 0
  Else
    keyHeld(keyCode) = #False
    shortcutHoldAt(keyCode) = 0
  EndIf
EndProcedure

; <summary>
; KeyIsDown
; </summary>
Procedure.b KeyIsDown(keyCode.i)
  If keyCode < 0 Or keyCode >= #KEY_HELD_MAX
    ProcedureReturn #False
  EndIf

  ProcedureReturn Bool(keyHeld(keyCode))
EndProcedure

; <summary>
; ShiftIsDown
; </summary>
Procedure.b ShiftIsDown()
  If KeyIsDown(#PB_Key_LeftShift) Or KeyIsDown(#PB_Key_RightShift)
    ProcedureReturn #True
  EndIf

  ProcedureReturn #False
EndProcedure

; <summary>
; HandleKeyTap
; One-shot actions on edge (press).
; </summary>
Procedure HandleKeyTap(keyCode.i)
  If replayPlaying
    ProcedureReturn
  EndIf

  If gameState = #STATE_GAMEOVER
    If keyCode = #PB_Key_R Or keyCode = #PB_Key_Space
      RestartGame()
    EndIf
    If keyCode = #PB_Key_V
      StartReplayPlayback()
    EndIf

    ProcedureReturn
  EndIf

  If keyCode = #PB_Key_P
    TogglePause()
    ProcedureReturn
  EndIf

  If keyCode = #PB_Key_R
    RestartGame()

    ProcedureReturn
  EndIf

  If gameState <> #STATE_PLAYING
    ProcedureReturn
  EndIf

  Select keyCode
    Case #PB_Key_Up, #PB_Key_X, #PB_Key_W
      If TryRotate(1)
        PlaySoundSafe(#SOUND_ROTATE)
        DrawBoard()
      EndIf
    Case #PB_Key_Z
      If TryRotate(-1)
        PlaySoundSafe(#SOUND_ROTATE)
        DrawBoard()
      EndIf
    Case #PB_Key_Space
      HardDrop()
      UpdateStatus()
      DrawBoard()
    Case #PB_Key_C, #PB_Key_LeftShift, #PB_Key_RightShift
      If HoldPiece()
        UpdateStatus()
        DrawBoard()
      EndIf
  EndSelect
EndProcedure

; <summary>
; InputTick
; Poll held keys + DAS for left/right, soft drop.
; </summary>
Procedure InputTick()
  Protected now.i = SessionNow()
  Protected leftDown.i, rightDown.i, downDown.i
  Protected upDown.i, zDown.i, xDown.i, spaceDown.i, cDown.i, shiftDown.i
  Protected pDown.i, rDown.i, vDown.i
  Static upPrev.i, zPrev.i, xPrev.i, spacePrev.i, cPrev.i, shiftPrev.i
  Static pPrev.i, rPrev.i, vPrev.i

  If replayPlaying
    ProcedureReturn
  EndIf

  leftDown = Bool(KeyIsDown(#PB_Key_Left) Or KeyIsDown(#PB_Key_A))
  rightDown = Bool(KeyIsDown(#PB_Key_Right) Or KeyIsDown(#PB_Key_D))
  downDown = Bool(KeyIsDown(#PB_Key_Down) Or KeyIsDown(#PB_Key_S))
  upDown = Bool(KeyIsDown(#PB_Key_Up) Or KeyIsDown(#PB_Key_W))
  zDown = Bool(KeyIsDown(#PB_Key_Z))
  xDown = Bool(KeyIsDown(#PB_Key_X))
  spaceDown = Bool(KeyIsDown(#PB_Key_Space))
  cDown = Bool(KeyIsDown(#PB_Key_C))
  shiftDown = Bool(ShiftIsDown())
  pDown = Bool(KeyIsDown(#PB_Key_P))
  rDown = Bool(KeyIsDown(#PB_Key_R))
  vDown = Bool(KeyIsDown(#PB_Key_V))

  If upDown And upPrev = #False
    If KeyIsDown(#PB_Key_Up)
      HandleKeyTap(#PB_Key_Up)
    Else
      HandleKeyTap(#PB_Key_W)
    EndIf
  EndIf
  If xDown And xPrev = #False : HandleKeyTap(#PB_Key_X) : EndIf
  If zDown And zPrev = #False : HandleKeyTap(#PB_Key_Z) : EndIf
  If spaceDown And spacePrev = #False : HandleKeyTap(#PB_Key_Space) : EndIf
  If cDown And cPrev = #False : HandleKeyTap(#PB_Key_C) : EndIf
  If shiftDown And shiftPrev = #False : HandleKeyTap(#PB_Key_LeftShift) : EndIf
  If pDown And pPrev = #False : HandleKeyTap(#PB_Key_P) : EndIf
  If rDown And rPrev = #False : HandleKeyTap(#PB_Key_R) : EndIf
  If vDown And vPrev = #False : HandleKeyTap(#PB_Key_V) : EndIf

  upPrev = upDown
  zPrev = zDown
  xPrev = xDown
  spacePrev = spaceDown
  cPrev = cDown
  shiftPrev = shiftDown
  pPrev = pDown
  rPrev = rDown
  vPrev = vDown

  If gameState <> #STATE_PLAYING
    keyLeftPrev = leftDown
    keyRightPrev = rightDown
    keyDownPrev = downDown
    ProcedureReturn
  EndIf

  ; Horizontal DAS
  If leftDown And rightDown = #False
    If keyLeftPrev = #False
      If TryMove(-1, 0)
        PlaySoundSafe(#SOUND_MOVE)
        DrawBoard()
      EndIf

      dasDir = -1
      dasAt = now
      dasRepeating = #False
    ElseIf dasDir = -1
      If dasRepeating = #False
        If now - dasAt >= dasDelayMs
          dasRepeating = #True
          dasAt = now

          If TryMove(-1, 0)
            DrawBoard()
          EndIf
        EndIf
      ElseIf now - dasAt >= dasRepeatMs
        dasAt = now
        If TryMove(-1, 0)
          DrawBoard()
        EndIf
      EndIf
    EndIf
  ElseIf rightDown And leftDown = #False
    If keyRightPrev = #False
      If TryMove(1, 0)
        PlaySoundSafe(#SOUND_MOVE)
        DrawBoard()
      EndIf

      dasDir = 1
      dasAt = now
      dasRepeating = #False
    ElseIf dasDir = 1
      If dasRepeating = #False
        If now - dasAt >= dasDelayMs
          dasRepeating = #True
          dasAt = now

          If TryMove(1, 0)
            DrawBoard()
          EndIf
        EndIf
      ElseIf now - dasAt >= dasRepeatMs
        dasAt = now

        If TryMove(1, 0)
          DrawBoard()
        EndIf
      EndIf
    EndIf
  Else
    dasDir = 0
    dasRepeating = #False
  EndIf

  ; Soft drop (faster ARR than sideways)
  If downDown
    If keyDownPrev = #False
      SoftDropStep()
      softDropAt = now
      UpdateStatus()
      DrawBoard()
    ElseIf now - softDropAt >= #SOFT_REPEAT_MS
      softDropAt = now
      SoftDropStep()
      UpdateStatus()
      DrawBoard()
    EndIf
  EndIf

  keyLeftPrev = leftDown
  keyRightPrev = rightDown
  keyDownPrev = downDown

  ExpireShortcutHeldKeys()
EndProcedure

; <summary>
; CanvasGadgetEvent
; </summary>
Procedure CanvasGadgetEvent()
  Protected keyCode.i

  Select EventType()
    Case #PB_EventType_LeftButtonDown, #PB_EventType_RightButtonDown
      FocusCanvas()

    Case #PB_EventType_KeyDown
      keyCode = GetGadgetAttribute(#CANVAS, #PB_Canvas_Key)
      SetKeyHeld(keyCode, #True)

    Case #PB_EventType_KeyUp
      keyCode = GetGadgetAttribute(#CANVAS, #PB_Canvas_Key)
      SetKeyHeld(keyCode, #False)

    Case #PB_EventType_LostFocus
      ClearHeldKeys()
  EndSelect
EndProcedure

; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 49
; FirstLine = 175
; Folding = --
; Optimizer
; EnableAsm
; EnableXP
; DPIAware
; EnableOnError
; DisableDebugger
; CompileSourceDirectory
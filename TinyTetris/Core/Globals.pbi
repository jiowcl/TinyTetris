;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------
; Shared runtime state for board simulation, session clock, replay buffer, and leaderboard.

Global Dim field.i(#FIELD_W - 1, #FIELD_H - 1)

Global curType.i = #PIECE_NONE
Global curRot.i = 0
Global curX.i = 0
Global curY.i = 0

Global Dim nextQueue.i(#NEXT_COUNT - 1)
Global holdType.i = #PIECE_NONE
Global holdUsed.i = #False

Global Dim bag.i(#PIECE_COUNT - 1)
Global bagCount.i = 0

Global score.i = 0
Global highScore.i = 0
Global level.i = 0
Global lines.i = 0
Global pendingLines.i = 0
Global pendingTSpin.i = #TSPIN_NONE
Global backToBack.i = #False
Global comboCount.i = 0
Global lastAction.i = #ACTION_NONE
Global lastKickIndex.i = 0
Global kickDX.i = 0
Global kickDY.i = 0

Global clearMsg.s = ""
Global clearMsgAt.i = 0

Global gameState.i = #STATE_PLAYING
Global soundEnabled.i = #True
Global musicEnabled.i = #True
Global musicVolume.i = #MUSIC_VOLUME_DEFAULT
Global musicLoaded.i = #False
Global musicPlaying.i = #False
Global musicPaused.i = #False
Global musicFadeAt.i = 0
Global musicFadeFrom.i = 0
Global settingsOpen.i = #False
Global recordsOpen.i = #False

; Session clock / replay
Global sessionStartMs.i = 0
Global sessionPauseAccum.i = 0
Global sessionPauseAnchor.i = 0
Global sessionSeed.i = 0
Global replayRecording.i = #False
Global replayPlaying.i = #False
Global replayClockMs.i = 0
Global replayCount.i = 0
Global replayIndex.i = 0
Global replayHasFile.i = #False
Global Dim replayTime.i(#REPLAY_MAX_EVENTS - 1)
Global Dim replayCode.i(#REPLAY_MAX_EVENTS - 1)

; Per-game stats (current run)
Global statPieces.i = 0
Global statTetris.i = 0
Global statTSpinFull.i = 0
Global statTSpinMini.i = 0
Global statMaxCombo.i = 0
Global statB2B.i = 0
Global statHolds.i = 0
Global statHardDrops.i = 0
Global statPlayMs.i = 0
Global statFinished.i = #False

; Last finished run snapshot (UI / leaderboard)
Global lastScore.i = 0
Global lastLines.i = 0
Global lastLevel.i = 0
Global lastStatPieces.i = 0
Global lastStatTetris.i = 0
Global lastStatTSpinFull.i = 0
Global lastStatTSpinMini.i = 0
Global lastStatMaxCombo.i = 0
Global lastStatB2B.i = 0
Global lastStatHolds.i = 0
Global lastStatHardDrops.i = 0
Global lastStatPlayMs.i = 0

; Leaderboard storage
Global boardEntryCount.i = 0
Global Dim boardScore.i(#LEADERBOARD_MAX - 1)
Global Dim boardLines.i(#LEADERBOARD_MAX - 1)
Global Dim boardLevel.i(#LEADERBOARD_MAX - 1)
Global Dim boardTimeMs.i(#LEADERBOARD_MAX - 1)
Global Dim boardTSpin.i(#LEADERBOARD_MAX - 1)
Global Dim boardTetris.i(#LEADERBOARD_MAX - 1)
Global Dim boardCombo.i(#LEADERBOARD_MAX - 1)
Global Dim boardDate$(#LEADERBOARD_MAX - 1)

Global gravityAt.i = 0
Global lockAt.i = 0
Global locking.i = #False
Global lockResets.i = 0

Global lineClearAt.i = 0
Global lineFallAt.i = 0
Global spawnWaitAt.i = 0
Global Dim clearRow.i(#FIELD_H - 1)
Global Dim fallDist.i(#FIELD_H - 1)
Global clearCount.i = 0
Global resultFxAt.i = 0

Global lockFxAt.i = 0
Global Dim lockFxX.i(#CELLS_PER_PIECE - 1)
Global Dim lockFxY.i(#CELLS_PER_PIECE - 1)
Global Dim lockFxType.i(#CELLS_PER_PIECE - 1)
Global lockFxCount.i = 0

Global dropTrailAt.i = 0
Global dropTrailX.i = 0
Global dropTrailY0.i = 0
Global dropTrailY1.i = 0
Global dropTrailType.i = #PIECE_NONE
Global dropTrailRot.i = 0

Global levelFxAt.i = 0
Global levelFxLevel.i = 0

Global particleFxAt.i = 0
Global particleCount.i = 0
Global Dim particleX.i(#FX_PARTICLE_MAX - 1)
Global Dim particleY.i(#FX_PARTICLE_MAX - 1)
Global Dim particleVx.i(#FX_PARTICLE_MAX - 1)
Global Dim particleVy.i(#FX_PARTICLE_MAX - 1)
Global Dim particleLife.i(#FX_PARTICLE_MAX - 1)
Global Dim particleColor.i(#FX_PARTICLE_MAX - 1)

; Layout
Global cellSize.i
Global fieldLeft.i, fieldTop.i
Global canvasW.i = #CANVAS_DEFAULT_W
Global canvasH.i = #CANVAS_DEFAULT_H
Global boardImage.i = -1
Global boardImageW.i, boardImageH.i
Global uiFont.i
Global statusFont.i
Global panelFont.i

; Piece shape table: type, rot, cell -> x/y in 0..3 local grid
Global Dim pieceX.b(#PIECE_COUNT - 1, #ROT_COUNT - 1, #CELLS_PER_PIECE - 1)
Global Dim pieceY.b(#PIECE_COUNT - 1, #ROT_COUNT - 1, #CELLS_PER_PIECE - 1)

; Input / DAS (pref-tunable)
Global dasDelayMs.i = #DAS_DELAY_DEFAULT
Global dasRepeatMs.i = #DAS_REPEAT_DEFAULT
Global keyLeft.i, keyRight.i, keyDown.i
Global keyLeftPrev.i, keyRightPrev.i, keyDownPrev.i
Global dasDir.i = 0
Global dasAt.i = 0
Global dasRepeating.i = #False
Global softDropAt.i = 0

Global soundPath.s = "./Sound/"

LoadSound(#SOUND_MOVE, soundPath + "100.wav")
LoadSound(#SOUND_ROTATE, soundPath + "101.wav")
LoadSound(#SOUND_LOCK, soundPath + "102.wav")
LoadSound(#SOUND_CLEAR, soundPath + "103.wav")
LoadSound(#SOUND_TETRIS, soundPath + "104.wav")
LoadSound(#SOUND_HOLD, soundPath + "105.wav")
LoadSound(#SOUND_LEVELUP, soundPath + "106.wav")
LoadSound(#SOUND_GAMEOVER, soundPath + "200.wav")

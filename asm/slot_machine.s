// The Game Corner slot machines of the Japanese releases (SLOT_MACHINES), from the SlotMachines G4Patcher patch,
// converted from armips to mwasmarm syntax. It is linked into overlay OVY_77, which is empty in the international
// releases, only when SLOT_MACHINES is on (see common.mk).
#include "expansion_config.h"
#if SLOT_MACHINES
	.include "asm/macros.inc"

	.extern AddTextPrinterParameterizedWithColor
	.extern AddWindow
	.extern BG_ClearCharDataRange
	.extern BeginNormalPaletteFade
	.extern BgClearTilemapBufferAndCommit
	.extern BgConfig_Alloc
	.extern BgSetPosTextAndCommit
	.extern ClearFrameAndWindow2
	.extern ClearWindowTilemapAndCopyToVram
	.extern ClearWindowTilemapAndScheduleTransfer
	.extern Coins_GetValue
	.extern CopyToBgTilemapRect
	.extern DestroyMsgData
	.extern DoAllScreenBrightnessTransitionStep
	.extern DoScheduledBgGpuUpdates
	.extern DrawFrameAndWindow2
	.extern FX_Div
	.extern FillWindowPixelBuffer
	.extern FontID_Alloc
	.extern FontID_Release
	.extern FreeBgTilemapBuffer
	.extern G2x_SetBlendAlpha_
	.extern G2x_SetBlendBrightness_
	.extern GF_AssertFail
	.extern GF_CreateVramTransferManager
	.extern GF_DestroyVramTransferManager
	.extern GF_GetCurrentPlayingBGM
	.extern GF_SinDegNoWrap
	.extern GF_TouchpadResetSampling
	.extern GF_TouchpadStartSampling
	.extern GF_TouchpadStopSampling
	.extern GameStats_AddScore
	.extern GameStats_Inc
	.extern GetLCRNGSeed
	.extern GfGfxLoader_GetPlttDataFromOpenNarc
	.extern GfGfxLoader_GetScrnDataFromOpenNarc
	.extern GfGfxLoader_LoadCharDataFromOpenNarc
	.extern GfGfxLoader_LoadScrnDataFromOpenNarc
	.extern GfGfx_DisableEngineAPlanes
	.extern GfGfx_DisableEngineBPlanes
	.extern GfGfx_EngineATogglePlanes
	.extern GfGfx_EngineBTogglePlanes
	.extern GfGfx_SetBanks
	.extern HBlankInterruptDisable
	.extern Heap_Alloc
	.extern Heap_AllocAtEnd
	.extern Heap_Create
	.extern Heap_Destroy
	.extern Heap_Free
	.extern InitBgFromTemplate
	.extern IsBrightnessTransitionActive
	.extern IsPaletteFadeFinished
	.extern LCRandom
	.extern LoadFontPal1
	.extern LoadUserFrameGfx2
	.extern MI_CpuFill8
	.extern Main_SetVBlankIntrCB
	.extern MenuInputStateMgr_GetState
	.extern MessageFormat_Delete
	.extern MessageFormat_New_Custom
	.extern NARC_Delete
	.extern NARC_New
	.extern NNS_GfdDoVramTransfer
	.extern NewMsgDataFromNarc
	.extern Options_GetFrame
	.extern Options_GetTextSpeed
	.extern OverlayManager_CreateAndGetData
	.extern OverlayManager_FreeData
	.extern OverlayManager_GetArgs
	.extern OverlayManager_GetData
	.extern PaletteData_AllocBuffers
	.extern PaletteData_BlendPalette
	.extern PaletteData_Free
	.extern PaletteData_FreeBuffers
	.extern PaletteData_Init
	.extern PaletteData_LoadFromOpenNarc
	.extern PaletteData_LoadPalette
	.extern PaletteData_PushTransparentBuffers
	.extern PaletteData_SetAutoTransparent
	.extern PlayBGM
	.extern PlaySE
	.extern ReadMsgDataIntoString
	.extern RemoveWindow
	.extern ResetVisibleHardwareWindows
	.extern Save_FriendGroup_Get
	.extern Save_FriendGroup_GetCurrentSeed
	.extern Save_GameStats_Get
	.extern Save_PlayerData_GetCoinsAddr
	.extern Save_PlayerData_GetOptionsAddr
	.extern ScheduleBgTilemapBufferTransfer
	.extern ScheduleWindowCopyToVram
	.extern ScreenBrightnessData_InitAll
	.extern SetBothScreensModesAndDisable
	.extern SetLCRNGSeed
	.extern SetMasterBrightnessByColor
	.extern SndRadio_GetSeqNo
	.extern SndRadio_StopSeq
	.extern Sound_SetSceneAndPlayBGM
	.extern SpriteManager_New
	.extern SpriteSystem_Alloc
	.extern SpriteSystem_CreateSpriteFromResourceHeader
	.extern SpriteSystem_DestroySpriteManager
	.extern SpriteSystem_DrawSprites
	.extern SpriteSystem_Free
	.extern SpriteSystem_Init
	.extern SpriteSystem_InitSprites
	.extern SpriteSystem_LoadResourceDataFromFileIdListEx
	.extern SpriteSystem_TransferOam
	.extern Sprite_Delete
	.extern Sprite_GetAnimationNumber
	.extern Sprite_ResetAnimCtrlState
	.extern Sprite_SetAffineOverwriteMode
	.extern Sprite_SetAnimActiveFlag
	.extern Sprite_SetAnimCtrlSeq
	.extern Sprite_SetAnimSpeed
	.extern Sprite_SetAnimationFrame
	.extern Sprite_SetDrawFlag
	.extern Sprite_SetDrawPriority
	.extern Sprite_SetMatrix
	.extern Sprite_SetPositionXY
	.extern Sprite_SetPriority
	.extern StartBrightnessTransition
	.extern StopBGM
	.extern String_Delete
	.extern String_New
	.extern SysTask_CreateOnMainQueue
	.extern SysTask_Destroy
	.extern SysTask_GetData
	.extern System_GetTouchNew
	.extern TouchscreenHitbox_TouchNewIsIn
	.extern YesNoPrompt_Create
	.extern YesNoPrompt_Destroy
	.extern YesNoPrompt_HandleInput
	.extern YesNoPrompt_InitFromTemplate
	.extern YesNoPrompt_IsInTouchMode
	.extern YesNoPrompt_Reset
	.extern _f_ftoi
	.extern _f_itof
	.extern _fadd
	.extern _fsub
	.extern _ll_mul
	.extern _s32_div_f
	.extern _u32_div_f
	.extern gSlotMachineLuck
	.extern gSystem
	.extern thunk_ClearMainOAM
	.extern thunk_ClearSubOAM

	.text
	.thumb

ov77_021E4E40:
	push {r4-r6, lr}
	mov r5, r1
	ldr r1, [r5]
	mov r6, r0
	cmp r1, #0
	beq _ov77_021E4E40_branch_1
	cmp r1, #1
	beq _ov77_021E4E40_branch_2
	b _ov77_021E4E40_branch_3
_ov77_021E4E40_branch_1:
	bl ov77_021E51F4
	mov r2, #2
	mov r0, #3
	mov r1, #0x4D
	lsl r2, r2, #16
	bl Heap_Create
	mov r1, #0xC1
	mov r0, r6
	lsl r1, r1, #2
	mov r2, #0x4D
	bl OverlayManager_CreateAndGetData
	mov r2, #0xC1
	mov r1, #0
	lsl r2, r2, #2
	mov r4, r0
	blx MI_CpuFill8
	mov r0, #0x4D
	str r0, [r4]
	mov r0, r6
	bl OverlayManager_GetArgs
	mov r1, r0
	mov r0, r4
	bl ov77_021E4F34
	ldr r0, [r5]
	add r0, r0, #1
	str r0, [r5]
	b _ov77_021E4E40_branch_3
_ov77_021E4E40_branch_2:
	bl OverlayManager_GetData
	bl ov77_021E4FB8
	cmp r0, #0
	beq _ov77_021E4E40_branch_3
	mov r0, #1
	pop {r4-r6, pc}
_ov77_021E4E40_branch_3:
	mov r0, #0
	pop {r4-r6, pc}

ov77_021E4EA8:
	push {r3-r5, lr}
	mov r4, r1
	bl OverlayManager_GetData
	ldr r1, [r4]
	mov r5, r0
	cmp r1, #3
	bhi _ov77_021E4EA8_branch_1
	add r1, r1, r1
	add r1, pc
	ldrh r1, [r1, #6]
	lsl r1, r1, #16
	asr r1, r1, #16
	add pc, r1
_ov77_021E4EA8_table_1:
	.short _ov77_021E4EA8_case_1 - _ov77_021E4EA8_table_1 - 2
	.short _ov77_021E4EA8_case_3 - _ov77_021E4EA8_table_1 - 2
	.short _ov77_021E4EA8_case_2 - _ov77_021E4EA8_table_1 - 2
	.short _ov77_021E4EA8_case_4 - _ov77_021E4EA8_table_1 - 2
_ov77_021E4EA8_case_1:
	bl ov77_021E5018
	str r0, [r4]
	b _ov77_021E4EA8_branch_1
_ov77_021E4EA8_case_2:
	bl ov77_021E50A0
	str r0, [r4]
	b _ov77_021E4EA8_branch_1
_ov77_021E4EA8_case_3:
	bl ov77_021E5C48
	cmp r0, #0
	beq _ov77_021E4EA8_branch_1
	mov r0, #2
	str r0, [r4]
	b _ov77_021E4EA8_branch_1
_ov77_021E4EA8_case_4:
	mov r0, #1
	pop {r3-r5, pc}
_ov77_021E4EA8_branch_1:
	mov r0, r5
	bl ov77_021E8F1C
	mov r0, #0x7A
	lsl r0, r0, #2
	ldr r0, [r5, r0]
	bl SpriteSystem_DrawSprites
	mov r0, #0
	pop {r3-r5, pc}
	.balign 4

ov77_021E4F04:
	push {r3-r5, lr}
	mov r5, r0
	bl OverlayManager_GetData
	mov r4, r0
	bl ov77_021E5000
	cmp r0, #0
	bne _ov77_021E4F04_branch_1
	mov r0, #0
	pop {r3-r5, pc}
_ov77_021E4F04_branch_1:
	bl ov77_021E51F4
	mov r0, r4
	bl ov77_021E4FA0
	mov r0, r5
	bl OverlayManager_FreeData
	mov r0, #0x4D
	bl Heap_Destroy
	mov r0, #1
	pop {r3-r5, pc}

ov77_021E4F34:
	push {r4-r6, lr}
	mov r4, r1
	mov r5, r0
	ldr r0, [r4, #0x14]
	bl Save_GameStats_Get
	str r0, [r5, #0x1C]
	ldr r0, [r4, #0x14]
	bl Save_PlayerData_GetCoinsAddr
	str r0, [r5, #0x18]
	bl Coins_GetValue
	str r0, [r5, #0x28]
	ldr r0, [r4, #0x14]
	bl Save_PlayerData_GetOptionsAddr
	mov r6, r0
	bl Options_GetTextSpeed
	mov r1, r5
	add r1, #0x24
	strb r0, [r1]
	mov r0, r6
	bl Options_GetFrame
	mov r1, r5
	add r1, #0x25
	strb r0, [r1]
	ldr r0, [r4, #0x18]
	bl MenuInputStateMgr_GetState
	str r0, [r5, #0x20]
	mov r0, r5
	ldr r1, [r4, #4]
	add r0, #0x38
	strb r1, [r0]
	mov r0, r5
	mov r1, #0
	add r0, #0x39
	strb r1, [r0]
	str r4, [r5, #0x14]
	bl SndRadio_GetSeqNo
	mov r1, #0x17
	lsl r1, r1, #4
	strh r0, [r5, r1]
	ldr r0, [r4, #0x14]
	bl Save_GameStats_Get
	mov r1, #5
	bl GameStats_AddScore
	pop {r4-r6, pc}

ov77_021E4FA0:
	ldr r1, [r0, #0x28]
	ldr r2, _ov77_021E4FA0_pool_1
	cmp r1, r2
	bls _ov77_021E4FA0_branch_1
	mov r1, r2
_ov77_021E4FA0_branch_1:
	ldr r3, _ov77_021E4FA0_pool_2
	ldr r0, [r0, #0x18]
	bx r3
_ov77_021E4FA0_pool_1:
	.word 0x0000C350
_ov77_021E4FA0_pool_2:
	.word Coins_SetValue

ov77_021E4FB8:
	push {r4, lr}
	mov r4, r0
	ldr r1, [r4, #4]
	cmp r1, #0
	beq _ov77_021E4FB8_branch_1
	cmp r1, #1
	beq _ov77_021E4FB8_branch_2
	b _ov77_021E4FB8_branch_3
_ov77_021E4FB8_branch_1:
	bl ov77_021E5160
	mov r0, r4
	bl ov77_021E51B4
	ldr r0, [r4, #4]
	add r0, r0, #1
	str r0, [r4, #4]
	b _ov77_021E4FB8_branch_3
_ov77_021E4FB8_branch_2:
	bl ov77_021E5244
	bl GF_TouchpadResetSampling
	mov r0, #1
	bl GF_TouchpadStartSampling
	mov r1, #0
	mov r0, #0x45
	mov r2, r1
	bl Sound_SetSceneAndPlayBGM
	mov r0, #0
	str r0, [r4, #4]
	mov r0, #1
	pop {r4, pc}
_ov77_021E4FB8_branch_3:
	mov r0, #0
	pop {r4, pc}
	.balign 4

ov77_021E5000:
	push {r4, lr}
	mov r4, r0
	bl GF_TouchpadStopSampling
	mov r0, r4
	bl ov77_021E51C8
	mov r0, r4
	bl ov77_021E5190
	mov r0, #1
	pop {r4, pc}

ov77_021E5018:
	push {r3-r4, lr}
	sub sp, #0xC
	mov r4, r0
	ldr r0, [r4, #4]
	cmp r0, #0
	beq _ov77_021E5018_branch_1
	cmp r0, #1
	beq _ov77_021E5018_branch_3
	b _ov77_021E5018_branch_5
_ov77_021E5018_branch_1:
	mov r0, #6
	mov r1, #1
	str r0, [sp]
	str r1, [sp, #4]
	ldr r0, [r4]
	mov r2, r1
	str r0, [sp, #8]
	mov r0, #0
	mov r3, r0
	bl BeginNormalPaletteFade
	mov r0, #0x10
	mov r1, #1
	bl GfGfx_EngineATogglePlanes
	mov r0, #0x10
	mov r1, #1
	bl GfGfx_EngineBTogglePlanes
	mov r0, #0x17
	lsl r0, r0, #4
	ldrh r0, [r4, r0]
	cmp r0, #0
	beq _ov77_021E5018_branch_2
	bl GF_GetCurrentPlayingBGM
	mov r1, #8
	bl StopBGM
	mov r0, #8
	bl SndRadio_StopSeq
_ov77_021E5018_branch_2:
	ldr r0, [r4, #4]
	add r0, r0, #1
	str r0, [r4, #4]
	b _ov77_021E5018_branch_5
_ov77_021E5018_branch_3:
	bl IsPaletteFadeFinished
	cmp r0, #0
	beq _ov77_021E5018_branch_5
	mov r0, #0x17
	lsl r0, r0, #4
	ldrh r0, [r4, r0]
	cmp r0, #0
	beq _ov77_021E5018_branch_4
	ldr r0, _ov77_021E5018_pool_1
	bl PlayBGM
_ov77_021E5018_branch_4:
	mov r0, #0
	str r0, [r4, #4]
	add sp, #0xC
	mov r0, #1
	pop {r3-r4, pc}
_ov77_021E5018_branch_5:
	mov r0, #0
	add sp, #0xC
	pop {r3-r4, pc}
	nop
_ov77_021E5018_pool_1:
	.word 0x0000042D

ov77_021E50A0:
	push {r3-r4, lr}
	sub sp, #0xC
	mov r4, r0
	ldr r0, [r4, #4]
	cmp r0, #0
	beq _ov77_021E50A0_branch_1
	cmp r0, #1
	beq _ov77_021E50A0_branch_3
	b _ov77_021E50A0_branch_5
_ov77_021E50A0_branch_1:
	mov r0, #6
	str r0, [sp]
	mov r0, #1
	str r0, [sp, #4]
	ldr r0, [r4]
	str r0, [sp, #8]
	mov r0, #0
	mov r1, r0
	mov r2, r0
	mov r3, r0
	bl BeginNormalPaletteFade
	bl GF_GetCurrentPlayingBGM
	mov r1, #0x17
	lsl r1, r1, #4
	strh r0, [r4, r1]
	ldrh r1, [r4, r1]
	ldr r0, _ov77_021E50A0_pool_1
	cmp r1, r0
	beq _ov77_021E50A0_branch_2
	bl GF_GetCurrentPlayingBGM
	mov r1, #8
	bl StopBGM
_ov77_021E50A0_branch_2:
	ldr r0, [r4, #4]
	add r0, r0, #1
	str r0, [r4, #4]
	b _ov77_021E50A0_branch_5
_ov77_021E50A0_branch_3:
	bl IsPaletteFadeFinished
	cmp r0, #0
	beq _ov77_021E50A0_branch_5
	mov r0, #0x17
	lsl r0, r0, #4
	ldrh r1, [r4, r0]
	ldr r0, _ov77_021E50A0_pool_1
	cmp r1, r0
	beq _ov77_021E50A0_branch_4
	bl PlayBGM
_ov77_021E50A0_branch_4:
	mov r0, #0
	str r0, [r4, #4]
	add sp, #0xC
	mov r0, #3
	pop {r3-r4, pc}
_ov77_021E50A0_branch_5:
	mov r0, #2
	add sp, #0xC
	pop {r3-r4, pc}
	nop
_ov77_021E50A0_pool_1:
	.word 0x0000042D

ov77_021E511C:
	push {r4, lr}
	mov r4, r0
	mov r0, #0x1E
	lsl r0, r0, #4
	ldr r0, [r4, r0]
	cmp r0, #0
	beq _ov77_021E511C_branch_1
	bl PaletteData_PushTransparentBuffers
_ov77_021E511C_branch_1:
	mov r0, #0x79
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	cmp r0, #0
	beq _ov77_021E511C_branch_2
	bl SpriteSystem_TransferOam
_ov77_021E511C_branch_2:
	blx NNS_GfdDoVramTransfer
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	bl DoScheduledBgGpuUpdates
	ldr r3, _ov77_021E511C_pool_1
	ldr r1, _ov77_021E511C_pool_2
	mov r0, #1
	ldr r2, [r3, r1]
	orr r0, r2
	str r0, [r3, r1]
	pop {r4, pc}
_ov77_021E511C_pool_1:
	.word 0x027E0000
_ov77_021E511C_pool_2:
	.word 0x00003FF8

ov77_021E5160:
	push {r4, lr}
	mov r4, r0
	bl ov77_021E52A0
	mov r0, r4
	bl ov77_021E554C
	mov r0, r4
	bl ov77_021E5838
	mov r0, r4
	bl ov77_021E58C0
	mov r0, r4
	bl ov77_021E59DC
	ldr r0, _ov77_021E5160_pool_1
	mov r1, r4
	bl Main_SetVBlankIntrCB
	pop {r4, pc}
	nop
_ov77_021E5160_pool_1:
	.word ov77_021E511C

ov77_021E5190:
	push {r4, lr}
	mov r4, r0
	bl ov77_021E5A04
	mov r0, r4
	bl ov77_021E5900
	mov r0, r4
	bl ov77_021E588C
	mov r0, r4
	bl ov77_021E579C
	mov r0, r4
	bl ov77_021E54A0
	pop {r4, pc}
	.balign 4

ov77_021E51B4:
	push {r4, lr}
	mov r4, r0
	bl ov77_021E8D34
	mov r0, r4
	mov r1, #0
	bl ov77_021E7E5C
	pop {r4, pc}
	.balign 4

ov77_021E51C8:
	push {r3-r7, lr}
	mov r6, r0
	mov r7, #0x12
	mov r4, #0
	mov r5, r6
	lsl r7, r7, #4
_ov77_021E51C8_branch_1:
	ldr r0, [r5, r7]
	cmp r0, #0
	beq _ov77_021E51C8_branch_2
	mov r0, r6
	mov r1, r4
	bl ov77_021E7E18
_ov77_021E51C8_branch_2:
	add r4, r4, #1
	add r5, #8
	cmp r4, #5
	blt _ov77_021E51C8_branch_1
	mov r0, r6
	bl ov77_021E8D7C
	pop {r3-r7, pc}
	.balign 4

ov77_021E51F4:
	push {r3, lr}
	mov r0, #0
	mov r1, r0
	bl Main_SetVBlankIntrCB
	bl HBlankInterruptDisable
	bl GfGfx_DisableEngineAPlanes
	bl GfGfx_DisableEngineBPlanes
	mov r2, #1
	lsl r2, r2, #26
	ldr r1, [r2]
	ldr r0, _ov77_021E51F4_pool_1
	and r1, r0
	str r1, [r2]
	ldr r2, _ov77_021E51F4_pool_2
	ldr r1, [r2]
	and r0, r1
	str r0, [r2]
	mov r0, #0
	mov r1, r0
	bl SetMasterBrightnessByColor
	mov r0, #1
	mov r1, #0
	bl SetMasterBrightnessByColor
	mov r0, #0
	bl ResetVisibleHardwareWindows
	mov r0, #1
	bl ResetVisibleHardwareWindows
	pop {r3, pc}
_ov77_021E51F4_pool_1:
	.word 0xFFFFE0FF
_ov77_021E51F4_pool_2:
	.word 0x04001000

ov77_021E5244:
	push {r4, lr}
	mov r4, r0
	bl ov77_021E8C64
	mov r0, r4
	bl ov77_021E8CB8
	mov r0, r4
	mov r1, #0
	bl ov77_021E72B4
	mov r0, r4
	mov r1, #0
	bl ov77_021E71EC
	ldr r1, [r4, #0x28]
	mov r0, r4
	mov r2, #0
	bl ov77_021E7324
	mov r0, r4
	mov r1, #0
	mov r2, #1
	bl ov77_021E7324
	mov r0, r4
	bl ov77_021E5BE8
	pop {r4, pc}
	.balign 4

ov77_021E5280:
	push {r4, lr}
	sub sp, #0x28
	ldr r4, _ov77_021E5280_pool_1
	add r3, sp, #0
	mov r2, #5
_ov77_021E5280_branch_1:
	ldmia r4!, {r0-r1}
	stmia r3!, {r0-r1}
	sub r2, r2, #1
	bne _ov77_021E5280_branch_1
	add r0, sp, #0
	bl GfGfx_SetBanks
	add sp, #0x28
	pop {r4, pc}
_ov77_021E5280_pool_1:
	.word ov77_021E9E90

ov77_021E52A0:
	push {r4-r5, lr}
	sub sp, #0xD4
	mov r4, r0
	bl ov77_021E5280
	ldr r0, [r4]
	bl BgConfig_Alloc
	mov r1, #0x61
	lsl r1, r1, #2
	add r3, sp, #0xC4
	ldr r5, _ov77_021E52A0_pool_1
	str r0, [r4, r1]
	mov r2, r3
	ldmia r5!, {r0-r1}
	stmia r3!, {r0-r1}
	ldmia r5!, {r0-r1}
	stmia r3!, {r0-r1}
	mov r0, r2
	bl SetBothScreensModesAndDisable
	ldr r5, _ov77_021E52A0_pool_2
	add r3, sp, #0xA8
	ldmia r5!, {r0-r1}
	mov r2, r3
	stmia r3!, {r0-r1}
	ldmia r5!, {r0-r1}
	stmia r3!, {r0-r1}
	ldmia r5!, {r0-r1}
	stmia r3!, {r0-r1}
	ldr r0, [r5]
	mov r1, #0
	str r0, [r3]
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r3, r1
	bl InitBgFromTemplate
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #0
	bl BgClearTilemapBufferAndCommit
	ldr r5, _ov77_021E52A0_pool_3
	add r3, sp, #0x8C
	ldmia r5!, {r0-r1}
	mov r2, r3
	stmia r3!, {r0-r1}
	ldmia r5!, {r0-r1}
	stmia r3!, {r0-r1}
	ldmia r5!, {r0-r1}
	stmia r3!, {r0-r1}
	ldr r0, [r5]
	mov r1, #1
	str r0, [r3]
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r3, #0
	bl InitBgFromTemplate
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #1
	bl BgClearTilemapBufferAndCommit
	ldr r5, _ov77_021E52A0_pool_4
	add r3, sp, #0x70
	ldmia r5!, {r0-r1}
	mov r2, r3
	stmia r3!, {r0-r1}
	ldmia r5!, {r0-r1}
	stmia r3!, {r0-r1}
	ldmia r5!, {r0-r1}
	stmia r3!, {r0-r1}
	ldr r0, [r5]
	mov r1, #2
	str r0, [r3]
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r3, #0
	bl InitBgFromTemplate
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #2
	bl BgClearTilemapBufferAndCommit
	ldr r5, _ov77_021E52A0_pool_5
	add r3, sp, #0x54
	ldmia r5!, {r0-r1}
	mov r2, r3
	stmia r3!, {r0-r1}
	ldmia r5!, {r0-r1}
	stmia r3!, {r0-r1}
	ldmia r5!, {r0-r1}
	stmia r3!, {r0-r1}
	ldr r0, [r5]
	str r0, [r3]
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #3
	mov r3, #0
	bl InitBgFromTemplate
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #3
	bl BgClearTilemapBufferAndCommit
	ldr r5, _ov77_021E52A0_pool_6
	add r3, sp, #0x38
	ldmia r5!, {r0-r1}
	mov r2, r3
	stmia r3!, {r0-r1}
	ldmia r5!, {r0-r1}
	stmia r3!, {r0-r1}
	ldmia r5!, {r0-r1}
	stmia r3!, {r0-r1}
	ldr r0, [r5]
	mov r1, #4
	str r0, [r3]
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r3, #0
	bl InitBgFromTemplate
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #4
	bl BgClearTilemapBufferAndCommit
	ldr r5, _ov77_021E52A0_pool_7
	add r3, sp, #0x1C
	ldmia r5!, {r0-r1}
	mov r2, r3
	stmia r3!, {r0-r1}
	ldmia r5!, {r0-r1}
	stmia r3!, {r0-r1}
	ldmia r5!, {r0-r1}
	stmia r3!, {r0-r1}
	ldr r0, [r5]
	mov r1, #5
	str r0, [r3]
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r3, #0
	bl InitBgFromTemplate
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #5
	bl BgClearTilemapBufferAndCommit
	ldr r5, _ov77_021E52A0_pool_8
	add r3, sp, #0
	ldmia r5!, {r0-r1}
	mov r2, r3
	stmia r3!, {r0-r1}
	ldmia r5!, {r0-r1}
	stmia r3!, {r0-r1}
	ldmia r5!, {r0-r1}
	stmia r3!, {r0-r1}
	ldr r0, [r5]
	mov r1, #6
	str r0, [r3]
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r3, #0
	bl InitBgFromTemplate
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #6
	bl BgClearTilemapBufferAndCommit
	mov r0, #0
	ldr r3, [r4]
	mov r1, #0x20
	mov r2, r0
	bl BG_ClearCharDataRange
	ldr r3, [r4]
	mov r0, #3
	mov r1, #0x20
	mov r2, #0
	bl BG_ClearCharDataRange
	ldr r3, [r4]
	mov r0, #4
	mov r1, #0x20
	mov r2, #0
	bl BG_ClearCharDataRange
	ldr r3, [r4]
	mov r0, #5
	mov r1, #0x20
	mov r2, #0
	bl BG_ClearCharDataRange
	ldr r0, _ov77_021E52A0_pool_9
	mov r2, #0x3F
	ldrh r3, [r0]
	mov r1, #0x1D
	bic r3, r2
	orr r1, r3
	mov r3, #0x20
	orr r1, r3
	strh r1, [r0]
	ldrh r4, [r0]
	ldr r1, _ov77_021E52A0_pool_10
	and r4, r1
	lsl r1, r3, #4
	orr r1, r4
	strh r1, [r0]
	ldrh r4, [r0, #2]
	mov r1, #0x1F
	bic r4, r2
	orr r1, r4
	orr r1, r3
	strh r1, [r0, #2]
	add sp, #0xD4
	pop {r4-r5, pc}
_ov77_021E52A0_pool_1:
	.word ov77_021E9D88
_ov77_021E52A0_pool_2:
	.word ov77_021E9E38
_ov77_021E52A0_pool_3:
	.word ov77_021E9E1C
_ov77_021E52A0_pool_4:
	.word ov77_021E9DE4
_ov77_021E52A0_pool_5:
	.word ov77_021E9E54
_ov77_021E52A0_pool_6:
	.word ov77_021E9DAC
_ov77_021E52A0_pool_7:
	.word ov77_021E9DC8
_ov77_021E52A0_pool_8:
	.word ov77_021E9E00
_ov77_021E52A0_pool_9:
	.word 0x04000048
_ov77_021E52A0_pool_10:
	.word 0xFFFFC0FF

ov77_021E54A0:
	push {r4-r6, lr}
	ldr r3, _ov77_021E54A0_pool_1
	mov r4, r0
	ldrh r2, [r3]
	mov r0, #0x3F
	mov r1, #0x1F
	bic r2, r0
	mov r5, r2
	orr r5, r1
	mov r2, #0x20
	orr r5, r2
	strh r5, [r3]
	ldrh r6, [r3]
	ldr r5, _ov77_021E54A0_pool_2
	and r6, r5
	lsl r5, r1, #8
	orr r6, r5
	lsl r5, r2, #8
	orr r5, r6
	strh r5, [r3]
	ldrh r5, [r3, #2]
	bic r5, r0
	mov r0, r5
	orr r0, r1
	orr r0, r2
	strh r0, [r3, #2]
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #6
	bl FreeBgTilemapBuffer
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #5
	bl FreeBgTilemapBuffer
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #4
	bl FreeBgTilemapBuffer
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #3
	bl FreeBgTilemapBuffer
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #2
	bl FreeBgTilemapBuffer
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #1
	bl FreeBgTilemapBuffer
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #0
	bl FreeBgTilemapBuffer
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	bl Heap_Free
	ldr r2, _ov77_021E54A0_pool_3
	ldrh r1, [r2]
	lsr r0, r2, #11
	orr r0, r1
	strh r0, [r2]
	pop {r4-r6, pc}
	nop
_ov77_021E54A0_pool_1:
	.word 0x04000048
_ov77_021E54A0_pool_2:
	.word 0xFFFFC0FF
_ov77_021E54A0_pool_3:
	.word 0x04000304

ov77_021E554C:
	push {r3-r7, lr}
	sub sp, #0x10
	mov r5, r0
	ldr r1, [r5]
	mov r0, #0x7F
	bl NARC_New
	mov r7, r0
	mov r0, #0x2F
	lsl r0, r0, #4
	str r7, [r5, r0]
	ldr r0, [r5]
	bl PaletteData_Init
	mov r2, #0x1E
	lsl r2, r2, #4
	str r0, [r5, r2]
	ldr r0, [r5, r2]
	ldr r3, [r5]
	mov r1, #0
	sub r2, #0x60
	bl PaletteData_AllocBuffers
	mov r2, #0x1E
	lsl r2, r2, #4
	ldr r0, [r5, r2]
	ldr r3, [r5]
	mov r1, #1
	sub r2, #0x60
	bl PaletteData_AllocBuffers
	mov r0, #0x1E
	lsl r0, r0, #4
	mov r1, #2
	ldr r0, [r5, r0]
	ldr r3, [r5]
	lsl r2, r1, #8
	bl PaletteData_AllocBuffers
	mov r2, #0x1E
	lsl r2, r2, #4
	ldr r0, [r5, r2]
	ldr r3, [r5]
	mov r1, #3
	add r2, #0x20
	bl PaletteData_AllocBuffers
	mov r1, #0
	mov r0, #6
	str r1, [sp]
	lsl r0, r0, #6
	str r0, [sp, #4]
	str r1, [sp, #8]
	str r1, [sp, #0xC]
	add r0, #0x60
	ldr r0, [r5, r0]
	ldr r3, [r5]
	mov r1, r7
	mov r2, #8
	bl PaletteData_LoadFromOpenNarc
	mov r0, #1
	mov r1, #6
	str r0, [sp]
	lsl r1, r1, #6
	str r1, [sp, #4]
	mov r0, #0
	str r0, [sp, #8]
	str r0, [sp, #0xC]
	add r1, #0x60
	ldr r0, [r5, r1]
	ldr r3, [r5]
	mov r1, r7
	mov r2, #0x14
	bl PaletteData_LoadFromOpenNarc
	mov r0, #2
	str r0, [sp]
	lsl r0, r0, #8
	str r0, [sp, #4]
	mov r2, #0
	str r2, [sp, #8]
	mov r0, #0x1E
	str r2, [sp, #0xC]
	lsl r0, r0, #4
	ldr r0, [r5, r0]
	ldr r3, [r5]
	mov r1, r7
	bl PaletteData_LoadFromOpenNarc
	mov r0, #3
	mov r1, #2
	str r0, [sp]
	lsl r1, r1, #8
	str r1, [sp, #4]
	mov r0, #0
	str r0, [sp, #8]
	str r0, [sp, #0xC]
	sub r1, #0x20
	ldr r0, [r5, r1]
	ldr r3, [r5]
	mov r1, r7
	mov r2, #4
	bl PaletteData_LoadFromOpenNarc
	mov r0, #0
	str r0, [sp]
	str r0, [sp, #4]
	str r0, [sp, #8]
	ldr r0, [r5]
	mov r2, #0x61
	str r0, [sp, #0xC]
	lsl r2, r2, #2
	ldr r2, [r5, r2]
	mov r0, r7
	mov r1, #0xE
	mov r3, #3
	bl GfGfxLoader_LoadCharDataFromOpenNarc
	mov r0, #0
	str r0, [sp]
	str r0, [sp, #4]
	str r0, [sp, #8]
	ldr r0, [r5]
	mov r2, #0x61
	str r0, [sp, #0xC]
	lsl r2, r2, #2
	ldr r2, [r5, r2]
	mov r0, r7
	mov r1, #0xF
	mov r3, #3
	bl GfGfxLoader_LoadScrnDataFromOpenNarc
	mov r3, #0
	str r3, [sp]
	str r3, [sp, #4]
	str r3, [sp, #8]
	ldr r0, [r5]
	mov r2, #0x61
	str r0, [sp, #0xC]
	lsl r2, r2, #2
	ldr r2, [r5, r2]
	mov r0, r7
	mov r1, #9
	bl GfGfxLoader_LoadCharDataFromOpenNarc
	mov r3, #0
	str r3, [sp]
	str r3, [sp, #4]
	str r3, [sp, #8]
	ldr r0, [r5]
	mov r2, #0x61
	str r0, [sp, #0xC]
	lsl r2, r2, #2
	ldr r2, [r5, r2]
	mov r0, r7
	mov r1, #0xA
	bl GfGfxLoader_LoadScrnDataFromOpenNarc
	mov r0, #0
	str r0, [sp]
	str r0, [sp, #4]
	str r0, [sp, #8]
	ldr r0, [r5]
	mov r2, #0x61
	str r0, [sp, #0xC]
	lsl r2, r2, #2
	ldr r2, [r5, r2]
	mov r0, r7
	mov r1, #0x15
	mov r3, #5
	bl GfGfxLoader_LoadCharDataFromOpenNarc
	mov r0, #0
	str r0, [sp]
	str r0, [sp, #4]
	str r0, [sp, #8]
	ldr r0, [r5]
	mov r2, #0x61
	str r0, [sp, #0xC]
	lsl r2, r2, #2
	ldr r2, [r5, r2]
	mov r0, r7
	mov r1, #0x16
	mov r3, #5
	bl GfGfxLoader_LoadScrnDataFromOpenNarc
	mov r0, #0
	str r0, [sp]
	str r0, [sp, #4]
	str r0, [sp, #8]
	ldr r0, [r5]
	mov r2, #0x61
	str r0, [sp, #0xC]
	lsl r2, r2, #2
	ldr r2, [r5, r2]
	mov r0, r7
	mov r1, #0x17
	mov r3, #6
	bl GfGfxLoader_LoadScrnDataFromOpenNarc
	mov r1, #0xA1
	lsl r1, r1, #2
	mov r0, r5
	add r1, r5, r1
	mov r2, #0x18
	bl ov77_021E5BB0
	mov r1, #0xA5
	lsl r1, r1, #2
	mov r0, r5
	add r1, r5, r1
	mov r2, #0xC
	bl ov77_021E5BB0
	mov r1, #0xA9
	lsl r1, r1, #2
	mov r0, r5
	add r1, r5, r1
	mov r2, #0xB
	bl ov77_021E5BB0
	mov r0, #0xAD
	lsl r0, r0, #2
	mov r6, #0
	add r4, r5, r0
_ov77_021E554C_branch_1:
	mov r2, r6
	mov r0, r5
	mov r1, r4
	add r2, #0xF
	bl ov77_021E5BB0
	add r6, r6, #1
	add r4, #0x10
	cmp r6, #3
	blt _ov77_021E554C_branch_1
	mov r2, #0xBA
	lsl r2, r2, #2
	ldr r3, [r5]
	mov r0, r7
	mov r1, #0xD
	add r2, r5, r2
	bl GfGfxLoader_GetPlttDataFromOpenNarc
	mov r1, #0xB9
	lsl r1, r1, #2
	str r0, [r5, r1]
	add r0, r1, #4
	ldr r0, [r5, r0]
	add r1, #8
	ldr r0, [r0, #0xC]
	mov r2, #1
	str r0, [r5, r1]
	mov r0, r5
	add r0, #0x25
	ldrb r0, [r0]
	mov r1, #4
	mov r3, #0xC
	str r0, [sp]
	ldr r0, [r5]
	str r0, [sp, #4]
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r5, r0]
	bl LoadUserFrameGfx2
	mov r1, #0x1A
	ldr r2, [r5]
	mov r0, #4
	lsl r1, r1, #4
	bl LoadFontPal1
	mov r0, #0x1E
	lsl r0, r0, #4
	ldr r0, [r5, r0]
	mov r1, #1
	bl PaletteData_SetAutoTransparent
	mov r0, #0x1E
	lsl r0, r0, #4
	ldr r0, [r5, r0]
	bl PaletteData_PushTransparentBuffers
	mov r0, #6
	str r0, [sp]
	ldr r0, _ov77_021E554C_pool_1
	mov r1, #4
	mov r2, #0x10
	mov r3, #0x1A
	blx G2x_SetBlendAlpha_
	add sp, #0x10
	pop {r3-r7, pc}
	nop
_ov77_021E554C_pool_1:
	.word 0x04001050

ov77_021E579C:
	push {r3-r7, lr}
	mov r1, #0
	mov r6, r0
	ldr r0, _ov77_021E579C_pool_1
	mov r2, r1
	mov r3, #0x1F
	str r1, [sp]
	blx G2x_SetBlendAlpha_
	mov r7, #0xAD
	mov r4, #0
	mov r5, r6
	lsl r7, r7, #2
_ov77_021E579C_branch_1:
	ldr r0, [r5, r7]
	bl Heap_Free
	add r4, r4, #1
	add r5, #0x10
	cmp r4, #3
	blt _ov77_021E579C_branch_1
	mov r0, #0xB9
	lsl r0, r0, #2
	ldr r0, [r6, r0]
	bl Heap_Free
	mov r0, #0xA9
	lsl r0, r0, #2
	ldr r0, [r6, r0]
	bl Heap_Free
	mov r0, #0xA5
	lsl r0, r0, #2
	ldr r0, [r6, r0]
	bl Heap_Free
	mov r0, #0xA1
	lsl r0, r0, #2
	ldr r0, [r6, r0]
	bl Heap_Free
	mov r0, #0x1E
	lsl r0, r0, #4
	ldr r0, [r6, r0]
	mov r1, #3
	bl PaletteData_FreeBuffers
	mov r0, #0x1E
	lsl r0, r0, #4
	ldr r0, [r6, r0]
	mov r1, #2
	bl PaletteData_FreeBuffers
	mov r0, #0x1E
	lsl r0, r0, #4
	ldr r0, [r6, r0]
	mov r1, #1
	bl PaletteData_FreeBuffers
	mov r0, #0x1E
	lsl r0, r0, #4
	ldr r0, [r6, r0]
	mov r1, #0
	bl PaletteData_FreeBuffers
	mov r0, #0x1E
	lsl r0, r0, #4
	ldr r0, [r6, r0]
	bl PaletteData_Free
	mov r0, #0x2F
	lsl r0, r0, #4
	ldr r0, [r6, r0]
	bl NARC_Delete
	pop {r3-r7, pc}
	nop
_ov77_021E579C_pool_1:
	.word 0x04001050

ov77_021E5838:
	push {r4, lr}
	mov r4, r0
	ldr r1, [r4]
	mov r0, #4
	bl FontID_Alloc
	mov r2, #0x6D
	ldr r3, [r4]
	mov r0, #0
	mov r1, #0x1B
	lsl r2, r2, #2
	bl NewMsgDataFromNarc
	mov r1, #0x5D
	lsl r1, r1, #2
	str r0, [r4, r1]
	ldr r2, [r4]
	mov r0, #0x10
	mov r1, #0x20
	bl MessageFormat_New_Custom
	mov r1, #0x5E
	lsl r1, r1, #2
	str r0, [r4, r1]
	sub r1, #0x78
	mov r0, r1
	ldr r1, [r4]
	bl String_New
	mov r1, #0x5F
	lsl r1, r1, #2
	str r0, [r4, r1]
	sub r1, #0x7C
	mov r0, r1
	ldr r1, [r4]
	bl String_New
	mov r1, #6
	lsl r1, r1, #6
	str r0, [r4, r1]
	pop {r4, pc}
	.balign 4

ov77_021E588C:
	push {r4, lr}
	mov r4, r0
	mov r0, #6
	lsl r0, r0, #6
	ldr r0, [r4, r0]
	bl String_Delete
	mov r0, #0x5F
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	bl String_Delete
	mov r0, #0x5E
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	bl MessageFormat_Delete
	mov r0, #0x5D
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	bl DestroyMsgData
	mov r0, #4
	bl FontID_Release
	pop {r4, pc}

ov77_021E58C0:
	push {r3-r7, lr}
	mov r7, r0
	mov r0, #0x19
	lsl r0, r0, #4
	ldr r4, _ov77_021E58C0_pool_1
	mov r6, #0
	add r5, r7, r0
_ov77_021E58C0_branch_1:
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r7, r0]
	mov r1, r5
	mov r2, r4
	bl AddWindow
	mov r0, r5
	mov r1, #0
	bl FillWindowPixelBuffer
	add r6, r6, #1
	add r4, #8
	add r5, #0x10
	cmp r6, #5
	blt _ov77_021E58C0_branch_1
	ldr r0, [r7]
	bl YesNoPrompt_Create
	mov r1, #0x63
	lsl r1, r1, #2
	str r0, [r7, r1]
	pop {r3-r7, pc}
_ov77_021E58C0_pool_1:
	.word ov77_021E9EB8

ov77_021E5900:
	push {r4-r6, lr}
	mov r6, r0
	mov r0, #0x19
	lsl r0, r0, #4
	mov r4, #0
	add r5, r6, r0
_ov77_021E5900_branch_1:
	mov r0, r5
	bl ClearWindowTilemapAndCopyToVram
	mov r0, r5
	bl RemoveWindow
	add r4, r4, #1
	add r5, #0x10
	cmp r4, #5
	blt _ov77_021E5900_branch_1
	mov r0, #0x63
	lsl r0, r0, #2
	ldr r0, [r6, r0]
	bl YesNoPrompt_Destroy
	pop {r4-r6, pc}

ov77_021E592C:
	push {r3-r4, lr}
	sub sp, #4
	mov r4, r0
	ldr r1, [r4]
	mov r0, #0x20
	bl GF_CreateVramTransferManager
	ldr r0, [r4]
	bl SpriteSystem_Alloc
	mov r1, #0x79
	lsl r1, r1, #2
	str r0, [r4, r1]
	ldr r0, [r4, r1]
	ldr r1, _ov77_021E592C_pool_1
	ldr r2, _ov77_021E592C_pool_2
	mov r3, #3
	bl SpriteSystem_Init
	ldr r0, [r4]
	bl thunk_ClearMainOAM
	ldr r0, [r4]
	bl thunk_ClearSubOAM
	mov r0, #0x79
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	bl SpriteManager_New
	mov r1, #0x7A
	lsl r1, r1, #2
	str r0, [r4, r1]
	sub r0, r1, #4
	ldr r0, [r4, r0]
	ldr r1, [r4, r1]
	mov r2, #0x17
	bl SpriteSystem_InitSprites
	mov r3, #0
	mov r1, #0x79
	str r3, [sp]
	lsl r1, r1, #2
	ldr r0, [r4, r1]
	add r1, r1, #4
	ldr r1, [r4, r1]
	ldr r2, _ov77_021E592C_pool_3
	bl SpriteSystem_LoadResourceDataFromFileIdListEx
	add sp, #4
	pop {r3-r4, pc}
	nop
_ov77_021E592C_pool_1:
	.word ov77_021E9E70
_ov77_021E592C_pool_2:
	.word ov77_021E9D98
_ov77_021E592C_pool_3:
	.word ov77_021E9D78

ov77_021E59A0:
	push {r4, lr}
	mov r1, #0x79
	mov r4, r0
	lsl r1, r1, #2
	ldr r0, [r4, r1]
	add r1, r1, #4
	ldr r1, [r4, r1]
	bl SpriteSystem_DestroySpriteManager
	mov r0, #0x7A
	mov r1, #0
	lsl r0, r0, #2
	str r1, [r4, r0]
	sub r0, r0, #4
	ldr r0, [r4, r0]
	bl SpriteSystem_Free
	mov r0, #0x79
	mov r1, #0
	lsl r0, r0, #2
	str r1, [r4, r0]
	bl GF_DestroyVramTransferManager
	ldr r0, [r4]
	bl thunk_ClearMainOAM
	ldr r0, [r4]
	bl thunk_ClearSubOAM
	pop {r4, pc}

ov77_021E59DC:
	push {r4, lr}
	mov r4, r0
	bl ov77_021E592C
	mov r0, r4
	bl ov77_021E5A28
	mov r0, r4
	bl ov77_021E5AE0
	mov r0, #0x10
	mov r1, #1
	bl GfGfx_EngineATogglePlanes
	mov r0, #0x10
	mov r1, #1
	bl GfGfx_EngineBTogglePlanes
	pop {r4, pc}
	.balign 4

ov77_021E5A04:
	push {r4, lr}
	mov r4, r0
	mov r0, #0x10
	mov r1, #0
	bl GfGfx_EngineATogglePlanes
	mov r0, #0x10
	mov r1, #0
	bl GfGfx_EngineBTogglePlanes
	mov r0, r4
	bl ov77_021E5B78
	mov r0, r4
	bl ov77_021E59A0
	pop {r4, pc}
	.balign 4

ov77_021E5A28:
	push {r3-r7, lr}
	mov r5, r0
	ldr r6, _ov77_021E5A28_pool_1
	mov r7, #0
	mov r4, r5
_ov77_021E5A28_branch_1:
	mov r0, #0x79
	mov r1, #0x7A
	lsl r0, r0, #2
	lsl r1, r1, #2
	ldr r0, [r5, r0]
	ldr r1, [r5, r1]
	mov r2, r6
	bl SpriteSystem_CreateSpriteFromResourceHeader
	mov r1, #0x7B
	lsl r1, r1, #2
	str r0, [r4, r1]
	mov r0, r1
	ldr r0, [r4, r0]
	mov r1, #1
	bl Sprite_SetDrawFlag
	mov r0, #0x7B
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #1
	bl Sprite_SetAnimActiveFlag
	add r7, r7, #1
	add r6, #0x28
	add r4, r4, #4
	cmp r7, #2
	ble _ov77_021E5A28_branch_1
	mov r7, #0x7E
	mov r6, #0
	mov r4, r5
	lsl r7, r7, #2
_ov77_021E5A28_branch_2:
	mov r0, #0x79
	mov r1, #0x7A
	lsl r0, r0, #2
	lsl r1, r1, #2
	ldr r0, [r5, r0]
	ldr r1, [r5, r1]
	ldr r2, _ov77_021E5A28_pool_2
	bl SpriteSystem_CreateSpriteFromResourceHeader
	mov r1, #0x7E
	lsl r1, r1, #2
	str r0, [r4, r1]
	mov r0, r1
	ldr r0, [r4, r0]
	mov r1, #0
	bl Sprite_SetDrawFlag
	mov r0, #0x7E
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #1
	bl Sprite_SetAnimActiveFlag
	mov r0, #0x7E
	lsl r0, r0, #2
	mov r1, #1
	ldr r0, [r4, r0]
	lsl r1, r1, #12
	bl Sprite_SetAnimSpeed
	ldr r0, [r4, r7]
	mov r1, #1
	bl Sprite_SetAffineOverwriteMode
	add r6, r6, #1
	add r4, r4, #4
	cmp r6, #5
	blt _ov77_021E5A28_branch_2
	mov r0, #0x7B
	lsl r0, r0, #2
	ldr r0, [r5, r0]
	mov r1, #0
	bl Sprite_SetPriority
	mov r0, #0x7D
	lsl r0, r0, #2
	ldr r0, [r5, r0]
	mov r1, #3
	bl Sprite_SetPriority
	pop {r3-r7, pc}
_ov77_021E5A28_pool_1:
	.word ov77_021E9F08
_ov77_021E5A28_pool_2:
	.word ov77_021E9F08+0x78

ov77_021E5AE0:
	push {r3-r7, lr}
	sub sp, #0x10
	mov r5, r0
	mov r0, #0
	str r0, [sp, #8]
	str r0, [sp, #4]
	mov r0, #0x28
	str r0, [sp]
_ov77_021E5AE0_branch_1:
	ldr r0, [sp]
	mov r7, #0
	lsl r0, r0, #16
	asr r0, r0, #16
	mov r6, #0x58
	str r0, [sp, #0xC]
_ov77_021E5AE0_branch_2:
	ldr r0, [sp, #4]
	mov r1, #0x7A
	add r0, r7, r0
	lsl r0, r0, #24
	lsr r0, r0, #22
	add r4, r5, r0
	mov r0, #0x79
	lsl r0, r0, #2
	lsl r1, r1, #2
	ldr r0, [r5, r0]
	ldr r1, [r5, r1]
	ldr r2, _ov77_021E5AE0_pool_1
	bl SpriteSystem_CreateSpriteFromResourceHeader
	mov r1, #0x92
	lsl r1, r1, #2
	str r0, [r4, r1]
	mov r0, r1
	lsl r1, r6, #16
	ldr r0, [r4, r0]
	ldr r2, [sp, #0xC]
	asr r1, r1, #16
	bl Sprite_SetPositionXY
	mov r0, #0x92
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #1
	bl Sprite_SetDrawFlag
	mov r0, #0x92
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #1
	bl Sprite_SetAnimActiveFlag
	mov r0, #0x92
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #3
	bl Sprite_SetPriority
	add r7, r7, #1
	add r6, #0x28
	cmp r7, #3
	blt _ov77_021E5AE0_branch_2
	ldr r0, [sp, #4]
	add r0, r0, #3
	str r0, [sp, #4]
	ldr r0, [sp]
	add r0, #0x18
	str r0, [sp]
	ldr r0, [sp, #8]
	add r0, r0, #1
	str r0, [sp, #8]
	cmp r0, #5
	blt _ov77_021E5AE0_branch_1
	add sp, #0x10
	pop {r3-r7, pc}
	nop
_ov77_021E5AE0_pool_1:
	.word ov77_021E9EE0

ov77_021E5B78:
	push {r3-r7, lr}
	mov r5, r0
	mov r7, #0x92
	mov r6, #0
	mov r4, r5
	lsl r7, r7, #2
_ov77_021E5B78_branch_1:
	ldr r0, [r4, r7]
	cmp r0, #0
	beq _ov77_021E5B78_branch_2
	bl Sprite_Delete
_ov77_021E5B78_branch_2:
	add r6, r6, #1
	add r4, r4, #4
	cmp r6, #0xF
	blt _ov77_021E5B78_branch_1
	mov r6, #0x7B
	mov r4, #0
	lsl r6, r6, #2
_ov77_021E5B78_branch_3:
	ldr r0, [r5, r6]
	cmp r0, #0
	beq _ov77_021E5B78_branch_4
	bl Sprite_Delete
_ov77_021E5B78_branch_4:
	add r4, r4, #1
	add r5, r5, #4
	cmp r4, #8
	blt _ov77_021E5B78_branch_3
	pop {r3-r7, pc}

ov77_021E5BB0:
	push {r3-r4, lr}
	sub sp, #4
	mov r4, r1
	ldr r1, [r0]
	add r3, r4, #4
	str r1, [sp]
	mov r1, #0x2F
	lsl r1, r1, #4
	ldr r0, [r0, r1]
	mov r1, r2
	mov r2, #0
	bl GfGfxLoader_GetScrnDataFromOpenNarc
	str r0, [r4]
	ldr r0, [r4, #4]
	ldrh r0, [r0]
	lsr r0, r0, #3
	strb r0, [r4, #0xC]
	ldr r0, [r4, #4]
	ldrh r0, [r0, #2]
	lsr r0, r0, #3
	strb r0, [r4, #0xD]
	ldr r0, [r4, #4]
	add r0, #0xC
	str r0, [r4, #8]
	add sp, #4
	pop {r3-r4, pc}
	.balign 4

ov77_021E5BE8:
	push {r3-r7, lr}
	sub sp, #0x10
	mov r5, r0
	mov r0, #0x19
	lsl r0, r0, #4
	mov r4, #0
	add r6, r5, r0
_ov77_021E5BE8_branch_1:
	add r0, r4, #2
	lsl r7, r0, #4
	add r0, r6, r7
	mov r1, #5
	bl FillWindowPixelBuffer
	mov r0, #0x5D
	mov r2, #6
	lsl r0, r0, #2
	lsl r2, r2, #6
	ldr r0, [r5, r0]
	ldr r2, [r5, r2]
	add r1, r4, #4
	bl ReadMsgDataIntoString
	mov r0, #0
	str r0, [sp]
	mov r0, #0xFF
	str r0, [sp, #4]
	ldr r0, _ov77_021E5BE8_pool_1
	mov r2, #6
	str r0, [sp, #8]
	mov r0, #0
	str r0, [sp, #0xC]
	lsl r2, r2, #6
	mov r1, #0
	ldr r2, [r5, r2]
	add r0, r6, r7
	mov r3, r1
	bl AddTextPrinterParameterizedWithColor
	add r0, r6, r7
	bl ScheduleWindowCopyToVram
	add r4, r4, #1
	cmp r4, #3
	blt _ov77_021E5BE8_branch_1
	add sp, #0x10
	pop {r3-r7, pc}
_ov77_021E5BE8_pool_1:
	.word 0x00030405

ov77_021E5C48:
	push {r3-r5, lr}
	ldr r4, _ov77_021E5C48_pool_1
	mov r5, r0
_ov77_021E5C48_branch_1:
	ldr r1, [r5, #0xC]
	mov r0, r5
	lsl r1, r1, #2
	ldr r1, [r4, r1]
	blx r1
	cmp r0, #1
	beq _ov77_021E5C48_branch_1
	cmp r0, #2
	bne _ov77_021E5C48_branch_2
	mov r0, #1
	pop {r3-r5, pc}
_ov77_021E5C48_branch_2:
	mov r0, #0
	pop {r3-r5, pc}
_ov77_021E5C48_pool_1:
	.word ov77_021E9FAC

ov77_021E5C6C:
	push {r3-r5, lr}
	mov r5, r0
	mov r4, r1
	bl System_GetTouchNew
	cmp r0, #0
	beq _ov77_021E5C6C_branch_2
	mov r0, #1
	str r0, [r5, #0x20]
	ldr r0, [r5, #0x6C]
	lsl r0, r0, #26
	lsr r0, r0, #31
	bne _ov77_021E5C6C_branch_1
	ldr r0, _ov77_021E5C6C_pool_1
	bl TouchscreenHitbox_TouchNewIsIn
	cmp r0, #0
	beq _ov77_021E5C6C_branch_1
	ldr r0, _ov77_021E5C6C_pool_2
	bl PlaySE
	mov r0, #2
	pop {r3-r5, pc}
_ov77_021E5C6C_branch_1:
	mov r0, #1
	pop {r3-r5, pc}
_ov77_021E5C6C_branch_2:
	ldr r0, _ov77_021E5C6C_pool_3
	ldr r1, [r0, #0x48]
	ldr r0, _ov77_021E5C6C_pool_4
	tst r0, r1
	beq _ov77_021E5C6C_branch_3
	mov r0, #0
	str r0, [r5, #0x20]
_ov77_021E5C6C_branch_3:
	ldr r0, [r5, #0x6C]
	lsl r0, r0, #26
	lsr r0, r0, #31
	bne _ov77_021E5C6C_branch_4
	ldr r0, _ov77_021E5C6C_pool_3
	ldr r1, [r0, #0x48]
	mov r0, #2
	tst r0, r1
	beq _ov77_021E5C6C_branch_4
	ldr r0, _ov77_021E5C6C_pool_2
	bl PlaySE
	mov r0, #2
	pop {r3-r5, pc}
_ov77_021E5C6C_branch_4:
	ldr r0, _ov77_021E5C6C_pool_3
	ldr r0, [r0, #0x48]
	tst r0, r4
	beq _ov77_021E5C6C_branch_5
	mov r0, #1
	pop {r3-r5, pc}
_ov77_021E5C6C_branch_5:
	mov r0, #0
	pop {r3-r5, pc}
_ov77_021E5C6C_pool_1:
	.word ov77_021E9FA8
_ov77_021E5C6C_pool_2:
	.word 0x000005DC
_ov77_021E5C6C_pool_3:
	.word gSystem
_ov77_021E5C6C_pool_4:
	.word 0x00000CF3

ov77_021E5CE8:
	str r1, [r0, #0xC]
	mov r1, #0
	str r1, [r0, #0x10]
	str r1, [r0, #8]
	bx lr
	.balign 4

ov77_021E5CF4:
	str r1, [r0, #0xC]
	str r2, [r0, #0x10]
	mov r1, #0
	str r1, [r0, #8]
	bx lr
	.balign 4

ov77_021E5D00:
	push {r4, lr}
	mov r4, r0
	mov r1, #0
	str r1, [r4, #0x2C]
	mov r2, r4
	str r1, [r4, #0x30]
	mov r3, #0xC
	add r2, #0x4E
	strb r3, [r2]
	mov r2, r4
	mov r3, #2
	add r2, #0xA2
	strb r3, [r2]
	mov r2, r4
	mov r3, #3
	add r2, #0x3A
	strb r3, [r2]
	ldr r3, [r4, #0x6C]
	mov r2, #1
	bic r3, r2
	mov r2, #2
	bic r3, r2
	mov r2, #0x10
	bic r3, r2
	lsl r2, r3, #29
	str r3, [r4, #0x6C]
	lsr r2, r2, #31
	bne _ov77_021E5D00_branch_1
	bl ov77_021E72B4
	mov r0, r4
	mov r1, #0
	bl ov77_021E71EC
_ov77_021E5D00_branch_1:
	mov r0, r4
	mov r1, #1
	bl ov77_021E5CE8
	mov r0, #1
	pop {r4, pc}

ov77_021E5D50:
	push {r4, lr}
	mov r4, r0
	mov r1, #0x4D
	ldrsb r1, [r4, r1]
	cmp r1, #0
	beq _ov77_021E5D50_branch_3
	ldr r1, [r4, #8]
	cmp r1, #0
	beq _ov77_021E5D50_branch_1
	cmp r1, #1
	beq _ov77_021E5D50_branch_2
	b _ov77_021E5D50_branch_3
_ov77_021E5D50_branch_1:
	bl ov77_021E8B9C
	ldr r0, [r4, #8]
	add r0, r0, #1
	str r0, [r4, #8]
	mov r0, #0
	pop {r4, pc}
_ov77_021E5D50_branch_2:
	ldr r0, [r4, #0x34]
	cmp r0, #0
	beq _ov77_021E5D50_branch_3
	mov r0, #0
	pop {r4, pc}
_ov77_021E5D50_branch_3:
	ldr r1, [r4, #0x6C]
	lsl r0, r1, #29
	lsr r0, r0, #31
	beq _ov77_021E5D50_branch_4
	mov r0, #4
	bic r1, r0
	str r1, [r4, #0x6C]
	mov r0, r4
	mov r1, #4
	bl ov77_021E5CE8
	mov r0, #0
	pop {r4, pc}
_ov77_021E5D50_branch_4:
	mov r0, r4
	mov r1, #2
	bl ov77_021E5CE8
	mov r0, #1
	pop {r4, pc}
	.balign 4

ov77_021E5DA8:
	push {r4, lr}
	mov r1, #0x40
	mov r4, r0
	bl ov77_021E5C6C
	cmp r0, #0
	bne _ov77_021E5DA8_branch_1
	mov r0, #0
	pop {r4, pc}
_ov77_021E5DA8_branch_1:
	cmp r0, #2
	bne _ov77_021E5DA8_branch_2
	mov r0, r4
	mov r1, #0x19
	mov r2, #2
	bl ov77_021E5CF4
	mov r0, #0
	pop {r4, pc}
_ov77_021E5DA8_branch_2:
	mov r1, #3
	str r1, [r4, #0x30]
	ldr r0, [r4, #0x28]
	mov r2, #0
	sub r1, r0, r1
	mov r0, r4
	str r1, [r4, #0x28]
	bl ov77_021E7324
	mov r0, r4
	mov r1, #1
	bl ov77_021E7868
	mov r0, r4
	mov r1, #1
	bl ov77_021E78C4
	mov r0, #0
	mov r1, r4
	str r0, [r4, #0x34]
	mov r0, r4
	add r1, #0x34
	mov r2, #8
	bl ov77_021E8514
	mov r0, r4
	mov r1, #1
	bl ov77_021E72B4
	mov r0, r4
	mov r1, #3
	bl ov77_021E5CE8
	ldr r0, _ov77_021E5DA8_pool_1
	bl PlaySE
	mov r0, #0
	pop {r4, pc}
_ov77_021E5DA8_pool_1:
	.word 0x000005ED

ov77_021E5E1C:
	push {r4, lr}
	mov r4, r0
	ldr r1, [r4, #0x34]
	cmp r1, #0
	beq _ov77_021E5E1C_branch_1
	mov r0, #0
	pop {r4, pc}
_ov77_021E5E1C_branch_1:
	mov r1, #0xC0
	bl ov77_021E5C6C
	cmp r0, #0
	bne _ov77_021E5E1C_branch_2
	mov r0, #0
	pop {r4, pc}
_ov77_021E5E1C_branch_2:
	cmp r0, #2
	bne _ov77_021E5E1C_branch_3
	ldr r1, [r4, #0x6C]
	mov r0, #2
	orr r0, r1
	str r0, [r4, #0x6C]
	mov r0, r4
	mov r1, #0x19
	mov r2, #3
	bl ov77_021E5CF4
	mov r0, #0
	pop {r4, pc}
_ov77_021E5E1C_branch_3:
	mov r0, r4
	mov r1, #4
	bl ov77_021E5CE8
	mov r0, r4
	mov r1, #1
	bl ov77_021E71EC
	mov r0, #1
	pop {r4, pc}
	.balign 4

ov77_021E5E68:
	push {r4, lr}
	mov r4, r0
	bl ov77_021E6B3C
	mov r0, r4
	bl ov77_021E8DB0
	mov r0, r4
	mov r1, #0
	bl ov77_021E8D98
	mov r0, r4
	mov r1, #1
	bl ov77_021E8D98
	mov r0, r4
	mov r1, #2
	bl ov77_021E8D98
	mov r0, r4
	mov r1, #2
	bl ov77_021E7308
	mov r0, r4
	mov r1, #0
	mov r2, #4
	bl ov77_021E7904
	mov r0, r4
	mov r1, #2
	bl ov77_021E72B4
	mov r0, r4
	mov r1, #5
	bl ov77_021E5CE8
	ldr r0, _ov77_021E5E68_pool_1
	bl PlaySE
	mov r0, #0
	pop {r4, pc}
	nop
_ov77_021E5E68_pool_1:
	.word 0x000005EE

ov77_021E5EC0:
	push {r4, lr}
	mov r4, r0
	ldr r1, [r4, #8]
	cmp r1, #0
	beq _ov77_021E5EC0_branch_1
	cmp r1, #1
	beq _ov77_021E5EC0_branch_2
	b _ov77_021E5EC0_branch_4
_ov77_021E5EC0_branch_1:
	mov r1, #1
	bl ov77_021E5C6C
	cmp r0, #1
	bne _ov77_021E5EC0_branch_4
	mov r0, r4
	mov r1, #0
	bl ov77_021E8E38
	mov r0, r4
	mov r1, #0
	bl ov77_021E78F8
	mov r0, r4
	mov r1, #1
	mov r2, #4
	bl ov77_021E7904
	ldr r0, [r4, #8]
	add r0, r0, #1
	str r0, [r4, #8]
	b _ov77_021E5EC0_branch_4
_ov77_021E5EC0_branch_2:
	add r4, #0xAE
	ldrb r1, [r4]
	cmp r1, #0
	beq _ov77_021E5EC0_branch_3
	mov r0, #0
	pop {r4, pc}
_ov77_021E5EC0_branch_3:
	mov r1, #6
	bl ov77_021E5CE8
_ov77_021E5EC0_branch_4:
	mov r0, #0
	pop {r4, pc}
	.balign 4

ov77_021E5F14:
	push {r4, lr}
	mov r4, r0
	ldr r1, [r4, #8]
	cmp r1, #0
	beq _ov77_021E5F14_branch_1
	cmp r1, #1
	beq _ov77_021E5F14_branch_2
	cmp r1, #2
	beq _ov77_021E5F14_branch_6
	b _ov77_021E5F14_branch_8
_ov77_021E5F14_branch_1:
	mov r1, #1
	bl ov77_021E5C6C
	cmp r0, #1
	bne _ov77_021E5F14_branch_8
	mov r0, r4
	mov r1, #1
	bl ov77_021E8E38
	mov r0, r4
	mov r1, #1
	bl ov77_021E78F8
	ldr r0, [r4, #8]
	add r0, r0, #1
	str r0, [r4, #8]
	b _ov77_021E5F14_branch_8
_ov77_021E5F14_branch_2:
	mov r1, r4
	add r1, #0xCA
	ldrb r1, [r1]
	cmp r1, #0
	beq _ov77_021E5F14_branch_3
	mov r0, #0
	pop {r4, pc}
_ov77_021E5F14_branch_3:
	bl ov77_021E6C20
	cmp r0, #0
	bne _ov77_021E5F14_branch_4
	mov r0, r4
	mov r1, #7
	bl ov77_021E5CE8
	mov r0, #0
	pop {r4, pc}
_ov77_021E5F14_branch_4:
	mov r2, #0
	str r2, [r4, #0x34]
	ldr r1, [r4, #0x6C]
	mov r0, r4
	lsl r1, r1, #27
	lsr r1, r1, #31
	mov r3, #8
	bl ov77_021E85E8
	ldr r0, [r4, #0x6C]
	lsl r0, r0, #27
	lsr r0, r0, #31
	beq _ov77_021E5F14_branch_5
	mov r1, r4
	add r1, #0xA2
	ldrb r1, [r1]
	mov r2, r4
	mov r0, r4
	add r1, r1, #5
	add r2, #0x34
	mov r3, #8
	bl ov77_021E8364
_ov77_021E5F14_branch_5:
	ldr r0, [r4, #8]
	add r0, r0, #1
	str r0, [r4, #8]
	b _ov77_021E5F14_branch_8
_ov77_021E5F14_branch_6:
	ldr r1, [r4, #0x34]
	cmp r1, #0
	beq _ov77_021E5F14_branch_7
	mov r0, #0
	pop {r4, pc}
_ov77_021E5F14_branch_7:
	mov r1, #7
	bl ov77_021E5CE8
_ov77_021E5F14_branch_8:
	mov r0, #0
	pop {r4, pc}
	.balign 4

ov77_021E5FB8:
	push {r4, lr}
	mov r4, r0
	ldr r1, [r4, #8]
	cmp r1, #0
	beq _ov77_021E5FB8_branch_1
	cmp r1, #1
	beq _ov77_021E5FB8_branch_2
	cmp r1, #2
	beq _ov77_021E5FB8_branch_3
	b _ov77_021E5FB8_branch_5
_ov77_021E5FB8_branch_1:
	mov r1, #2
	mov r2, #4
	bl ov77_021E7904
	ldr r0, [r4, #8]
	add r0, r0, #1
	str r0, [r4, #8]
	b _ov77_021E5FB8_branch_5
_ov77_021E5FB8_branch_2:
	mov r1, #1
	bl ov77_021E5C6C
	cmp r0, #1
	bne _ov77_021E5FB8_branch_5
	mov r0, r4
	mov r1, #2
	bl ov77_021E8E38
	mov r0, r4
	mov r1, #2
	bl ov77_021E78F8
	ldr r0, [r4, #8]
	add r0, r0, #1
	str r0, [r4, #8]
	b _ov77_021E5FB8_branch_5
_ov77_021E5FB8_branch_3:
	add r4, #0xE6
	ldrb r1, [r4]
	cmp r1, #0
	beq _ov77_021E5FB8_branch_4
	mov r0, #0
	pop {r4, pc}
_ov77_021E5FB8_branch_4:
	mov r1, #8
	bl ov77_021E5CE8
_ov77_021E5FB8_branch_5:
	mov r0, #0
	pop {r4, pc}

ov77_021E6014:
	push {r3-r4, lr}
	sub sp, #0x14
	mov r4, r0
	mov r1, #0
	mov r2, r4
_ov77_021E6014_branch_1:
	mov r0, r2
	add r0, #0xAE
	ldrb r0, [r0]
	cmp r0, #0
	beq _ov77_021E6014_branch_2
	add sp, #0x14
	mov r0, #0
	pop {r3-r4, pc}
_ov77_021E6014_branch_2:
	add r1, r1, #1
	add r2, #0x1C
	cmp r1, #3
	blt _ov77_021E6014_branch_1
	mov r3, r4
	mov r0, r4
	mov r1, #1
	add r2, sp, #0
	add r3, #0x78
	bl ov77_021E8E48
	cmp r0, #0
	bne _ov77_021E6014_branch_3
	mov r0, r4
	mov r1, #0
	add r0, #0xA0
	b _ov77_021E6014_branch_4
_ov77_021E6014_branch_3:
	mov r0, r4
	ldr r1, [sp]
	add r0, #0xA0
	strb r1, [r0]
	mov r0, r4
	ldr r1, [r4, #0x78]
	add r0, #0xA1
_ov77_021E6014_branch_4:
	strb r1, [r0]
	mov r0, r4
	bl ov77_021E85C8
	mov r0, r4
	add r0, #0xA0
	ldrb r0, [r0]
	cmp r0, #0
	bne _ov77_021E6014_branch_5
	mov r0, r4
	mov r1, #0xA
	bl ov77_021E5CE8
	add sp, #0x14
	mov r0, #0
	pop {r3-r4, pc}
_ov77_021E6014_branch_5:
	cmp r0, #1
	bne _ov77_021E6014_branch_6
	ldr r1, [r4, #0x6C]
	mov r0, #4
	orr r0, r1
	str r0, [r4, #0x6C]
_ov77_021E6014_branch_6:
	mov r0, r4
	mov r1, #9
	bl ov77_021E5CE8
	mov r0, #1
	add sp, #0x14
	pop {r3-r4, pc}

ov77_021E6098:
	push {r3-r5, lr}
	mov r4, r0
	ldr r1, [r4, #8]
	cmp r1, #0
	beq _ov77_021E6098_branch_1
	cmp r1, #1
	beq _ov77_021E6098_branch_3
	cmp r1, #2
	beq _ov77_021E6098_branch_6
	b _ov77_021E6098_branch_11
_ov77_021E6098_branch_1:
	mov r1, r4
	add r1, #0xA0
	ldrb r1, [r1]
	mov r2, r4
	add r2, #0x34
	mov r3, #3
	bl ov77_021E8418
	mov r0, #3
	mov r2, r4
	str r0, [sp]
	add r2, #0xA0
	mov r3, r4
	ldrb r2, [r2]
	mov r0, r4
	mov r1, #0
	add r3, #0x34
	bl ov77_021E7A30
	mov r1, r4
	add r1, #0xA1
	ldrb r1, [r1]
	mov r0, r4
	mov r2, #0
	mov r3, #3
	bl ov77_021E799C
	mov r0, r4
	add r0, #0xA0
	ldrb r0, [r0]
	bl ov77_021E7188
	cmp r0, #0
	beq _ov77_021E6098_branch_2
	mov r2, r4
	mov r0, r4
	mov r1, #4
	add r2, #0x34
	bl ov77_021E7EA0
_ov77_021E6098_branch_2:
	ldr r0, [r4, #8]
	add r0, r0, #1
	str r0, [r4, #8]
	b _ov77_021E6098_branch_11
_ov77_021E6098_branch_3:
	ldr r1, [r4, #0x34]
	cmp r1, #0
	beq _ov77_021E6098_branch_4
	mov r0, #0
	pop {r3-r5, pc}
_ov77_021E6098_branch_4:
	bl ov77_021E6E48
	mov r1, r0
	mov r0, r4
	mov r2, #1
	bl ov77_021E8894
	ldr r0, [r4, #0x6C]
	lsl r0, r0, #29
	lsr r0, r0, #31
	bne _ov77_021E6098_branch_5
	mov r1, r4
	add r1, #0xA0
	ldrb r1, [r1]
	mov r0, r4
	bl ov77_021E7198
	mov r2, r4
	mov r1, r0
	mov r0, r4
	add r2, #0x34
	mov r3, #3
	bl ov77_021E7B04
_ov77_021E6098_branch_5:
	ldr r0, [r4, #8]
	add r0, r0, #1
	str r0, [r4, #8]
	b _ov77_021E6098_branch_11
_ov77_021E6098_branch_6:
	ldr r0, [r4, #0x34]
	cmp r0, #0
	beq _ov77_021E6098_branch_7
	mov r0, #0
	pop {r3-r5, pc}
_ov77_021E6098_branch_7:
	mov r0, r4
	add r0, #0xA0
	ldrb r0, [r0]
	bl ov77_021E7188
	mov r5, r0
	mov r0, r4
	mov r1, r5
	bl ov77_021E6A10
	cmp r0, #0
	bne _ov77_021E6098_branch_8
	mov r0, r4
	mov r1, #0x1A
	bl ov77_021E5CE8
	mov r0, #0
	pop {r3-r5, pc}
_ov77_021E6098_branch_8:
	cmp r5, #0
	beq _ov77_021E6098_branch_9
	mov r0, r4
	mov r1, #0xD
	bl ov77_021E5CE8
	b _ov77_021E6098_branch_10
_ov77_021E6098_branch_9:
	mov r0, r4
	mov r1, #0
	mov r2, #3
	bl ov77_021E741C
	mov r0, r4
	mov r1, #0xC
	bl ov77_021E5CE8
_ov77_021E6098_branch_10:
	mov r0, #0
	pop {r3-r5, pc}
_ov77_021E6098_branch_11:
	mov r0, #0
	pop {r3-r5, pc}

ov77_021E619C:
	push {r4, lr}
	mov r4, r0
	ldr r1, [r4, #8]
	cmp r1, #3
	bhi _ov77_021E619C_branch_7
	add r1, r1, r1
	add r1, pc
	ldrh r1, [r1, #6]
	lsl r1, r1, #16
	asr r1, r1, #16
	add pc, r1
_ov77_021E619C_table_1:
	.short _ov77_021E619C_case_1 - _ov77_021E619C_table_1 - 2
	.short _ov77_021E619C_case_2 - _ov77_021E619C_table_1 - 2
	.short _ov77_021E619C_case_3 - _ov77_021E619C_table_1 - 2
	.short _ov77_021E619C_case_4 - _ov77_021E619C_table_1 - 2
_ov77_021E619C_case_1:
	mov r1, r4
	add r1, #0xA2
	ldrb r1, [r1]
	cmp r1, #2
	beq _ov77_021E619C_branch_1
	mov r2, r4
	mov r1, #0xA
	add r2, #0x34
	mov r3, #3
	bl ov77_021E8418
_ov77_021E619C_branch_1:
	ldr r0, [r4, #8]
	add r0, r0, #1
	str r0, [r4, #8]
_ov77_021E619C_case_2:
	ldr r0, [r4, #0x34]
	cmp r0, #0
	beq _ov77_021E619C_branch_2
	mov r0, #0
	pop {r4, pc}
_ov77_021E619C_branch_2:
	ldr r0, [r4, #8]
	add r0, r0, #1
	str r0, [r4, #8]
_ov77_021E619C_case_3:
	mov r0, r4
	bl ov77_021E6EE0
	mov r1, r0
	mov r0, r4
	mov r2, #0
	bl ov77_021E8894
	mov r0, r4
	mov r1, #5
	bl ov77_021E7308
	ldr r0, [r4, #8]
	add r0, r0, #1
	str r0, [r4, #8]
	b _ov77_021E619C_branch_7
_ov77_021E619C_case_4:
	ldr r1, [r4, #0x34]
	cmp r1, #0
	beq _ov77_021E619C_branch_3
	mov r0, #0
	pop {r4, pc}
_ov77_021E619C_branch_3:
	mov r1, #0
	bl ov77_021E6A10
	cmp r0, #0
	bne _ov77_021E619C_branch_4
	mov r0, r4
	mov r1, #0x1A
	bl ov77_021E5CE8
	mov r0, #0
	pop {r4, pc}
_ov77_021E619C_branch_4:
	mov r0, r4
	add r0, #0x3A
	ldrb r0, [r0]
	cmp r0, #3
	bne _ov77_021E619C_branch_5
	mov r0, r4
	mov r1, #0xC
	bl ov77_021E5CE8
	b _ov77_021E619C_branch_6
_ov77_021E619C_branch_5:
	mov r0, r4
	mov r1, #0xB
	bl ov77_021E5CE8
_ov77_021E619C_branch_6:
	mov r0, #0
	pop {r4, pc}
_ov77_021E619C_branch_7:
	mov r0, #0
	pop {r4, pc}
	.balign 4

ov77_021E624C:
	push {r4, lr}
	mov r4, r0
	ldr r1, [r4, #8]
	cmp r1, #0
	beq _ov77_021E624C_branch_1
	cmp r1, #1
	beq _ov77_021E624C_branch_2
	b _ov77_021E624C_branch_4
_ov77_021E624C_branch_1:
	mov r1, r4
	mov r2, r4
	add r1, #0x39
	add r2, #0x3A
	mov r3, r4
	ldrb r1, [r1]
	ldrb r2, [r2]
	add r3, #0x34
	bl ov77_021E80E0
	ldr r0, [r4, #8]
	add r0, r0, #1
	str r0, [r4, #8]
	b _ov77_021E624C_branch_4
_ov77_021E624C_branch_2:
	ldr r1, [r4, #0x34]
	cmp r1, #0
	beq _ov77_021E624C_branch_3
	mov r0, #0
	pop {r4, pc}
_ov77_021E624C_branch_3:
	mov r1, r4
	add r1, #0x3A
	ldrb r2, [r1]
	mov r1, r4
	add r1, #0x39
	strb r2, [r1]
	ldr r2, [r4, #0x6C]
	mov r1, #0x80
	bic r2, r1
	mov r1, #0xC
	str r2, [r4, #0x6C]
	bl ov77_021E5CE8
	mov r0, #0
	pop {r4, pc}
_ov77_021E624C_branch_4:
	mov r0, #0
	pop {r4, pc}

ov77_021E62A4:
	push {r4, lr}
	mov r4, r0
	ldr r1, [r4, #0x6C]
	lsl r1, r1, #29
	lsr r1, r1, #31
	bne _ov77_021E62A4_branch_1
	mov r1, #0
	bl ov77_021E7868
	mov r0, r4
	mov r1, #0
	bl ov77_021E78C4
_ov77_021E62A4_branch_1:
	mov r0, r4
	mov r1, #3
	bl ov77_021E7308
	mov r0, r4
	mov r1, #0
	bl ov77_021E5CE8
	mov r0, #1
	pop {r4, pc}
	.balign 4

ov77_021E62D4:
	push {r4, lr}
	mov r4, r0
	ldr r1, [r4, #8]
	cmp r1, #0
	beq _ov77_021E62D4_branch_1
	cmp r1, #1
	beq _ov77_021E62D4_branch_2
	b _ov77_021E62D4_branch_4
_ov77_021E62D4_branch_1:
	mov r1, #1
	bl ov77_021E6A58
	mov r0, r4
	mov r1, #0
	bl ov77_021E7868
	mov r0, r4
	mov r1, #3
	bl ov77_021E7308
	mov r2, r4
	mov r0, r4
	mov r1, #3
	add r2, #0x34
	bl ov77_021E7EA0
	mov r1, r4
	mov r0, r4
	add r1, #0x34
	mov r2, #8
	bl ov77_021E8514
	mov r1, r4
	mov r0, r4
	add r1, #0x34
	mov r2, #8
	bl ov77_021E7748
	mov r2, r4
	mov r0, r4
	mov r1, #1
	add r2, #0x34
	mov r3, #8
	bl ov77_021E7678
	bl GF_GetCurrentPlayingBGM
	mov r1, #8
	bl StopBGM
	ldr r0, [r4, #8]
	add r0, r0, #1
	str r0, [r4, #8]
	b _ov77_021E62D4_branch_4
_ov77_021E62D4_branch_2:
	ldr r0, [r4, #0x34]
	cmp r0, #0
	beq _ov77_021E62D4_branch_3
	mov r0, #0
	pop {r4, pc}
_ov77_021E62D4_branch_3:
	ldr r0, _ov77_021E62D4_pool_1
	bl PlayBGM
	mov r0, r4
	mov r1, #0xF
	bl ov77_021E5CE8
_ov77_021E62D4_branch_4:
	mov r0, #1
	pop {r4, pc}
	nop
_ov77_021E62D4_pool_1:
	.word 0x0000048A

ov77_021E6360:
	push {r4, lr}
	mov r4, r0
	ldr r1, [r4, #8]
	cmp r1, #0
	beq _ov77_021E6360_branch_1
	cmp r1, #1
	beq _ov77_021E6360_branch_2
	b _ov77_021E6360_branch_4
_ov77_021E6360_branch_1:
	mov r1, #0
	bl ov77_021E6A58
	mov r2, r4
	mov r0, r4
	mov r1, #1
	add r2, #0x34
	bl ov77_021E7EA0
	mov r1, r4
	mov r0, r4
	add r1, #0x34
	mov r2, #8
	bl ov77_021E8514
	mov r1, r4
	mov r0, r4
	add r1, #0x34
	mov r2, #8
	bl ov77_021E7748
	mov r2, r4
	mov r0, r4
	mov r1, #0
	add r2, #0x34
	mov r3, #8
	bl ov77_021E7678
	bl GF_GetCurrentPlayingBGM
	mov r1, #8
	bl StopBGM
	ldr r0, [r4, #8]
	add r0, r0, #1
	str r0, [r4, #8]
	b _ov77_021E6360_branch_4
_ov77_021E6360_branch_2:
	ldr r0, [r4, #0x34]
	cmp r0, #0
	beq _ov77_021E6360_branch_3
	mov r0, #0
	pop {r4, pc}
_ov77_021E6360_branch_3:
	ldr r0, _ov77_021E6360_pool_1
	bl PlayBGM
	mov r0, r4
	mov r1, #0xC
	bl ov77_021E5CE8
_ov77_021E6360_branch_4:
	mov r0, #1
	pop {r4, pc}
	nop
_ov77_021E6360_pool_1:
	.word 0x0000042D

ov77_021E63DC:
	push {r4, lr}
	mov r4, r0
	mov r1, #0
	str r1, [r4, #0x2C]
	mov r1, r4
	mov r2, #8
	add r1, #0x4E
	strb r2, [r1]
	ldr r2, [r4, #0x6C]
	mov r1, #2
	bic r2, r1
	mov r1, #3
	str r2, [r4, #0x6C]
	bl ov77_021E72B4
	mov r0, r4
	mov r1, #0
	bl ov77_021E71EC
	mov r2, #0
	mov r1, r2
_ov77_021E63DC_branch_1:
	add r0, r4, r2
	add r0, #0x50
	add r2, r2, #1
	strb r1, [r0]
	cmp r2, #3
	blt _ov77_021E63DC_branch_1
	mov r0, r4
	mov r1, #0x10
	bl ov77_021E5CE8
	mov r0, #1
	pop {r4, pc}
	.balign 4

ov77_021E6420:
	push {r4, lr}
	mov r1, #0x40
	mov r4, r0
	bl ov77_021E5C6C
	cmp r0, #0
	bne _ov77_021E6420_branch_1
	mov r0, #0
	pop {r4, pc}
_ov77_021E6420_branch_1:
	cmp r0, #2
	bne _ov77_021E6420_branch_2
	mov r0, r4
	mov r1, #0x19
	mov r2, #0x10
	bl ov77_021E5CF4
	mov r0, #0
	pop {r4, pc}
_ov77_021E6420_branch_2:
	ldr r1, [r4, #0x28]
	ldr r0, [r4, #0x30]
	mov r2, #0
	sub r1, r1, r0
	mov r0, r4
	str r1, [r4, #0x28]
	bl ov77_021E7324
	mov r0, r4
	mov r1, #1
	bl ov77_021E7868
	mov r0, r4
	mov r1, #1
	bl ov77_021E78C4
	mov r0, #0
	mov r1, r4
	str r0, [r4, #0x34]
	mov r0, r4
	add r1, #0x34
	mov r2, #8
	bl ov77_021E8514
	mov r0, r4
	mov r1, #2
	bl ov77_021E7308
	mov r0, r4
	mov r1, #1
	bl ov77_021E72B4
	mov r0, r4
	mov r1, #0x11
	bl ov77_021E5CE8
	ldr r0, _ov77_021E6420_pool_1
	bl PlaySE
	mov r0, #0
	pop {r4, pc}
	nop
_ov77_021E6420_pool_1:
	.word 0x000005ED

ov77_021E649C:
	push {r4, lr}
	mov r4, r0
	ldr r1, [r4, #0x34]
	cmp r1, #0
	beq _ov77_021E649C_branch_1
	mov r0, #0
	pop {r4, pc}
_ov77_021E649C_branch_1:
	mov r1, #0xC0
	bl ov77_021E5C6C
	cmp r0, #0
	bne _ov77_021E649C_branch_2
	mov r0, #0
	pop {r4, pc}
_ov77_021E649C_branch_2:
	cmp r0, #2
	bne _ov77_021E649C_branch_3
	ldr r1, [r4, #0x6C]
	mov r0, #2
	orr r0, r1
	str r0, [r4, #0x6C]
	mov r0, r4
	mov r1, #0x19
	mov r2, #0x11
	bl ov77_021E5CF4
	mov r0, #0
	pop {r4, pc}
_ov77_021E649C_branch_3:
	mov r0, r4
	mov r1, #0x12
	bl ov77_021E5CE8
	mov r0, r4
	mov r1, #1
	bl ov77_021E71EC
	mov r0, #1
	pop {r4, pc}
	.balign 4

ov77_021E64E8:
	push {r4, lr}
	mov r4, r0
	bl ov77_021E6CD8
	mov r0, r4
	bl ov77_021E8DB0
	mov r0, r4
	mov r1, #0
	bl ov77_021E8D98
	mov r0, r4
	mov r1, #1
	bl ov77_021E8D98
	mov r0, r4
	mov r1, #2
	bl ov77_021E8D98
	mov r1, #0
	mov r0, r4
	mov r2, r4
	str r1, [r4, #0x34]
	add r0, #0x43
	strb r1, [r0]
	mov r0, r4
	add r0, #0x44
	strb r1, [r0]
	mov r0, r4
	mov r1, #1
	add r2, #0x34
	mov r3, #8
	bl ov77_021E85E8
	mov r1, r4
	add r1, #0x3B
	ldrb r1, [r1]
	mov r2, r4
	mov r0, r4
	add r1, r1, #7
	add r2, #0x34
	mov r3, #8
	bl ov77_021E8364
	mov r2, r4
	add r2, #0x3B
	ldrb r2, [r2]
	mov r0, r4
	mov r1, #1
	bl ov77_021E741C
	mov r0, r4
	mov r1, #6
	bl ov77_021E7308
	mov r0, r4
	mov r1, #2
	bl ov77_021E72B4
	mov r0, r4
	mov r1, #0x13
	bl ov77_021E5CE8
	ldr r0, _ov77_021E64E8_pool_1
	bl PlaySE
	mov r0, #0
	pop {r4, pc}
_ov77_021E64E8_pool_1:
	.word 0x000005EE

ov77_021E6574:
	push {r3-r7, lr}
	mov r5, r0
	ldr r0, [r5, #8]
	cmp r0, #0
	beq _ov77_021E6574_branch_1
	cmp r0, #1
	beq _ov77_021E6574_branch_5
	cmp r0, #2
	beq _ov77_021E6574_branch_8
	b _ov77_021E6574_branch_11
_ov77_021E6574_branch_1:
	ldr r0, [r5, #0x34]
	cmp r0, #0
	bgt _ov77_021E6574_branch_12
	mov r4, #0
	mov r6, r5
	mov r7, r4
	add r6, #0x43
_ov77_021E6574_branch_2:
	add r0, r5, r4
	add r0, #0x50
	ldrb r0, [r0]
	cmp r0, #0
	beq _ov77_021E6574_branch_3
	mov r0, r5
	mov r1, r4
	mov r2, r7
	bl ov77_021E78EC
	ldrb r0, [r6]
	add r0, r0, #1
	strb r0, [r6]
_ov77_021E6574_branch_3:
	add r4, r4, #1
	cmp r4, #3
	blt _ov77_021E6574_branch_2
	mov r0, r5
	add r0, #0x43
	ldrb r0, [r0]
	cmp r0, #0
	bne _ov77_021E6574_branch_4
	mov r0, r5
	mov r1, #0x14
	bl ov77_021E5CE8
	mov r0, #0
	pop {r3-r7, pc}
_ov77_021E6574_branch_4:
	mov r0, #4
	str r0, [r5, #0x70]
	ldr r0, [r5, #8]
	add r0, r0, #1
	str r0, [r5, #8]
	b _ov77_021E6574_branch_12
_ov77_021E6574_branch_5:
	ldr r0, [r5, #0x70]
	sub r0, r0, #1
	str r0, [r5, #0x70]
	cmp r0, #0
	bgt _ov77_021E6574_branch_12
	mov r4, #0
_ov77_021E6574_branch_6:
	add r0, r5, r4
	add r0, #0x50
	ldrb r0, [r0]
	cmp r0, #0
	beq _ov77_021E6574_branch_7
	mov r0, r5
	mov r1, r4
	bl ov77_021E8E38
_ov77_021E6574_branch_7:
	add r4, r4, #1
	cmp r4, #3
	blt _ov77_021E6574_branch_6
	ldr r0, [r5, #8]
	add r0, r0, #1
	str r0, [r5, #8]
	b _ov77_021E6574_branch_12
_ov77_021E6574_branch_8:
	mov r2, #0
	mov r1, r5
_ov77_021E6574_branch_9:
	add r0, r5, r2
	add r0, #0x50
	ldrb r0, [r0]
	cmp r0, #0
	beq _ov77_021E6574_branch_10
	mov r0, r1
	add r0, #0xAE
	ldrb r0, [r0]
	cmp r0, #0
	beq _ov77_021E6574_branch_10
	mov r0, #0
	pop {r3-r7, pc}
_ov77_021E6574_branch_10:
	add r2, r2, #1
	add r1, #0x1C
	cmp r2, #3
	blt _ov77_021E6574_branch_9
_ov77_021E6574_branch_11:
	mov r0, r5
	mov r1, #0x14
	bl ov77_021E5CE8
	mov r0, #0
	str r0, [r5, #8]
_ov77_021E6574_branch_12:
	mov r0, #0
	pop {r3-r7, pc}

ov77_021E6638:
	push {r4, lr}
	mov r4, r0
	ldr r1, [r4, #8]
	cmp r1, #0
	beq _ov77_021E6638_branch_1
	cmp r1, #1
	beq _ov77_021E6638_branch_5
	cmp r1, #2
	beq _ov77_021E6638_branch_6
	b _ov77_021E6638_branch_9
_ov77_021E6638_branch_1:
	mov r1, #0
_ov77_021E6638_branch_2:
	add r0, r4, r1
	add r0, #0x50
	ldrb r0, [r0]
	cmp r0, #0
	bne _ov77_021E6638_branch_3
	mov r0, r4
	add r0, #0x44
	strb r1, [r0]
	mov r0, r4
	add r0, #0x43
	ldrb r0, [r0]
	add r2, r0, #1
	mov r0, r4
	add r0, #0x43
	strb r2, [r0]
	mov r0, r4
	mov r2, #4
	bl ov77_021E7904
	b _ov77_021E6638_branch_4
_ov77_021E6638_branch_3:
	add r1, r1, #1
	cmp r1, #3
	blt _ov77_021E6638_branch_2
_ov77_021E6638_branch_4:
	ldr r0, [r4, #8]
	add r0, r0, #1
	str r0, [r4, #8]
_ov77_021E6638_branch_5:
	mov r0, r4
	mov r1, #1
	bl ov77_021E5C6C
	cmp r0, #1
	bne _ov77_021E6638_branch_9
	mov r1, r4
	add r1, #0x44
	ldrb r1, [r1]
	mov r0, r4
	bl ov77_021E78F8
	mov r1, r4
	add r1, #0x44
	ldrb r1, [r1]
	mov r0, r4
	bl ov77_021E8E38
	ldr r0, [r4, #8]
	add r0, r0, #1
	str r0, [r4, #8]
	b _ov77_021E6638_branch_9
_ov77_021E6638_branch_6:
	mov r1, r4
	add r1, #0x44
	ldrb r1, [r1]
	mov r2, #0x1C
	mul r2, r1
	add r2, r4, r2
	add r2, #0xAE
	ldrb r2, [r2]
	cmp r2, #0
	beq _ov77_021E6638_branch_7
	mov r0, #0
	pop {r4, pc}
_ov77_021E6638_branch_7:
	mov r2, #0
	bl ov77_021E78EC
	mov r0, r4
	add r0, #0x44
	ldrb r0, [r0]
	mov r1, #1
	add r0, r4, r0
	add r0, #0x50
	strb r1, [r0]
	mov r0, r4
	add r0, #0x43
	ldrb r0, [r0]
	cmp r0, #3
	bcs _ov77_021E6638_branch_8
	mov r0, #0
	str r0, [r4, #8]
	b _ov77_021E6638_branch_9
_ov77_021E6638_branch_8:
	mov r0, r4
	mov r1, #0x15
	bl ov77_021E5CE8
_ov77_021E6638_branch_9:
	mov r0, #0
	pop {r4, pc}
	.balign 4

ov77_021E66F8:
	push {r4, lr}
	mov r4, r0
	mov r1, #0
	mov r2, r4
_ov77_021E66F8_branch_1:
	mov r0, r2
	add r0, #0xAE
	ldrb r0, [r0]
	cmp r0, #0
	beq _ov77_021E66F8_branch_2
	mov r0, #0
	pop {r4, pc}
_ov77_021E66F8_branch_2:
	add r1, r1, #1
	add r2, #0x1C
	cmp r1, #3
	blt _ov77_021E66F8_branch_1
	mov r0, r4
	bl ov77_021E85C8
	mov r0, r4
	mov r1, #1
	bl ov77_021E8EF8
	cmp r0, #0
	bge _ov77_021E66F8_branch_3
	mov r0, r4
	mov r1, #0x17
	bl ov77_021E5CE8
	b _ov77_021E66F8_branch_4
_ov77_021E66F8_branch_3:
	mov r0, r4
	add r0, #0x3B
	ldrb r1, [r0]
	mov r0, r4
	add r0, #0xA0
	strb r1, [r0]
	mov r0, r4
	add r0, #0x40
	ldrb r0, [r0]
	add r1, r0, #1
	mov r0, r4
	add r0, #0x40
	strb r1, [r0]
	mov r0, r4
	mov r1, #0x16
	bl ov77_021E5CE8
_ov77_021E66F8_branch_4:
	mov r0, #1
	pop {r4, pc}

ov77_021E6758:
	push {r3-r7, lr}
	mov r5, r0
	ldr r1, [r5, #8]
	cmp r1, #0
	beq _ov77_021E6758_branch_1
	cmp r1, #1
	beq _ov77_021E6758_branch_3
	cmp r1, #2
	beq _ov77_021E6758_branch_5
	b _ov77_021E6758_branch_7
_ov77_021E6758_branch_1:
	mov r1, r5
	add r1, #0xA0
	ldrb r1, [r1]
	mov r2, r5
	add r2, #0x34
	add r1, r1, #7
	mov r3, #3
	bl ov77_021E8418
	mov r0, #3
	mov r2, r5
	str r0, [sp]
	add r2, #0x3B
	mov r3, r5
	ldrb r2, [r2]
	mov r0, r5
	mov r1, #1
	add r3, #0x34
	bl ov77_021E7A30
	mov r4, #0
	mov r6, r4
	mov r7, #3
_ov77_021E6758_branch_2:
	mov r0, r5
	mov r1, r4
	mov r2, r6
	mov r3, r7
	bl ov77_021E799C
	add r4, r4, #1
	cmp r4, #5
	blt _ov77_021E6758_branch_2
	ldr r0, [r5, #8]
	add r0, r0, #1
	str r0, [r5, #8]
	b _ov77_021E6758_branch_7
_ov77_021E6758_branch_3:
	ldr r1, [r5, #0x34]
	cmp r1, #0
	beq _ov77_021E6758_branch_4
	mov r0, #0
	pop {r3-r7, pc}
_ov77_021E6758_branch_4:
	mov r1, r5
	add r1, #0x42
	ldrb r1, [r1]
	mov r2, r5
	add r2, #0x34
	mov r3, #3
	bl ov77_021E7B04
	ldr r0, [r5, #8]
	add r0, r0, #1
	str r0, [r5, #8]
	b _ov77_021E6758_branch_7
_ov77_021E6758_branch_5:
	ldr r1, [r5, #0x34]
	cmp r1, #0
	beq _ov77_021E6758_branch_6
	mov r0, #0
	pop {r3-r7, pc}
_ov77_021E6758_branch_6:
	mov r1, #0x18
	bl ov77_021E5CE8
	mov r0, #0
	pop {r3-r7, pc}
_ov77_021E6758_branch_7:
	mov r0, #0
	pop {r3-r7, pc}
	.balign 4

ov77_021E67F0:
	push {r4, lr}
	mov r4, r0
	ldr r1, [r4, #8]
	cmp r1, #0
	beq _ov77_021E67F0_branch_1
	cmp r1, #1
	beq _ov77_021E67F0_branch_2
	cmp r1, #2
	beq _ov77_021E67F0_branch_4
	b _ov77_021E67F0_branch_6
_ov77_021E67F0_branch_1:
	mov r2, r4
	mov r1, #0xA
	add r2, #0x34
	mov r3, #3
	bl ov77_021E8418
	ldr r0, [r4, #8]
	add r0, r0, #1
	str r0, [r4, #8]
	b _ov77_021E67F0_branch_6
_ov77_021E67F0_branch_2:
	ldr r1, [r4, #0x34]
	cmp r1, #0
	beq _ov77_021E67F0_branch_3
	mov r0, #0
	pop {r4, pc}
_ov77_021E67F0_branch_3:
	mov r1, #0x1E
	str r1, [r4, #0x34]
	mov r1, #5
	bl ov77_021E7308
	ldr r0, [r4, #8]
	add r0, r0, #1
	str r0, [r4, #8]
	b _ov77_021E67F0_branch_6
_ov77_021E67F0_branch_4:
	ldr r1, [r4, #0x34]
	sub r1, r1, #1
	str r1, [r4, #0x34]
	beq _ov77_021E67F0_branch_5
	mov r0, #0
	pop {r4, pc}
_ov77_021E67F0_branch_5:
	mov r1, #0x18
	bl ov77_021E5CE8
	mov r0, #0
	pop {r4, pc}
_ov77_021E67F0_branch_6:
	mov r0, #0
	pop {r4, pc}
	.balign 4

ov77_021E6850:
	push {r3-r5, lr}
	mov r5, r0
	add r0, #0x3E
	ldrb r0, [r0]
	mov r4, #1
	add r1, r0, #1
	mov r0, r5
	add r0, #0x3E
	strb r1, [r0]
	mov r0, r5
	add r0, #0x3E
	ldrb r1, [r0]
	mov r0, r5
	add r0, #0x3F
	ldrb r0, [r0]
	cmp r1, r0
	bcc _ov77_021E6850_branch_1
	mov r4, #0
_ov77_021E6850_branch_1:
	mov r0, r5
	mov r1, r4
	bl ov77_021E6A10
	cmp r0, #0
	bne _ov77_021E6850_branch_2
	mov r0, r5
	mov r1, #0x1A
	bl ov77_021E5CE8
	mov r0, #0
	pop {r3-r5, pc}
_ov77_021E6850_branch_2:
	cmp r4, #0
	bne _ov77_021E6850_branch_3
	mov r0, r5
	mov r1, #0xE
	bl ov77_021E5CE8
	mov r0, #1
	pop {r3-r5, pc}
_ov77_021E6850_branch_3:
	mov r0, r5
	mov r1, #0
	add r0, #0x42
	strb r1, [r0]
	mov r0, r5
	mov r1, #1
	mov r2, #3
	bl ov77_021E741C
	mov r0, r5
	mov r1, #0
	bl ov77_021E7868
	mov r0, r5
	mov r1, #0
	bl ov77_021E78C4
	mov r0, r5
	mov r1, #3
	bl ov77_021E7308
	mov r0, r5
	mov r1, #0xF
	bl ov77_021E5CE8
	mov r0, #1
	pop {r3-r5, pc}
	.balign 4

ov77_021E68D4:
	push {r3-r4, lr}
	sub sp, #4
	mov r4, r0
	ldr r1, [r4, #8]
	cmp r1, #0
	beq _ov77_021E68D4_branch_1
	cmp r1, #1
	beq _ov77_021E68D4_branch_2
	b _ov77_021E68D4_branch_5
_ov77_021E68D4_branch_1:
	mov r1, #2
	bl ov77_021E71EC
	mov r0, r4
	mov r1, #0
	bl ov77_021E721C
	mov r1, #0
	ldr r0, _ov77_021E68D4_pool_1
	mov r2, r1
	mov r3, #0x1F
	str r1, [sp]
	blx G2x_SetBlendAlpha_
	mov r1, #0x1E
	mov r2, r1
	ldr r0, _ov77_021E68D4_pool_1
	sub r2, #0x26
	blx G2x_SetBlendBrightness_
	mov r0, r4
	bl ov77_021E7074
	ldr r0, [r4, #8]
	add r0, r0, #1
	str r0, [r4, #8]
	b _ov77_021E68D4_branch_5
_ov77_021E68D4_branch_2:
	bl ov77_021E70D4
	cmp r0, #0
	bne _ov77_021E68D4_branch_3
	add sp, #4
	mov r0, #0
	pop {r3-r4, pc}
_ov77_021E68D4_branch_3:
	cmp r0, #2
	bne _ov77_021E68D4_branch_4
	mov r0, r4
	mov r1, #0x1B
	bl ov77_021E5CE8
	b _ov77_021E68D4_branch_5
_ov77_021E68D4_branch_4:
	mov r0, r4
	bl ov77_021E7280
	mov r0, r4
	mov r1, #0
	bl ov77_021E71EC
	mov r1, #0
	ldr r0, _ov77_021E68D4_pool_1
	mov r2, r1
	blx G2x_SetBlendBrightness_
	mov r0, #6
	str r0, [sp]
	ldr r0, _ov77_021E68D4_pool_1
	mov r1, #4
	mov r2, #0x10
	mov r3, #0x1A
	blx G2x_SetBlendAlpha_
	ldr r1, [r4, #0x10]
	mov r0, r4
	bl ov77_021E5CE8
_ov77_021E68D4_branch_5:
	mov r0, #0
	add sp, #4
	pop {r3-r4, pc}
	nop
_ov77_021E68D4_pool_1:
	.word 0x04001050

ov77_021E6974:
	push {r3-r4, lr}
	sub sp, #4
	mov r4, r0
	ldr r1, [r4, #8]
	cmp r1, #0
	beq _ov77_021E6974_branch_1
	cmp r1, #1
	beq _ov77_021E6974_branch_2
	b _ov77_021E6974_branch_5
_ov77_021E6974_branch_1:
	mov r1, r4
	add r1, #0x26
	ldrb r1, [r1]
	bl ov77_021E721C
	mov r1, #0
	ldr r0, _ov77_021E6974_pool_1
	mov r2, r1
	mov r3, #0x1F
	str r1, [sp]
	blx G2x_SetBlendAlpha_
	mov r1, #0x1E
	mov r2, r1
	ldr r0, _ov77_021E6974_pool_1
	sub r2, #0x26
	blx G2x_SetBlendBrightness_
	ldr r0, [r4, #8]
	add r0, r0, #1
	str r0, [r4, #8]
	b _ov77_021E6974_branch_5
_ov77_021E6974_branch_2:
	ldr r0, _ov77_021E6974_pool_2
	ldr r1, [r0, #0x48]
	ldr r0, _ov77_021E6974_pool_3
	tst r0, r1
	beq _ov77_021E6974_branch_3
	mov r0, #0
	str r0, [r4, #0x20]
_ov77_021E6974_branch_3:
	ldr r0, _ov77_021E6974_pool_2
	ldr r1, [r0, #0x48]
	mov r0, #3
	tst r0, r1
	beq _ov77_021E6974_branch_4
	mov r0, r4
	mov r1, #0x1B
	bl ov77_021E5CE8
	b _ov77_021E6974_branch_5
_ov77_021E6974_branch_4:
	bl System_GetTouchNew
	cmp r0, #0
	beq _ov77_021E6974_branch_5
	mov r0, #1
	str r0, [r4, #0x20]
	mov r0, r4
	mov r1, #0x1B
	bl ov77_021E5CE8
_ov77_021E6974_branch_5:
	mov r0, #0
	add sp, #4
	pop {r3-r4, pc}
	nop
_ov77_021E6974_pool_1:
	.word 0x04001050
_ov77_021E6974_pool_2:
	.word gSystem
_ov77_021E6974_pool_3:
	.word 0x00000CF3

ov77_021E69FC:
	ldr r1, [r0, #0x6C]
	lsl r1, r1, #30
	lsr r1, r1, #31
	beq _ov77_021E69FC_branch_1
	ldr r2, [r0, #0x28]
	ldr r1, [r0, #0x30]
	add r1, r2, r1
	str r1, [r0, #0x28]
_ov77_021E69FC_branch_1:
	mov r0, #2
	bx lr

ov77_021E6A10:
	ldr r3, [r0, #0x28]
	ldr r2, _ov77_021E6A10_pool_1
	cmp r3, r2
	blt _ov77_021E6A10_branch_1
	mov r1, #1
	add r0, #0x26
	strb r1, [r0]
	mov r0, #0
	bx lr
_ov77_021E6A10_branch_1:
	ldr r2, [r0, #0x6C]
	lsl r2, r2, #29
	lsr r2, r2, #31
	beq _ov77_021E6A10_branch_2
	mov r0, #1
	bx lr
_ov77_021E6A10_branch_2:
	cmp r1, #0
	beq _ov77_021E6A10_branch_3
	cmp r3, #1
	bge _ov77_021E6A10_branch_4
	mov r1, #3
	add r0, #0x26
	strb r1, [r0]
	mov r0, #0
	bx lr
_ov77_021E6A10_branch_3:
	cmp r3, #3
	bge _ov77_021E6A10_branch_4
	mov r1, #2
	add r0, #0x26
	strb r1, [r0]
	mov r0, #0
	bx lr
_ov77_021E6A10_branch_4:
	mov r0, #1
	bx lr
	nop
_ov77_021E6A10_pool_1:
	.word 0x0000C350

ov77_021E6A58:
	push {r4, lr}
	mov r4, r0
	cmp r1, #0
	ldr r1, [r4, #0x6C]
	bne _ov77_021E6A58_branch_3
	mov r0, #1
	bic r1, r0
	mov r0, r4
	str r1, [r4, #0x6C]
	mov r1, #0
	add r0, #0x3F
	strb r1, [r0]
	mov r0, r4
	mov r1, #1
	add r0, #0x39
	strb r1, [r0]
	mov r0, r4
	add r0, #0x4C
	ldrb r0, [r0]
	cmp r0, #5
	bhi _ov77_021E6A58_branch_1
	mov r1, #3
	blx _s32_div_f
	ldr r1, _ov77_021E6A58_pool_1
	ldrb r1, [r1, r0]
	b _ov77_021E6A58_branch_2
_ov77_021E6A58_branch_1:
	ldr r0, _ov77_021E6A58_pool_1
	ldrb r1, [r0, #2]
_ov77_021E6A58_branch_2:
	mov r0, r4
	add r0, #0x40
	ldrb r0, [r0]
	add r0, r1, r0
	neg r1, r0
	mov r0, r4
	add r0, #0x4D
	strb r1, [r0]
	ldr r1, [r4, #0x6C]
	mov r0, #0x40
	orr r0, r1
	str r0, [r4, #0x6C]
	mov r0, r4
	add r0, #0x4C
	ldrb r0, [r0]
	cmp r0, #0xA
	bcs _ov77_021E6A58_branch_5
	mov r0, r4
	add r0, #0x4C
	ldrb r0, [r0]
	add r1, r0, #1
	mov r0, r4
	add r0, #0x4C
	strb r1, [r0]
	b _ov77_021E6A58_branch_5
_ov77_021E6A58_branch_3:
	mov r0, #1
	bic r1, r0
	mov r0, #1
	orr r1, r0
	str r1, [r4, #0x6C]
	str r0, [r4, #0x30]
	mov r0, r4
	add r0, #0xA0
	ldrb r0, [r0]
	cmp r0, #6
	bne _ov77_021E6A58_branch_4
	mov r0, r4
	mov r1, #0xF
	add r0, #0x3F
	strb r1, [r0]
	ldr r0, [r4, #0x1C]
	bl GameStats_Inc
	b _ov77_021E6A58_branch_5
_ov77_021E6A58_branch_4:
	mov r0, r4
	mov r1, #8
	add r0, #0x3F
	strb r1, [r0]
_ov77_021E6A58_branch_5:
	mov r1, r4
	mov r0, #0
	add r1, #0x46
	strh r0, [r1]
	mov r1, r4
	add r1, #0x48
	strh r0, [r1]
	ldr r2, [r4, #0x6C]
	mov r1, #0x80
	bic r2, r1
	mov r1, r4
	str r2, [r4, #0x6C]
	add r1, #0x3E
	strb r0, [r1]
	mov r1, r4
	add r1, #0x40
	strb r0, [r1]
	mov r1, r4
	add r1, #0x4A
	strh r0, [r1]
	mov r1, r4
	add r1, #0x42
	strb r0, [r1]
	mov r2, r0
_ov77_021E6A58_branch_6:
	add r1, r4, r0
	add r1, #0x50
	strb r2, [r1]
	add r1, r4, r0
	add r1, #0x53
	add r0, r0, #1
	strb r2, [r1]
	cmp r0, #3
	blt _ov77_021E6A58_branch_6
	pop {r4, pc}
	nop
_ov77_021E6A58_pool_1:
	.word ov77_021EA118

ov77_021E6B3C:
	push {r3-r5, lr}
	mov r5, r0
	add r0, #0x38
	ldrb r1, [r0]
	mov r0, #0x2A
	ldr r2, _ov77_021E6B3C_pool_1
	mul r0, r1
	add r2, r2, r0
	mov r0, r5
	add r0, #0x39
	ldrb r1, [r0]
	mov r0, #0xE
	mul r0, r1
	add r4, r2, r0
	bl ov77_021E7114
	lsl r0, r0, #16
	asr r1, r0, #16
	ldr r0, [r5, #0x6C]
	mov r2, #0xFA
	lsl r0, r0, #24
	lsl r2, r2, #2
	lsr r0, r0, #31
	bne _ov77_021E6B3C_branch_3
	mov r3, r5
	mov r0, #0
	add r3, #0x3B
	strb r0, [r3]
_ov77_021E6B3C_branch_1:
	ldrh r3, [r4]
	sub r2, r2, r3
	lsl r2, r2, #16
	asr r2, r2, #16
	cmp r1, r2
	blt _ov77_021E6B3C_branch_2
	mov r1, r5
	add r1, #0x3B
	strb r0, [r1]
	b _ov77_021E6B3C_branch_3
_ov77_021E6B3C_branch_2:
	add r0, r0, #1
	add r4, r4, #2
	cmp r0, #7
	blt _ov77_021E6B3C_branch_1
_ov77_021E6B3C_branch_3:
	mov r0, r5
	add r0, #0x3B
	ldrb r0, [r0]
	bl ov77_021E7188
	cmp r0, #0
	beq _ov77_021E6B3C_branch_4
	ldr r1, [r5, #0x6C]
	mov r0, #0x80
	orr r0, r1
	str r0, [r5, #0x6C]
_ov77_021E6B3C_branch_4:
	bl ov77_021E7114
	lsl r0, r0, #16
	asr r1, r0, #16
	mov r0, r5
	add r0, #0x3B
	ldrb r0, [r0]
	mov r2, #0x12
	ldr r3, _ov77_021E6B3C_pool_2
	mul r2, r0
	add r4, r3, r2
	mov r2, r5
	add r2, #0x39
	ldrb r3, [r2]
	mov r2, #6
	mul r2, r3
	add r4, r4, r2
	cmp r0, #4
	bcc _ov77_021E6B3C_branch_6
	ldrh r2, [r4]
	mov r0, #0xFA
	lsl r0, r0, #2
	sub r0, r0, r2
	cmp r1, r0
	blt _ov77_021E6B3C_branch_5
	mov r0, #0
	add r5, #0x3C
	strb r0, [r5]
	pop {r3-r5, pc}
_ov77_021E6B3C_branch_5:
	mov r0, #1
	add r5, #0x3C
	strb r0, [r5]
	pop {r3-r5, pc}
_ov77_021E6B3C_branch_6:
	ldrh r3, [r4]
	mov r0, #0xFA
	lsl r0, r0, #2
	sub r2, r0, r3
	cmp r1, r2
	blt _ov77_021E6B3C_branch_7
	mov r0, #0
	add r5, #0x3C
	strb r0, [r5]
	pop {r3-r5, pc}
_ov77_021E6B3C_branch_7:
	ldrh r2, [r4, #2]
	add r2, r3, r2
	sub r0, r0, r2
	cmp r1, r0
	blt _ov77_021E6B3C_branch_8
	mov r0, #1
	add r5, #0x3C
	strb r0, [r5]
	pop {r3-r5, pc}
_ov77_021E6B3C_branch_8:
	mov r0, #2
	add r5, #0x3C
	strb r0, [r5]
	pop {r3-r5, pc}
	nop
_ov77_021E6B3C_pool_1:
	.word ov77_021EA284
_ov77_021E6B3C_pool_2:
	.word ov77_021EA204

ov77_021E6C20:
	push {r4-r6, lr}
	mov r5, r0
	mov r2, r5
	mov r3, r5
	mov r1, #0
	add r2, #0x8C
	add r3, #0x78
	bl ov77_021E8E48
	str r0, [r5, #0x74]
	cmp r0, #0
	bne _ov77_021E6C20_branch_1
	mov r0, #0
	pop {r4-r6, pc}
_ov77_021E6C20_branch_1:
	mov r0, r5
	mov r1, #2
	add r0, #0xA2
	strb r1, [r0]
	ldr r0, [r5, #0x74]
	mov r6, #0
	cmp r0, #0
	ble _ov77_021E6C20_branch_4
	mov r4, r5
_ov77_021E6C20_branch_2:
	mov r0, r4
	add r0, #0x8C
	ldr r0, [r0]
	bl ov77_021E7188
	cmp r0, #0
	beq _ov77_021E6C20_branch_3
	lsl r0, r6, #2
	add r0, r5, r0
	add r0, #0x8C
	ldr r0, [r0]
	sub r1, r0, #5
	mov r0, r5
	add r0, #0xA2
	strb r1, [r0]
	b _ov77_021E6C20_branch_4
_ov77_021E6C20_branch_3:
	ldr r0, [r5, #0x74]
	add r6, r6, #1
	add r4, r4, #4
	cmp r6, r0
	blt _ov77_021E6C20_branch_2
_ov77_021E6C20_branch_4:
	mov r0, r5
	add r0, #0xA2
	ldrb r0, [r0]
	cmp r0, #2
	bne _ov77_021E6C20_branch_5
	mov r0, #0
	pop {r4-r6, pc}
_ov77_021E6C20_branch_5:
	ldr r0, [r5, #0x74]
	cmp r0, #1
	bgt _ov77_021E6C20_branch_6
	mov r0, r5
	add r0, #0x3B
	ldrb r0, [r0]
	bl ov77_021E7188
	cmp r0, #0
	bne _ov77_021E6C20_branch_7
_ov77_021E6C20_branch_6:
	mov r0, #1
	pop {r4-r6, pc}
_ov77_021E6C20_branch_7:
	mov r0, #0x64
	bl ov77_021E7128
	mov r1, r5
	add r1, #0x39
	ldrb r2, [r1]
	mov r1, #7
	ldr r3, _ov77_021E6C20_pool_1
	mov r4, r2
	mul r4, r1
	mov r1, r5
	add r1, #0x3B
	ldrb r2, [r1]
	add r1, r3, r4
	ldrb r1, [r2, r1]
	cmp r0, r1
	bge _ov77_021E6C20_branch_8
	ldr r1, [r5, #0x6C]
	mov r0, #0x10
	orr r0, r1
	str r0, [r5, #0x6C]
_ov77_021E6C20_branch_8:
	ldr r0, [r5, #0x6C]
	lsl r0, r0, #27
	lsr r0, r0, #31
	add r0, r0, #1
	pop {r4-r6, pc}
	nop
_ov77_021E6C20_pool_1:
	.word ov77_021EA13C

ov77_021E6CD8:
	push {r3-r7, lr}
	mov r5, r0
	add r0, #0x4C
	ldrb r1, [r0]
	cmp r1, #5
	bls _ov77_021E6CD8_branch_1
	mov r1, #5
_ov77_021E6CD8_branch_1:
	mov r0, r5
	add r0, #0x3F
	ldrb r0, [r0]
	cmp r0, #0xF
	bne _ov77_021E6CD8_branch_4
	mov r0, r5
	add r0, #0x3E
	ldrb r0, [r0]
	cmp r0, #6
	bcs _ov77_021E6CD8_branch_2
	mov r0, #0
	b _ov77_021E6CD8_branch_7
_ov77_021E6CD8_branch_2:
	cmp r0, #0xB
	bcs _ov77_021E6CD8_branch_3
	mov r0, #1
	b _ov77_021E6CD8_branch_7
_ov77_021E6CD8_branch_3:
	mov r0, #2
	b _ov77_021E6CD8_branch_7
_ov77_021E6CD8_branch_4:
	mov r0, r5
	add r0, #0x3E
	ldrb r0, [r0]
	cmp r0, #4
	bcs _ov77_021E6CD8_branch_5
	mov r0, #0
	b _ov77_021E6CD8_branch_7
_ov77_021E6CD8_branch_5:
	cmp r0, #6
	bcs _ov77_021E6CD8_branch_6
	mov r0, #1
	b _ov77_021E6CD8_branch_7
_ov77_021E6CD8_branch_6:
	mov r0, #2
_ov77_021E6CD8_branch_7:
	mov r2, #0xF
	mul r2, r1
	ldr r3, _ov77_021E6CD8_pool_1
	lsl r1, r0, #2
	add r2, r3, r2
	add r0, r0, r1
	add r6, r2, r0
	mov r0, #3
	bl ov77_021E7128
	mov r1, r5
	add r1, #0x3B
	strb r0, [r1]
	mov r1, r5
	add r1, #0x3B
	ldrb r1, [r1]
	mov r0, r5
	bl ov77_021E7198
	mov r1, r5
	add r1, #0x42
	mov r4, #0
	strb r0, [r1]
	mov r7, r4
_ov77_021E6CD8_branch_8:
	mov r0, #0x64
	bl ov77_021E7128
	lsl r0, r0, #16
	asr r1, r0, #16
	ldrb r0, [r6, #4]
	cmp r1, r0
	bge _ov77_021E6CD8_branch_9
	add r0, r5, r4
	add r0, #0x53
	strb r7, [r0]
	b _ov77_021E6CD8_branch_10
_ov77_021E6CD8_branch_9:
	add r1, r5, r4
	add r1, #0x53
	mov r0, #1
	strb r0, [r1]
_ov77_021E6CD8_branch_10:
	add r4, r4, #1
	cmp r4, #3
	blt _ov77_021E6CD8_branch_8
	mov r0, #0x64
	bl ov77_021E7128
	lsl r0, r0, #16
	ldrb r1, [r6, #2]
	asr r2, r0, #16
	cmp r2, r1
	bge _ov77_021E6CD8_branch_11
	mov r0, r5
	mov r1, #8
	add r0, #0x4E
	strb r1, [r0]
	mov r0, r5
	mov r1, #0
	add r0, #0x4F
	strb r1, [r0]
	b _ov77_021E6CD8_branch_13
_ov77_021E6CD8_branch_11:
	ldrb r0, [r6, #3]
	add r0, r1, r0
	cmp r2, r0
	bge _ov77_021E6CD8_branch_12
	mov r0, r5
	mov r1, #0xC
	add r0, #0x4E
	strb r1, [r0]
	mov r0, r5
	mov r1, #1
	add r0, #0x4F
	strb r1, [r0]
	b _ov77_021E6CD8_branch_13
_ov77_021E6CD8_branch_12:
	mov r0, r5
	mov r1, #0x18
	add r0, #0x4E
	strb r1, [r0]
	mov r0, r5
	mov r1, #2
	add r0, #0x4F
	strb r1, [r0]
_ov77_021E6CD8_branch_13:
	mov r0, #0x64
	bl ov77_021E7128
	lsl r0, r0, #16
	ldrb r1, [r6]
	asr r2, r0, #16
	cmp r2, r1
	bge _ov77_021E6CD8_branch_17
	mov r0, #3
	bl ov77_021E7128
	lsl r0, r0, #16
	mov r4, #0
	asr r3, r0, #16
	mov r1, r4
	mov r2, #1
_ov77_021E6CD8_branch_14:
	cmp r3, r4
	beq _ov77_021E6CD8_branch_15
	add r0, r5, r4
	add r0, #0x50
	strb r2, [r0]
	b _ov77_021E6CD8_branch_16
_ov77_021E6CD8_branch_15:
	add r0, r5, r4
	add r0, #0x50
	strb r1, [r0]
_ov77_021E6CD8_branch_16:
	add r4, r4, #1
	cmp r4, #3
	blt _ov77_021E6CD8_branch_14
	pop {r3-r7, pc}
_ov77_021E6CD8_branch_17:
	ldrb r0, [r6, #1]
	add r0, r1, r0
	cmp r2, r0
	bge _ov77_021E6CD8_branch_21
	mov r0, #3
	bl ov77_021E7128
	lsl r0, r0, #16
	mov r4, #0
	asr r3, r0, #16
	mov r1, r4
	mov r2, #1
_ov77_021E6CD8_branch_18:
	cmp r3, r4
	bne _ov77_021E6CD8_branch_19
	add r0, r5, r4
	add r0, #0x50
	strb r2, [r0]
	b _ov77_021E6CD8_branch_20
_ov77_021E6CD8_branch_19:
	add r0, r5, r4
	add r0, #0x50
	strb r1, [r0]
_ov77_021E6CD8_branch_20:
	add r4, r4, #1
	cmp r4, #3
	blt _ov77_021E6CD8_branch_18
	pop {r3-r7, pc}
_ov77_021E6CD8_branch_21:
	mov r2, #0
	mov r1, r2
_ov77_021E6CD8_branch_22:
	add r0, r5, r2
	add r0, #0x50
	add r2, r2, #1
	strb r1, [r0]
	cmp r2, #3
	blt _ov77_021E6CD8_branch_22
	pop {r3-r7, pc}
	nop
_ov77_021E6CD8_pool_1:
	.word ov77_021EA1A8

ov77_021E6E48:
	push {r3-r7, lr}
	mov r5, #0x64
	mov r6, r0
	mov r0, r5
	mov r4, #3
	bl ov77_021E7128
	mov r2, r0
	mov r0, r6
	add r0, #0xA0
	ldrb r7, [r0]
	ldr r3, _ov77_021E6E48_pool_1
	mov r1, #0
	lsl r0, r7, #1
	add r0, r7, r0
	add r3, r3, r0
_ov77_021E6E48_branch_1:
	ldrb r0, [r3]
	sub r0, r5, r0
	lsl r0, r0, #16
	lsr r5, r0, #16
	cmp r2, r5
	bcc _ov77_021E6E48_branch_2
	mov r4, r1
	b _ov77_021E6E48_branch_3
_ov77_021E6E48_branch_2:
	add r1, r1, #1
	add r3, r3, #1
	cmp r1, #3
	blt _ov77_021E6E48_branch_1
_ov77_021E6E48_branch_3:
	mov r0, r7
	bl ov77_021E7188
	cmp r0, #0
	bne _ov77_021E6E48_branch_4
	cmp r4, #0
	bne _ov77_021E6E48_branch_5
_ov77_021E6E48_branch_4:
	mov r0, r4
	pop {r3-r7, pc}
_ov77_021E6E48_branch_5:
	ldr r0, _ov77_021E6E48_pool_2
	ldr r1, _ov77_021E6E48_pool_3
	mov r5, #0
	mov r3, r6
_ov77_021E6E48_branch_6:
	mov r7, r6
	add r7, #0x38
	ldrb r7, [r7]
	mov r2, r3
	add r2, #0x46
	lsl r7, r7, #1
	add r7, r1, r7
	ldrb r7, [r5, r7]
	ldrh r2, [r2]
	mul r7, r4
	add r7, r2, r7
	mov r2, r3
	add r2, #0x46
	strh r7, [r2]
	mov r2, r3
	add r2, #0x46
	ldrh r7, [r2]
	ldr r2, _ov77_021E6E48_pool_2
	cmp r7, r2
	bls _ov77_021E6E48_branch_7
	mov r2, r3
	add r2, #0x46
	strh r0, [r2]
_ov77_021E6E48_branch_7:
	add r5, r5, #1
	add r3, r3, #2
	cmp r5, #2
	blt _ov77_021E6E48_branch_6
	mov r0, r4
	pop {r3-r7, pc}
_ov77_021E6E48_pool_1:
	.word ov77_021EA154
_ov77_021E6E48_pool_2:
	.word 0x00000383
_ov77_021E6E48_pool_3:
	.word ov77_021EA11C

ov77_021E6EE0:
	push {r3-r7, lr}
	mov r5, r0
	mov r6, #3
	add r0, #0x3A
	strb r6, [r0]
	mov r0, r5
	add r0, #0xA2
	ldrb r0, [r0]
	cmp r0, #2
	beq _ov77_021E6EE0_branch_1
	mov r0, #0x4D
	ldrsb r0, [r5, r0]
	cmp r0, #0
	bgt _ov77_021E6EE0_branch_3
_ov77_021E6EE0_branch_1:
	ldr r0, [r5, #0x6C]
	lsl r0, r0, #31
	lsr r0, r0, #31
	bne _ov77_021E6EE0_branch_2
	mov r0, #0x4D
	ldrsb r2, [r5, r0]
	cmp r2, #0
	bgt _ov77_021E6EE0_branch_2
	mov r0, r5
	add r0, #0x39
	ldrb r1, [r0]
	ldr r0, _ov77_021E6EE0_pool_1
	add r5, #0x4D
	ldrb r0, [r0, r1]
	add r0, r2, r0
	strb r0, [r5]
_ov77_021E6EE0_branch_2:
	mov r0, #0
	pop {r3-r7, pc}
_ov77_021E6EE0_branch_3:
	mov r4, #0x64
	mov r0, r4
	bl ov77_021E7128
	mov r2, r0
	mov r0, r5
	ldr r3, [r5, #0x6C]
	add r0, #0xA2
	lsl r3, r3, #27
	lsr r3, r3, #31
	ldrb r0, [r0]
	lsl r3, r3, #1
	ldr r7, _ov77_021E6EE0_pool_2
	add r3, r0, r3
	lsl r0, r3, #1
	add r0, r3, r0
	mov r1, #0
	add r0, r7, r0
_ov77_021E6EE0_branch_4:
	ldrb r3, [r0]
	sub r3, r4, r3
	lsl r3, r3, #16
	lsr r4, r3, #16
	cmp r2, r4
	bcc _ov77_021E6EE0_branch_5
	mov r6, r1
	b _ov77_021E6EE0_branch_6
_ov77_021E6EE0_branch_5:
	add r1, r1, #1
	add r0, r0, #1
	cmp r1, #3
	blt _ov77_021E6EE0_branch_4
_ov77_021E6EE0_branch_6:
	mov r1, r5
	add r1, #0x39
	ldrb r3, [r1]
	ldr r1, _ov77_021E6EE0_pool_3
	mov r2, #0x4D
	ldrb r1, [r1, r3]
	ldrsb r0, [r5, r2]
	mov r3, r1
	mul r3, r6
	add r1, r0, r3
	mov r0, r5
	add r0, #0x4D
	strb r1, [r0]
	ldrsb r0, [r5, r2]
	cmp r0, #0x63
	ble _ov77_021E6EE0_branch_7
	mov r0, r5
	mov r1, #0x63
	add r0, #0x4D
	strb r1, [r0]
_ov77_021E6EE0_branch_7:
	mov r0, #0x4D
	ldrsb r0, [r5, r0]
	cmp r0, #0
	bgt _ov77_021E6EE0_branch_8
	mov r0, r6
	pop {r3-r7, pc}
_ov77_021E6EE0_branch_8:
	mov r0, #0x64
	bl ov77_021E7128
	mov r4, r0
	mov r0, #0x4D
	ldrsb r1, [r5, r0]
	ldr r0, [r5, #0x6C]
	ldr r7, _ov77_021E6EE0_pool_4
	lsl r0, r0, #27
	lsr r2, r0, #31
	mov r0, #0xC
	mov r3, r2
	mul r3, r0
	mov r0, r5
	add r0, #0x38
	ldrb r2, [r0]
	add r3, r7, r3
	lsl r0, r2, #1
	add r0, r2, r0
	mov r2, r5
	add r2, #0x39
	ldrb r2, [r2]
	add r0, r0, r3
	ldrb r0, [r2, r0]
	mul r0, r1
	mov r1, #0xF
	blx _s32_div_f
	lsl r0, r0, #16
	lsr r0, r0, #16
	cmp r4, r0
	bcc _ov77_021E6EE0_branch_9
	mov r0, r6
	pop {r3-r7, pc}
_ov77_021E6EE0_branch_9:
	mov r0, #0x64
	bl ov77_021E7128
	mov r3, r0
	mov r0, r5
	mov r1, #2
	add r0, #0x3A
	strb r1, [r0]
	mov r0, r5
	add r0, #0x39
	ldrb r1, [r0]
	mov r0, #0xC
	ldr r7, _ov77_021E6EE0_pool_5
	mul r0, r1
	add r7, r7, r0
	mov r0, r5
	add r0, #0x38
	ldrb r1, [r0]
	mov r2, #0x64
	mov r4, #0
	lsl r0, r1, #1
	add r0, r1, r0
	add r0, r7, r0
_ov77_021E6EE0_branch_10:
	ldrb r1, [r0]
	sub r1, r2, r1
	lsl r1, r1, #16
	lsr r2, r1, #16
	cmp r3, r2
	bcc _ov77_021E6EE0_branch_11
	mov r0, r5
	add r0, #0x3A
	strb r4, [r0]
	b _ov77_021E6EE0_branch_12
_ov77_021E6EE0_branch_11:
	add r4, r4, #1
	add r0, r0, #1
	cmp r4, #3
	blt _ov77_021E6EE0_branch_10
_ov77_021E6EE0_branch_12:
	mov r0, #0x4D
	ldrsb r0, [r5, r0]
	ldr r3, _ov77_021E6EE0_pool_6
	neg r1, r0
	mov r0, r5
	add r0, #0x39
	ldrb r2, [r0]
	lsl r0, r2, #1
	add r4, r2, r0
	mov r0, r5
	add r0, #0x3A
	ldrb r2, [r0]
	add r0, r3, r4
	ldrb r0, [r2, r0]
	mul r0, r1
	mov r1, #0xA
	blx _s32_div_f
	mov r1, r5
	add r1, #0x4D
	strb r0, [r1]
	mov r0, r5
	mov r1, #0
	add r0, #0x4C
	strb r1, [r0]
	ldr r1, [r5, #0x6C]
	mov r0, #0x40
	bic r1, r0
	str r1, [r5, #0x6C]
	mov r0, r6
	pop {r3-r7, pc}
_ov77_021E6EE0_pool_1:
	.word ov77_021EA114
_ov77_021E6EE0_pool_2:
	.word ov77_021EA130
_ov77_021E6EE0_pool_3:
	.word ov77_021EA108
_ov77_021E6EE0_pool_4:
	.word ov77_021EA16C
_ov77_021E6EE0_pool_5:
	.word ov77_021EA184
_ov77_021E6EE0_pool_6:
	.word ov77_021EA124

ov77_021E7074:
	push {r4-r5, lr}
	sub sp, #0x14
	mov r4, r0
	add r0, sp, #0
	mov r1, #0
	mov r2, #0x14
	blx MI_CpuFill8
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r1, [r4, r0]
	mov r2, #0x19
	str r1, [sp]
	mov r1, #4
	str r1, [sp, #4]
	mov r1, #0x1F
	str r1, [sp, #8]
	mov r1, #0xE
	str r1, [sp, #0xC]
	add r1, sp, #0
	strb r2, [r1, #0x10]
	mov r2, #6
	strb r2, [r1, #0x11]
	ldrb r2, [r1, #0x12]
	mov r3, #0xF
	add r0, #8
	bic r2, r3
	ldr r3, [r4, #0x20]
	lsl r3, r3, #24
	lsr r5, r3, #24
	mov r3, #0xF
	and r3, r5
	orr r2, r3
	strb r2, [r1, #0x12]
	ldrb r3, [r1, #0x12]
	mov r2, #0xF0
	bic r3, r2
	mov r2, #0x10
	orr r2, r3
	strb r2, [r1, #0x12]
	mov r2, #0
	strb r2, [r1, #0x13]
	ldr r0, [r4, r0]
	add r1, sp, #0
	bl YesNoPrompt_InitFromTemplate
	add sp, #0x14
	pop {r4-r5, pc}

ov77_021E70D4:
	push {r3-r5, lr}
	mov r5, r0
	mov r0, #0x63
	lsl r0, r0, #2
	ldr r0, [r5, r0]
	bl YesNoPrompt_HandleInput
	cmp r0, #1
	beq _ov77_021E70D4_branch_1
	cmp r0, #2
	beq _ov77_021E70D4_branch_2
	b _ov77_021E70D4_branch_3
_ov77_021E70D4_branch_1:
	mov r4, #2
	b _ov77_021E70D4_branch_4
_ov77_021E70D4_branch_2:
	mov r4, #1
	b _ov77_021E70D4_branch_4
_ov77_021E70D4_branch_3:
	mov r0, #0
	pop {r3-r5, pc}
_ov77_021E70D4_branch_4:
	mov r0, #0x63
	lsl r0, r0, #2
	ldr r0, [r5, r0]
	bl YesNoPrompt_IsInTouchMode
	str r0, [r5, #0x20]
	mov r0, #0x63
	lsl r0, r0, #2
	ldr r0, [r5, r0]
	bl YesNoPrompt_Reset
	mov r0, r4
	pop {r3-r5, pc}
	.balign 4

ov77_021E7114:
	push {r3, lr}
	bl LCRandom
	mov r1, #0xFA
	lsl r1, r1, #2
	blx _s32_div_f
	lsl r0, r1, #16
	lsr r0, r0, #16
	pop {r3, pc}

ov77_021E7128:
	push {r4, lr}
	mov r4, r0
	cmp r4, #2
	bne _ov77_021E7128_branch_1
	bl LCRandom
	mov r1, #0xFA
	lsl r1, r1, #2
	blx _s32_div_f
	mov r0, r1
	mov r1, #0x7D
	lsl r1, r1, #2
	blx _s32_div_f
	lsl r0, r0, #16
	lsr r0, r0, #16
	pop {r4, pc}
_ov77_021E7128_branch_1:
	bl LCRandom
	mov r1, r4
	blx _s32_div_f
	lsl r0, r1, #16
	lsr r0, r0, #16
	pop {r4, pc}

ov77_021E715C:
	push {r4, lr}
	mov r4, r0
	ldr r0, _ov77_021E715C_pool_1
	ldr r1, [r0, #0x48]
	mov r0, #1
	tst r1, r0
	beq _ov77_021E715C_branch_1
	mov r1, #0
	str r1, [r4, #0x20]
	pop {r4, pc}
_ov77_021E715C_branch_1:
	bl System_GetTouchNew
	cmp r0, #0
	beq _ov77_021E715C_branch_2
	mov r0, #1
	str r0, [r4, #0x20]
	pop {r4, pc}
_ov77_021E715C_branch_2:
	mov r0, #0
	pop {r4, pc}
	nop
_ov77_021E715C_pool_1:
	.word gSystem

ov77_021E7188:
	sub r0, r0, #5
	cmp r0, #1
	bhi _ov77_021E7188_branch_1
	mov r0, #1
	bx lr
_ov77_021E7188_branch_1:
	mov r0, #0
	bx lr
	.balign 4

ov77_021E7198:
	push {r3-r5, lr}
	mov r4, r0
	ldr r0, [r4, #0x6C]
	mov r5, r1
	lsl r0, r0, #31
	lsr r0, r0, #31
	beq _ov77_021E7198_branch_1
	mov r1, r4
	add r1, #0x40
	ldrb r1, [r1]
	ldr r0, _ov77_021E7198_pool_1
	add r4, #0x4C
	lsr r2, r1, #1
	ldrb r1, [r4]
	ldrb r0, [r0, r5]
	lsr r1, r1, #2
	add r1, r1, #1
	mul r1, r2
	add r0, r0, r1
	pop {r3-r5, pc}
_ov77_021E7198_branch_1:
	mov r0, r5
	bl ov77_021E7188
	cmp r0, #0
	beq _ov77_021E7198_branch_2
	ldr r0, _ov77_021E7198_pool_2
	ldrb r1, [r0, r5]
	sub r0, r5, #5
	lsl r0, r0, #1
	add r0, r4, r0
	add r0, #0x46
	ldrh r0, [r0]
	add r0, r1, r0
	pop {r3-r5, pc}
_ov77_021E7198_branch_2:
	ldr r0, _ov77_021E7198_pool_2
	ldrb r0, [r0, r5]
	pop {r3-r5, pc}
	nop
_ov77_021E7198_pool_1:
	.word ov77_021EA084
_ov77_021E7198_pool_2:
	.word ov77_021EA098

ov77_021E71EC:
	push {r4, lr}
	mov r4, r0
	cmp r1, #0
	ldr r2, [r4, #0x6C]
	bne _ov77_021E71EC_branch_1
	mov r0, #0x20
	bic r2, r0
	str r2, [r4, #0x6C]
	b _ov77_021E71EC_branch_2
_ov77_021E71EC_branch_1:
	mov r0, #0x20
	orr r0, r2
	str r0, [r4, #0x6C]
_ov77_021E71EC_branch_2:
	mov r0, #0x7B
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	bl Sprite_SetAnimCtrlSeq
	mov r0, #0x7B
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	bl Sprite_ResetAnimCtrlState
	pop {r4, pc}
	.balign 4

ov77_021E721C:
	push {r3-r5, lr}
	sub sp, #0x10
	mov r5, r0
	mov r0, #0x19
	mov r4, r1
	lsl r0, r0, #4
	mov r1, #1
	add r0, r5, r0
	mov r2, r1
	mov r3, #0xC
	bl DrawFrameAndWindow2
	mov r0, #0x19
	lsl r0, r0, #4
	add r0, r5, r0
	mov r1, #0xF
	bl FillWindowPixelBuffer
	mov r2, #0x5D
	lsl r2, r2, #2
	ldr r0, [r5, r2]
	add r2, #0xC
	ldr r2, [r5, r2]
	mov r1, r4
	bl ReadMsgDataIntoString
	mov r3, #0
	str r3, [sp]
	mov r2, #0xFF
	ldr r0, _ov77_021E721C_pool_1
	str r2, [sp, #4]
	str r0, [sp, #8]
	mov r0, r2
	add r0, #0x91
	str r3, [sp, #0xC]
	add r2, #0x81
	ldr r2, [r5, r2]
	add r0, r5, r0
	mov r1, #1
	bl AddTextPrinterParameterizedWithColor
	mov r0, #0x19
	lsl r0, r0, #4
	add r0, r5, r0
	bl ScheduleWindowCopyToVram
	add sp, #0x10
	pop {r3-r5, pc}
_ov77_021E721C_pool_1:
	.word 0x0001020F

ov77_021E7280:
	push {r4, lr}
	mov r4, r0
	mov r0, #0x19
	lsl r0, r0, #4
	add r0, r4, r0
	mov r1, #1
	bl ClearFrameAndWindow2
	mov r0, #0x19
	lsl r0, r0, #4
	add r0, r4, r0
	mov r1, #0
	bl FillWindowPixelBuffer
	mov r0, #0x19
	lsl r0, r0, #4
	add r0, r4, r0
	bl ClearWindowTilemapAndScheduleTransfer
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #4
	bl ScheduleBgTilemapBufferTransfer
	pop {r4, pc}

ov77_021E72B4:
	push {r3-r5, lr}
	sub sp, #0x10
	mov r5, r0
	mov r0, #0x1A
	lsl r0, r0, #4
	mov r4, r1
	add r0, r5, r0
	mov r1, #5
	bl FillWindowPixelBuffer
	mov r2, #0x5D
	lsl r2, r2, #2
	ldr r0, [r5, r2]
	add r2, #0xC
	ldr r2, [r5, r2]
	add r1, r4, #7
	bl ReadMsgDataIntoString
	mov r1, #0
	str r1, [sp]
	mov r2, #0xFF
	ldr r0, _ov77_021E72B4_pool_1
	str r2, [sp, #4]
	str r0, [sp, #8]
	mov r0, r2
	add r0, #0xA1
	str r1, [sp, #0xC]
	add r2, #0x81
	ldr r2, [r5, r2]
	add r0, r5, r0
	mov r3, r1
	bl AddTextPrinterParameterizedWithColor
	mov r0, #0x1A
	lsl r0, r0, #4
	add r0, r5, r0
	bl ScheduleWindowCopyToVram
	add sp, #0x10
	pop {r3-r5, pc}
_ov77_021E72B4_pool_1:
	.word 0x00030405

ov77_021E7308:
	push {r4, lr}
	mov r4, r0
	mov r0, #0x1F
	lsl r0, r0, #4
	ldr r0, [r4, r0]
	add r1, r1, #1
	bl Sprite_SetAnimCtrlSeq
	mov r0, #0x1F
	lsl r0, r0, #4
	ldr r0, [r4, r0]
	bl Sprite_ResetAnimCtrlState
	pop {r4, pc}

ov77_021E7324:
	push {r4-r7, lr}
	sub sp, #0x24
	ldr r3, _ov77_021E7324_pool_1
	str r1, [sp, #0x1C]
	ldrb r4, [r3]
	ldrb r3, [r3, #1]
	add r1, sp, #0x20
	strb r4, [r1]
	mov r5, r0
	add r0, sp, #0x20
	strb r3, [r1, #1]
	ldrb r7, [r0, r2]
	mov r6, #0
	mov r4, #4
_ov77_021E7324_branch_1:
	lsl r1, r4, #24
	ldr r0, [sp, #0x1C]
	lsr r1, r1, #24
	bl ov77_021E8C24
	cmp r0, #0
	beq _ov77_021E7324_branch_2
	mov r6, #1
_ov77_021E7324_branch_2:
	cmp r6, #0
	beq _ov77_021E7324_branch_3
	add r0, r0, #2
	b _ov77_021E7324_branch_5
_ov77_021E7324_branch_3:
	cmp r0, #0
	bne _ov77_021E7324_branch_4
	cmp r4, #0
	bne _ov77_021E7324_branch_4
	mov r0, #2
	b _ov77_021E7324_branch_5
_ov77_021E7324_branch_4:
	mov r0, #0
_ov77_021E7324_branch_5:
	mov r1, #1
	str r1, [sp]
	mov r1, #2
	str r1, [sp, #4]
	mov r1, #0xA3
	lsl r1, r1, #2
	ldr r1, [r5, r1]
	lsl r0, r0, #24
	str r1, [sp, #8]
	lsr r0, r0, #24
	str r0, [sp, #0xC]
	mov r0, #0
	str r0, [sp, #0x10]
	mov r0, #0x29
	lsl r0, r0, #4
	ldrb r0, [r5, r0]
	sub r2, r7, r4
	lsl r2, r2, #24
	str r0, [sp, #0x14]
	ldr r0, _ov77_021E7324_pool_2
	mov r1, #5
	ldrb r0, [r5, r0]
	lsr r2, r2, #24
	mov r3, #0x12
	str r0, [sp, #0x18]
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r5, r0]
	bl CopyToBgTilemapRect
	sub r4, r4, #1
	bpl _ov77_021E7324_branch_1
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r5, r0]
	mov r1, #5
	bl ScheduleBgTilemapBufferTransfer
	add sp, #0x24
	pop {r4-r7, pc}
	nop
_ov77_021E7324_pool_1:
	.word ov77_021EA01C
_ov77_021E7324_pool_2:
	.word 0x00000291

ov77_021E73C0:
	push {r4-r5, lr}
	sub sp, #0x1C
	mov r5, r0
	mov r4, r1
	bne _ov77_021E73C0_branch_1
	mov r0, #6
	b _ov77_021E73C0_branch_2
_ov77_021E73C0_branch_1:
	mov r0, #0xA
_ov77_021E73C0_branch_2:
	mov r1, #0x1D
	mov r2, #0xA7
	str r1, [sp]
	mov r1, #4
	lsl r2, r2, #2
	str r1, [sp, #4]
	ldr r1, [r5, r2]
	mov r3, #0x13
	str r1, [sp, #8]
	mov r1, #0
	str r1, [sp, #0xC]
	str r0, [sp, #0x10]
	add r0, r2, #4
	ldrb r0, [r5, r0]
	str r0, [sp, #0x14]
	add r0, r2, #5
	ldrb r0, [r5, r0]
	mov r2, #1
	str r0, [sp, #0x18]
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r5, r0]
	bl CopyToBgTilemapRect
	mov r0, r5
	mov r1, r4
	mov r2, #3
	bl ov77_021E741C
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r5, r0]
	mov r1, #0
	bl ScheduleBgTilemapBufferTransfer
	add sp, #0x1C
	pop {r4-r5, pc}
	.balign 4

ov77_021E741C:
	push {r3-r4, lr}
	sub sp, #4
	mov r4, r0
	cmp r1, #0
	bne _ov77_021E741C_branch_1
	mov r1, #0x13
	str r1, [sp]
	mov r1, r4
	add r1, #0x48
	ldrh r1, [r1]
	mov r2, #3
	mov r3, #7
	add r1, #0x64
	bl ov77_021E7604
	mov r0, #0x15
	mov r1, r4
	str r0, [sp]
	add r1, #0x46
	ldrh r1, [r1]
	mov r0, r4
	mov r2, #3
	add r1, #0x64
	mov r3, #7
	bl ov77_021E7604
	b _ov77_021E741C_branch_2
_ov77_021E741C_branch_1:
	mov r1, r2
	bl ov77_021E751C
	mov r0, #0x13
	mov r1, r4
	str r0, [sp]
	add r1, #0x3E
	ldrb r1, [r1]
	mov r0, r4
	mov r2, #2
	add r1, r1, #1
	mov r3, #9
	bl ov77_021E7604
	mov r0, #0x13
	mov r1, r4
	str r0, [sp]
	add r1, #0x3F
	ldrb r1, [r1]
	mov r0, r4
	mov r2, #2
	mov r3, #0xC
	bl ov77_021E7604
	mov r0, #0x15
	mov r1, r4
	str r0, [sp]
	add r1, #0x4A
	ldrh r1, [r1]
	mov r0, r4
	mov r2, #3
	mov r3, #7
	bl ov77_021E7604
_ov77_021E741C_branch_2:
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #0
	bl ScheduleBgTilemapBufferTransfer
	add sp, #4
	pop {r3-r4, pc}
	.balign 4

ov77_021E74A8:
	push {r3-r6, lr}
	sub sp, #0x1C
	mov r5, r0
	ldr r0, _ov77_021E74A8_pool_1
	sub r1, r1, #1
	ldrb r6, [r0, r1]
	mov r1, #3
	mov r0, r6
	blx _s32_div_f
	mov r4, r1
	mov r0, r6
	mov r1, #3
	blx _s32_div_f
	mov r3, r0
	mov r0, #9
	str r0, [sp]
	mov r0, #2
	str r0, [sp, #4]
	mov r0, #0xA7
	lsl r0, r0, #2
	ldr r1, [r5, r0]
	lsl r3, r3, #1
	str r1, [sp, #8]
	mov r2, #0x15
	add r3, #0x13
	lsl r3, r3, #16
	asr r3, r3, #16
	lsl r3, r3, #24
	str r2, [sp, #0xC]
	mov r1, #0xE
	str r1, [sp, #0x10]
	lsl r1, r2, #5
	ldrb r1, [r5, r1]
	mov r2, #0xA
	mul r2, r4
	str r1, [sp, #0x14]
	add r0, r0, #5
	ldrb r0, [r5, r0]
	add r2, r2, #1
	lsl r2, r2, #16
	str r0, [sp, #0x18]
	mov r0, #0x61
	lsl r0, r0, #2
	asr r2, r2, #16
	lsl r2, r2, #24
	ldr r0, [r5, r0]
	mov r1, #0
	lsr r2, r2, #24
	lsr r3, r3, #24
	bl CopyToBgTilemapRect
	add sp, #0x1C
	pop {r3-r6, pc}
	nop
_ov77_021E74A8_pool_1:
	.word ov77_021EA090

ov77_021E751C:
	push {r4-r5, lr}
	sub sp, #0x1C
	mov r5, r0
	mov r0, #4
	str r0, [sp]
	str r0, [sp, #4]
	mov r0, #0xA7
	lsl r0, r0, #2
	mov r4, r1
	ldr r1, [r5, r0]
	mov r2, #0x12
	str r1, [sp, #8]
	lsl r1, r4, #26
	lsr r1, r1, #24
	str r1, [sp, #0xC]
	mov r1, #0xE
	str r1, [sp, #0x10]
	add r1, r0, #4
	ldrb r1, [r5, r1]
	add r0, r0, #5
	mov r3, #0x13
	str r1, [sp, #0x14]
	ldrb r0, [r5, r0]
	mov r1, #0
	str r0, [sp, #0x18]
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r5, r0]
	bl CopyToBgTilemapRect
	cmp r4, #3
	bne _ov77_021E751C_branch_1
	mov r0, r5
	mov r1, #0
	bl ov77_021E7578
	add sp, #0x1C
	pop {r4-r5, pc}
_ov77_021E751C_branch_1:
	mov r0, r5
	add r5, #0x42
	ldrb r1, [r5]
	bl ov77_021E7578
	add sp, #0x1C
	pop {r4-r5, pc}
	.balign 4

ov77_021E7578:
	push {r3-r7, lr}
	sub sp, #0x20
	mov r4, #0
	mov r5, r0
	mov r7, r1
	str r4, [sp, #0x1C]
	mov r6, #0x17
_ov77_021E7578_branch_1:
	mov r1, #1
	sub r1, r1, r4
	lsl r1, r1, #24
	mov r0, r7
	lsr r1, r1, #24
	bl ov77_021E8C24
	cmp r0, #0
	beq _ov77_021E7578_branch_2
	mov r1, #1
	str r1, [sp, #0x1C]
_ov77_021E7578_branch_2:
	ldr r1, [sp, #0x1C]
	cmp r1, #0
	beq _ov77_021E7578_branch_3
	add r0, r0, #1
	b _ov77_021E7578_branch_5
_ov77_021E7578_branch_3:
	cmp r0, #0
	bne _ov77_021E7578_branch_4
	cmp r4, #1
	bne _ov77_021E7578_branch_4
	cmp r7, #0
	beq _ov77_021E7578_branch_4
	mov r0, #1
	b _ov77_021E7578_branch_5
_ov77_021E7578_branch_4:
	mov r0, #0
_ov77_021E7578_branch_5:
	mov r1, #2
	str r1, [sp]
	mov r1, #4
	str r1, [sp, #4]
	mov r1, #0xA7
	lsl r1, r1, #2
	ldr r1, [r5, r1]
	lsl r0, r0, #25
	str r1, [sp, #8]
	lsr r0, r0, #24
	str r0, [sp, #0xC]
	mov r0, #2
	str r0, [sp, #0x10]
	mov r0, #0x2A
	lsl r0, r0, #4
	ldrb r0, [r5, r0]
	lsl r2, r6, #24
	mov r1, #0
	str r0, [sp, #0x14]
	ldr r0, _ov77_021E7578_pool_1
	lsr r2, r2, #24
	ldrb r0, [r5, r0]
	mov r3, #0x13
	str r0, [sp, #0x18]
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r5, r0]
	bl CopyToBgTilemapRect
	add r4, r4, #1
	add r6, r6, #2
	cmp r4, #2
	blt _ov77_021E7578_branch_1
	add sp, #0x20
	pop {r3-r7, pc}
	nop
_ov77_021E7578_pool_1:
	.word 0x000002A1

ov77_021E7604:
	push {r4-r7, lr}
	sub sp, #0x24
	mov r5, r0
	ldr r0, [sp, #0x38]
	mov r7, r2
	str r1, [sp, #0x1C]
	mov r6, r3
	mov r4, #0
	str r0, [sp, #0x38]
	cmp r7, #0
	ble _ov77_021E7604_branch_2
	sub r0, r7, #1
	str r0, [sp, #0x20]
_ov77_021E7604_branch_1:
	ldr r1, [sp, #0x20]
	ldr r0, [sp, #0x1C]
	sub r1, r1, r4
	lsl r1, r1, #24
	lsr r1, r1, #24
	bl ov77_021E8C24
	mov r1, #1
	str r1, [sp]
	mov r1, #2
	str r1, [sp, #4]
	mov r1, #0xA7
	lsl r1, r1, #2
	ldr r1, [r5, r1]
	add r0, r0, #1
	lsl r0, r0, #24
	str r1, [sp, #8]
	lsr r0, r0, #24
	str r0, [sp, #0xC]
	mov r0, #0
	str r0, [sp, #0x10]
	mov r0, #0x2A
	lsl r0, r0, #4
	ldrb r0, [r5, r0]
	lsl r2, r6, #24
	mov r1, #0
	str r0, [sp, #0x14]
	ldr r0, _ov77_021E7604_pool_1
	lsr r2, r2, #24
	ldrb r0, [r5, r0]
	str r0, [sp, #0x18]
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r5, r0]
	ldr r3, [sp, #0x38]
	bl CopyToBgTilemapRect
	add r4, r4, #1
	add r6, r6, #1
	cmp r4, r7
	blt _ov77_021E7604_branch_1
_ov77_021E7604_branch_2:
	add sp, #0x24
	pop {r4-r7, pc}
_ov77_021E7604_pool_1:
	.word 0x000002A1

ov77_021E7678:
	push {r3-r7, lr}
	mov r6, r0
	str r3, [sp]
	mov r7, r1
	ldr r0, [r6]
	mov r1, #0x14
	mov r5, r2
	bl Heap_Alloc
	mov r4, r0
	mov r1, #0
	mov r2, #0x14
	blx MI_CpuFill8
	str r7, [r4, #8]
	str r6, [r4, #0x10]
	str r5, [r4]
	cmp r5, #0
	beq _ov77_021E7678_branch_1
	ldr r0, [r5]
	add r0, r0, #1
	str r0, [r5]
_ov77_021E7678_branch_1:
	ldr r0, _ov77_021E7678_pool_1
	ldr r2, [sp]
	mov r1, r4
	bl SysTask_CreateOnMainQueue
	pop {r3-r7, pc}
_ov77_021E7678_pool_1:
	.word ov77_021E76B4

ov77_021E76B4:
	push {r4-r6, lr}
	sub sp, #8
	mov r5, r1
	mov r6, r0
	ldr r0, [r5, #4]
	ldr r4, [r5, #0x10]
	cmp r0, #0
	beq _ov77_021E76B4_branch_1
	cmp r0, #1
	beq _ov77_021E76B4_branch_2
	b _ov77_021E76B4_branch_3
_ov77_021E76B4_branch_1:
	ldr r0, [r5, #0xC]
	mov r1, #0
	lsl r0, r0, #24
	lsr r0, r0, #24
	str r0, [sp]
	ldr r0, _ov77_021E76B4_pool_1
	mov r2, #0x62
	str r0, [sp, #4]
	mov r0, #0x1E
	lsl r0, r0, #4
	ldr r0, [r4, r0]
	mov r3, #0xE
	bl PaletteData_BlendPalette
	ldr r1, [r5, #0xC]
	add r0, r1, #1
	str r0, [r5, #0xC]
	cmp r1, #0x10
	blt _ov77_021E76B4_branch_5
	ldr r1, [r5, #8]
	mov r0, r4
	bl ov77_021E73C0
	ldr r0, [r5, #4]
	add sp, #8
	add r0, r0, #1
	str r0, [r5, #4]
	pop {r4-r6, pc}
_ov77_021E76B4_branch_2:
	ldr r0, [r5, #0xC]
	mov r1, #0
	lsl r0, r0, #24
	lsr r0, r0, #24
	str r0, [sp]
	ldr r0, _ov77_021E76B4_pool_1
	mov r2, #0x62
	str r0, [sp, #4]
	mov r0, #0x1E
	lsl r0, r0, #4
	ldr r0, [r4, r0]
	mov r3, #0xE
	bl PaletteData_BlendPalette
	ldr r1, [r5, #0xC]
	sub r0, r1, #1
	str r0, [r5, #0xC]
	cmp r1, #0
	bgt _ov77_021E76B4_branch_5
_ov77_021E76B4_branch_3:
	ldr r1, [r5]
	cmp r1, #0
	beq _ov77_021E76B4_branch_4
	ldr r0, [r1]
	sub r0, r0, #1
	str r0, [r1]
_ov77_021E76B4_branch_4:
	mov r0, r5
	bl Heap_Free
	mov r0, r6
	bl SysTask_Destroy
_ov77_021E76B4_branch_5:
	add sp, #8
	pop {r4-r6, pc}
_ov77_021E76B4_pool_1:
	.word 0x000014A5

ov77_021E7748:
	push {r3-r7, lr}
	mov r6, r0
	ldr r0, [r6]
	mov r5, r1
	mov r1, #0x14
	mov r7, r2
	bl Heap_Alloc
	mov r4, r0
	mov r1, #0
	mov r2, #0x14
	blx MI_CpuFill8
	str r6, [r4, #0x10]
	str r5, [r4]
	cmp r5, #0
	beq _ov77_021E7748_branch_1
	ldr r0, [r5]
	add r0, r0, #1
	str r0, [r5]
_ov77_021E7748_branch_1:
	ldr r0, _ov77_021E7748_pool_1
	mov r1, r4
	mov r2, r7
	bl SysTask_CreateOnMainQueue
	pop {r3-r7, pc}
_ov77_021E7748_pool_1:
	.word ov77_021E7780

ov77_021E7780:
	push {r4-r6, lr}
	sub sp, #8
	mov r5, r1
	mov r6, r0
	ldr r0, [r5, #4]
	ldr r4, [r5, #0x10]
	cmp r0, #0
	beq _ov77_021E7780_branch_1
	cmp r0, #1
	beq _ov77_021E7780_branch_2
	b _ov77_021E7780_branch_3
_ov77_021E7780_branch_1:
	ldr r0, [r5, #0xC]
	mov r1, #3
	lsl r0, r0, #24
	lsr r0, r0, #24
	str r0, [sp]
	ldr r0, _ov77_021E7780_pool_1
	mov r2, #0x10
	str r0, [sp, #4]
	mov r0, #0x1E
	lsl r0, r0, #4
	ldr r0, [r4, r0]
	mov r3, #0x60
	bl PaletteData_BlendPalette
	ldr r0, [r5, #0xC]
	add r0, r0, #1
	str r0, [r5, #0xC]
	cmp r0, #0x10
	blt _ov77_021E7780_branch_5
	mov r0, r4
	bl ov77_021E8C64
	mov r0, r4
	bl ov77_021E8CB8
	ldr r0, [r5, #4]
	add sp, #8
	add r0, r0, #1
	str r0, [r5, #4]
	pop {r4-r6, pc}
_ov77_021E7780_branch_2:
	ldr r0, [r5, #0xC]
	mov r1, #3
	lsl r0, r0, #24
	lsr r0, r0, #24
	str r0, [sp]
	ldr r0, _ov77_021E7780_pool_1
	mov r2, #0x10
	str r0, [sp, #4]
	mov r0, #0x1E
	lsl r0, r0, #4
	ldr r0, [r4, r0]
	mov r3, #0x60
	bl PaletteData_BlendPalette
	ldr r0, [r5, #0xC]
	sub r0, r0, #1
	str r0, [r5, #0xC]
	cmp r0, #0
	bgt _ov77_021E7780_branch_5
_ov77_021E7780_branch_3:
	ldr r1, [r5]
	cmp r1, #0
	beq _ov77_021E7780_branch_4
	ldr r0, [r1]
	sub r0, r0, #1
	str r0, [r1]
_ov77_021E7780_branch_4:
	mov r0, r5
	bl Heap_Free
	mov r0, r6
	bl SysTask_Destroy
_ov77_021E7780_branch_5:
	add sp, #8
	pop {r4-r6, pc}
_ov77_021E7780_pool_1:
	.word 0x00007FFF

ov77_021E7818:
	push {r3-r4, lr}
	sub sp, #4
	mov r4, r0
	mov r0, #4
	mov r3, r1
	str r0, [sp]
	mov r0, #0x1E
	mov r1, #0xBB
	lsl r0, r0, #4
	lsl r1, r1, #2
	add r2, #0xA
	ldr r0, [r4, r0]
	ldr r1, [r4, r1]
	ldr r4, _ov77_021E7818_pool_1
	lsl r2, r2, #4
	ldrb r4, [r4, r3]
	add r3, r3, #1
	lsl r3, r3, #4
	lsl r4, r4, #1
	add r2, r4, r2
	add r2, r2, #1
	lsl r2, r2, #16
	add r3, #0xB
	lsr r2, r2, #15
	lsl r3, r3, #16
	add r1, r1, r2
	mov r2, #1
	lsr r3, r3, #16
	bl PaletteData_LoadPalette
	add sp, #4
	pop {r3-r4, pc}
_ov77_021E7818_pool_1:
	.word ov77_021EA088

ov77_021E785C:
	ldr r3, _ov77_021E785C_pool_1
	lsl r2, r2, #16
	lsr r2, r2, #16
	bx r3
_ov77_021E785C_pool_1:
	.word ov77_021E7818

ov77_021E7868:
	push {r4-r6, lr}
	mov r5, r0
	mov r6, r1
	mov r4, #0
_ov77_021E7868_branch_1:
	mov r0, r5
	mov r1, r4
	mov r2, r6
	bl ov77_021E785C
	add r4, r4, #1
	cmp r4, #5
	blt _ov77_021E7868_branch_1
	pop {r4-r6, pc}
	.balign 4

ov77_021E7884:
	push {r3-r4, lr}
	sub sp, #4
	mov r4, r0
	mov r0, #4
	mov r3, r1
	str r0, [sp]
	mov r0, #0x1E
	mov r1, #0xBB
	lsl r0, r0, #4
	lsl r1, r1, #2
	add r2, #0xA
	ldr r0, [r4, r0]
	ldr r1, [r4, r1]
	mov r4, #2
	sub r4, r4, r3
	add r3, r3, #6
	lsl r3, r3, #4
	add r3, #0xB
	lsl r3, r3, #16
	lsl r4, r4, #1
	lsl r2, r2, #4
	add r2, r4, r2
	add r2, r2, #1
	lsl r2, r2, #16
	lsr r2, r2, #15
	add r1, r1, r2
	mov r2, #1
	lsr r3, r3, #16
	bl PaletteData_LoadPalette
	add sp, #4
	pop {r3-r4, pc}

ov77_021E78C4:
	push {r4-r6, lr}
	mov r6, r0
	cmp r1, #1
	bne _ov77_021E78C4_branch_1
	mov r0, #1
	b _ov77_021E78C4_branch_2
_ov77_021E78C4_branch_1:
	mov r0, #0
_ov77_021E78C4_branch_2:
	lsl r0, r0, #16
	lsr r5, r0, #16
	mov r4, #0
_ov77_021E78C4_branch_3:
	mov r0, r6
	mov r1, r4
	mov r2, r5
	bl ov77_021E7884
	add r4, r4, #1
	cmp r4, #3
	blt _ov77_021E78C4_branch_3
	pop {r4-r6, pc}
	.balign 4

ov77_021E78EC:
	ldr r3, _ov77_021E78EC_pool_1
	lsl r2, r2, #16
	lsr r2, r2, #16
	bx r3
_ov77_021E78EC_pool_1:
	.word ov77_021E7884

ov77_021E78F8:
	add r1, r0, r1
	mov r0, #0x46
	mov r2, #1
	lsl r0, r0, #2
	strb r2, [r1, r0]
	bx lr

ov77_021E7904:
	push {r3-r7, lr}
	mov r5, r0
	ldr r0, [r5]
	mov r6, r1
	mov r1, #0xC
	mov r7, r2
	bl Heap_Alloc
	mov r1, #0
	mov r2, #0xC
	mov r4, r0
	blx MI_CpuFill8
	mov r0, #1
	strh r0, [r4, #4]
	str r5, [r4, #8]
	mov r0, #0x46
	strb r6, [r4]
	mov r2, #0
	add r1, r5, r6
	lsl r0, r0, #2
	strb r2, [r1, r0]
	ldr r0, _ov77_021E7904_pool_1
	mov r1, r4
	mov r2, r7
	bl SysTask_CreateOnMainQueue
	pop {r3-r7, pc}
_ov77_021E7904_pool_1:
	.word ov77_021E7940

ov77_021E7940:
	push {r4-r6, lr}
	mov r5, r1
	ldrb r1, [r5]
	ldr r4, [r5, #8]
	mov r6, r0
	mov r0, #0x46
	add r2, r4, r1
	lsl r0, r0, #2
	ldrb r0, [r2, r0]
	cmp r0, #0
	beq _ov77_021E7940_branch_1
	mov r0, r4
	mov r2, #0
	bl ov77_021E7884
	ldrb r0, [r5]
	mov r2, #0
	add r1, r4, r0
	mov r0, #0x46
	lsl r0, r0, #2
	strb r2, [r1, r0]
	mov r0, r5
	bl Heap_Free
	mov r0, r6
	bl SysTask_Destroy
	pop {r4-r6, pc}
_ov77_021E7940_branch_1:
	ldrb r1, [r5, #3]
	add r0, r1, #1
	strb r0, [r5, #3]
	cmp r1, #8
	bcc _ov77_021E7940_branch_2
	ldrh r1, [r5, #4]
	mov r0, #1
	eor r0, r1
	strh r0, [r5, #4]
	mov r0, #0
	strb r0, [r5, #3]
	ldrb r1, [r5]
	ldrh r2, [r5, #4]
	mov r0, r4
	bl ov77_021E7884
_ov77_021E7940_branch_2:
	pop {r4-r6, pc}
	.balign 4

ov77_021E799C:
	push {r3-r7, lr}
	mov r6, r0
	str r3, [sp]
	mov r7, r1
	ldr r0, [r6]
	mov r1, #0xC
	mov r5, r2
	bl Heap_Alloc
	mov r4, r0
	mov r1, #0
	mov r2, #0xC
	blx MI_CpuFill8
	str r6, [r4, #8]
	strb r7, [r4, #4]
	ldrb r1, [r4, #4]
	mov r0, r6
	mov r2, #0
	bl ov77_021E7818
	str r5, [r4]
	cmp r5, #0
	beq _ov77_021E799C_branch_1
	ldr r0, [r5]
	add r0, r0, #1
	str r0, [r5]
_ov77_021E799C_branch_1:
	ldr r0, _ov77_021E799C_pool_1
	ldr r2, [sp]
	mov r1, r4
	bl SysTask_CreateOnMainQueue
	pop {r3-r7, pc}
	nop
_ov77_021E799C_pool_1:
	.word ov77_021E79E4

ov77_021E79E4:
	push {r3-r5, lr}
	mov r4, r1
	ldrb r2, [r4, #6]
	mov r5, r0
	ldr r0, [r4, #8]
	add r1, r2, #1
	strb r1, [r4, #6]
	cmp r2, #8
	bcc _ov77_021E79E4_branch_2
	mov r1, #0
	strb r1, [r4, #6]
	ldrb r2, [r4, #5]
	mov r1, #1
	eor r1, r2
	strb r1, [r4, #5]
	ldrb r1, [r4, #4]
	ldrb r2, [r4, #5]
	bl ov77_021E7818
	ldrb r1, [r4, #7]
	add r0, r1, #1
	strb r0, [r4, #7]
	cmp r1, #6
	bcc _ov77_021E79E4_branch_2
	ldr r1, [r4]
	cmp r1, #0
	beq _ov77_021E79E4_branch_1
	ldr r0, [r1]
	sub r0, r0, #1
	str r0, [r1]
_ov77_021E79E4_branch_1:
	mov r0, r4
	bl Heap_Free
	mov r0, r5
	bl SysTask_Destroy
_ov77_021E79E4_branch_2:
	pop {r3-r5, pc}
	.balign 4

ov77_021E7A30:
	push {r3-r7, lr}
	mov r6, r0
	str r2, [sp]
	mov r7, r1
	ldr r0, [r6]
	mov r1, #0x10
	mov r5, r3
	bl Heap_Alloc
	mov r4, r0
	mov r1, #0
	mov r2, #0x10
	blx MI_CpuFill8
	str r6, [r4, #0xC]
	ldr r0, [sp]
	strb r0, [r4, #5]
	mov r0, #8
	strb r7, [r4, #4]
	strb r0, [r4, #8]
	str r5, [r4]
	cmp r5, #0
	beq _ov77_021E7A30_branch_1
	ldr r0, [r5]
	add r0, r0, #1
	str r0, [r5]
_ov77_021E7A30_branch_1:
	add r2, sp, #8
	ldrb r2, [r2, #0x10]
	ldr r0, _ov77_021E7A30_pool_1
	mov r1, r4
	bl SysTask_CreateOnMainQueue
	pop {r3-r7, pc}
	nop
_ov77_021E7A30_pool_1:
	.word ov77_021E7A78

ov77_021E7A78:
	push {r4-r6, lr}
	mov r5, r1
	ldrb r1, [r5, #8]
	mov r6, r0
	ldr r4, [r5, #0xC]
	add r0, r1, #1
	strb r0, [r5, #8]
	cmp r1, #8
	bcc _ov77_021E7A78_branch_6
	ldrb r1, [r5, #4]
	ldrb r0, [r5, #7]
	cmp r1, #1
	bne _ov77_021E7A78_branch_2
	cmp r0, #0
	beq _ov77_021E7A78_branch_1
	ldrb r1, [r5, #5]
	mov r0, r4
	bl ov77_021E751C
	b _ov77_021E7A78_branch_4
_ov77_021E7A78_branch_1:
	mov r0, r4
	mov r1, #3
	bl ov77_021E751C
	b _ov77_021E7A78_branch_4
_ov77_021E7A78_branch_2:
	cmp r0, #0
	beq _ov77_021E7A78_branch_3
	mov r0, r4
	bl ov77_021E73C0
	ldrb r1, [r5, #4]
	mov r0, r4
	mov r2, #3
	bl ov77_021E741C
	b _ov77_021E7A78_branch_4
_ov77_021E7A78_branch_3:
	ldrb r1, [r5, #5]
	mov r0, r4
	bl ov77_021E74A8
_ov77_021E7A78_branch_4:
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #0
	bl ScheduleBgTilemapBufferTransfer
	mov r0, #0
	strb r0, [r5, #8]
	ldrb r1, [r5, #7]
	mov r0, #1
	eor r0, r1
	strb r0, [r5, #7]
	ldrb r1, [r5, #9]
	add r0, r1, #1
	strb r0, [r5, #9]
	cmp r1, #7
	bcc _ov77_021E7A78_branch_6
	ldr r1, [r5]
	cmp r1, #0
	beq _ov77_021E7A78_branch_5
	ldr r0, [r1]
	sub r0, r0, #1
	str r0, [r1]
_ov77_021E7A78_branch_5:
	mov r0, r5
	bl Heap_Free
	mov r0, r6
	bl SysTask_Destroy
_ov77_021E7A78_branch_6:
	pop {r4-r6, pc}

ov77_021E7B04:
	push {r3-r7, lr}
	mov r5, r0
	str r3, [sp]
	mov r6, r1
	ldr r0, [r5]
	mov r1, #0x14
	mov r7, r2
	bl Heap_Alloc
	mov r1, #0
	mov r2, #0x14
	mov r4, r0
	blx MI_CpuFill8
	ldr r0, [r5, #0x28]
	mov r2, #0
	str r0, [r4, #8]
	str r6, [r4, #4]
	str r5, [r4, #0x10]
	str r7, [r4]
	ldr r1, [r4, #8]
	mov r0, r5
	bl ov77_021E7324
	ldr r1, [r4, #4]
	mov r0, r5
	mov r2, #1
	bl ov77_021E7324
	ldr r2, [r5, #0x28]
	ldr r0, _ov77_021E7B04_pool_1
	add r1, r2, r6
	cmp r1, r0
	ble _ov77_021E7B04_branch_1
	sub r1, r0, r2
	str r1, [r4, #4]
	str r0, [r5, #0x28]
	b _ov77_021E7B04_branch_2
_ov77_021E7B04_branch_1:
	str r1, [r5, #0x28]
_ov77_021E7B04_branch_2:
	ldr r1, [r4]
	cmp r1, #0
	beq _ov77_021E7B04_branch_3
	ldr r0, [r1]
	add r0, r0, #1
	str r0, [r1]
_ov77_021E7B04_branch_3:
	ldr r0, _ov77_021E7B04_pool_2
	ldr r2, [sp]
	mov r1, r4
	bl SysTask_CreateOnMainQueue
	pop {r3-r7, pc}
	nop
_ov77_021E7B04_pool_1:
	.word 0x0000C350
_ov77_021E7B04_pool_2:
	.word ov77_021E7B74

ov77_021E7B74:
	push {r3-r6, lr}
	sub sp, #4
	mov r5, r1
	mov r6, r0
	ldr r0, [r5, #4]
	ldr r4, [r5, #0x10]
	cmp r0, #0
	bne _ov77_021E7B74_branch_3
	ldr r1, [r5]
	cmp r1, #0
	beq _ov77_021E7B74_branch_1
	ldr r0, [r1]
	sub r0, r0, #1
	str r0, [r1]
_ov77_021E7B74_branch_1:
	ldr r0, [r4, #0x6C]
	lsl r0, r0, #31
	lsr r0, r0, #31
	beq _ov77_021E7B74_branch_2
	mov r0, r4
	mov r1, #3
	bl ov77_021E751C
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #0
	bl ScheduleBgTilemapBufferTransfer
_ov77_021E7B74_branch_2:
	mov r0, r5
	bl Heap_Free
	mov r0, r6
	bl SysTask_Destroy
	add sp, #4
	pop {r3-r6, pc}
_ov77_021E7B74_branch_3:
	mov r0, r4
	bl ov77_021E715C
	cmp r0, #0
	beq _ov77_021E7B74_branch_5
	ldr r1, [r5, #8]
	ldr r0, [r5, #4]
	add r0, r1, r0
	str r0, [r5, #8]
	ldr r0, [r4, #0x6C]
	lsl r0, r0, #31
	lsr r0, r0, #31
	beq _ov77_021E7B74_branch_4
	mov r0, r4
	add r0, #0x4A
	ldrh r1, [r0]
	ldr r0, [r5, #4]
	add r1, r1, r0
	mov r0, r4
	add r0, #0x4A
	strh r1, [r0]
	mov r0, r4
	add r0, #0x4A
	ldrh r0, [r0]
	ldr r1, _ov77_021E7B74_pool_1
	cmp r0, r1
	bls _ov77_021E7B74_branch_4
	mov r0, r4
	add r0, #0x4A
	strh r1, [r0]
_ov77_021E7B74_branch_4:
	mov r0, #0
	str r0, [r5, #4]
	b _ov77_021E7B74_branch_7
_ov77_021E7B74_branch_5:
	ldr r0, [r5, #8]
	add r0, r0, #1
	str r0, [r5, #8]
	ldr r0, [r4, #0x6C]
	lsl r0, r0, #31
	lsr r0, r0, #31
	beq _ov77_021E7B74_branch_6
	mov r0, r4
	add r0, #0x4A
	ldrh r1, [r0]
	ldr r0, _ov77_021E7B74_pool_1
	cmp r1, r0
	bcs _ov77_021E7B74_branch_6
	mov r0, r4
	add r0, #0x4A
	ldrh r0, [r0]
	add r1, r0, #1
	mov r0, r4
	add r0, #0x4A
	strh r1, [r0]
_ov77_021E7B74_branch_6:
	ldr r0, [r5, #4]
	sub r0, r0, #1
	str r0, [r5, #4]
_ov77_021E7B74_branch_7:
	ldr r0, _ov77_021E7B74_pool_2
	bl PlaySE
	ldr r1, [r5, #8]
	mov r0, r4
	mov r2, #0
	bl ov77_021E7324
	ldr r1, [r5, #4]
	mov r0, r4
	mov r2, #1
	bl ov77_021E7324
	ldr r0, [r4, #0x6C]
	lsl r0, r0, #31
	lsr r0, r0, #31
	beq _ov77_021E7B74_branch_8
	mov r0, #0x15
	mov r1, r4
	str r0, [sp]
	add r1, #0x4A
	ldrh r1, [r1]
	mov r0, r4
	mov r2, #3
	mov r3, #7
	bl ov77_021E7604
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #0
	bl ScheduleBgTilemapBufferTransfer
_ov77_021E7B74_branch_8:
	add sp, #4
	pop {r3-r6, pc}
	nop
_ov77_021E7B74_pool_1:
	.word 0x000003E7
_ov77_021E7B74_pool_2:
	.word 0x0000062C

ov77_021E7C7C:
	push {r3-r7, lr}
	mov r5, r0
	ldr r0, [r5]
	mov r6, r1
	mov r1, #0x18
	mov r7, r2
	bl Heap_Alloc
	mov r4, r0
	mov r1, #0
	mov r2, #0x18
	blx MI_CpuFill8
	str r5, [r4, #0x14]
	str r6, [r4, #0x10]
	mov r1, #0
	strb r1, [r4, #6]
	mov r0, #1
	strb r1, [r4, #7]
	strb r0, [r4, #0xD]
	cmp r6, #1
	bne _ov77_021E7C7C_branch_1
	strb r0, [r4, #0xC]
	add r0, #0xFF
	strh r0, [r4, #0xA]
	b _ov77_021E7C7C_branch_2
_ov77_021E7C7C_branch_1:
	cmp r6, #2
	bne _ov77_021E7C7C_branch_2
	sub r0, r0, #2
	strb r0, [r4, #0xC]
	strh r1, [r4, #0xA]
_ov77_021E7C7C_branch_2:
	ldr r0, _ov77_021E7C7C_pool_1
	mov r1, r4
	mov r2, r7
	bl SysTask_CreateOnMainQueue
	pop {r3-r7, pc}
	nop
_ov77_021E7C7C_pool_1:
	.word ov77_021E7CCC

ov77_021E7CCC:
	push {r4, lr}
	mov r3, r1
	mov r1, #0xC
	ldrsb r4, [r3, r1]
	ldr r0, [r3, #0x14]
	cmp r4, #0
	beq _ov77_021E7CCC_branch_3
	ldrb r1, [r3, #0xD]
	cmp r1, #0
	beq _ov77_021E7CCC_branch_3
	mov r2, #0xA
	ldrsh r1, [r3, r2]
	add r1, r1, r4
	strh r1, [r3, #0xA]
	ldrsh r4, [r3, r2]
	mov r1, r2
	add r1, #0xF6
	cmp r4, r1
	blt _ov77_021E7CCC_branch_1
	mov r1, #0
	strh r1, [r3, #0xA]
	b _ov77_021E7CCC_branch_2
_ov77_021E7CCC_branch_1:
	cmp r4, #0
	bgt _ov77_021E7CCC_branch_2
	add r2, #0xF6
	strh r2, [r3, #0xA]
_ov77_021E7CCC_branch_2:
	mov r1, #0x61
	mov r4, #0xA
	lsl r1, r1, #2
	ldr r0, [r0, r1]
	mov r1, #3
	ldrsh r3, [r3, r4]
	mov r2, r1
	bl BgSetPosTextAndCommit
_ov77_021E7CCC_branch_3:
	pop {r4, pc}

ov77_021E7D14:
	push {r3-r7, lr}
	mov r5, r0
	ldr r0, [r5]
	mov r6, r1
	mov r1, #0x10
	mov r7, r2
	bl Heap_Alloc
	mov r4, r0
	mov r1, #0
	mov r2, #0x10
	blx MI_CpuFill8
	str r5, [r4, #0xC]
	str r6, [r4, #8]
	mov r0, #0
	strb r0, [r4, #6]
	strb r0, [r4, #7]
	ldr r0, _ov77_021E7D14_pool_1
	mov r1, r4
	mov r2, r7
	bl SysTask_CreateOnMainQueue
	pop {r3-r7, pc}
_ov77_021E7D14_pool_1:
	.word ov77_021E7D48

ov77_021E7D48:
	push {r3-r5, lr}
	mov r3, r1
	ldrb r2, [r3, #6]
	ldr r1, [r3, #0xC]
	add r0, r2, #1
	strb r0, [r3, #6]
	cmp r2, #0xF
	bcc _ov77_021E7D48_branch_1
	ldr r0, [r3, #8]
	ldrb r2, [r3, #7]
	lsl r0, r0, #1
	add r0, r2, r0
	mov r2, #0
	strb r2, [r3, #6]
	lsl r4, r0, #20
	ldrb r5, [r3, #7]
	mov r0, #1
	eor r0, r5
	strb r0, [r3, #7]
	mov r0, #0x20
	str r0, [sp]
	mov r5, #0xBB
	mov r0, #0x1E
	lsl r5, r5, #2
	ldr r3, [r3, #8]
	lsl r0, r0, #4
	lsl r3, r3, #20
	ldr r5, [r1, r5]
	ldr r0, [r1, r0]
	lsr r1, r4, #15
	add r1, r5, r1
	lsr r3, r3, #16
	bl PaletteData_LoadPalette
_ov77_021E7D48_branch_1:
	pop {r3-r5, pc}
	.balign 4

ov77_021E7D90:
	push {r4-r6, lr}
	mov r5, r0
	mov r0, #0x47
	lsl r0, r0, #2
	add r2, r5, r0
	lsl r0, r1, #3
	add r4, r2, r0
	ldr r0, [r4, #4]
	cmp r0, #0
	bne _ov77_021E7D90_branch_1
	mov r0, r4
	mov r1, #0
	mov r2, #8
	blx MI_CpuFill8
	pop {r4-r6, pc}
_ov77_021E7D90_branch_1:
	bl SysTask_GetData
	mov r6, r0
	mov r0, #0x61
	lsl r0, r0, #2
	mov r1, #3
	ldr r0, [r5, r0]
	mov r2, r1
	mov r3, #0
	bl BgSetPosTextAndCommit
	mov r0, r6
	bl Heap_Free
	ldr r0, [r4, #4]
	bl SysTask_Destroy
	mov r0, r4
	mov r1, #0
	mov r2, #8
	blx MI_CpuFill8
	pop {r4-r6, pc}
	.balign 4

ov77_021E7DE0:
	push {r4, lr}
	mov r2, #0x51
	lsl r2, r2, #2
	add r2, r0, r2
	lsl r0, r1, #3
	add r4, r2, r0
	ldr r0, [r4, #4]
	cmp r0, #0
	bne _ov77_021E7DE0_branch_1
	mov r0, r4
	mov r1, #0
	mov r2, #8
	blx MI_CpuFill8
	pop {r4, pc}
_ov77_021E7DE0_branch_1:
	bl SysTask_GetData
	bl Heap_Free
	ldr r0, [r4, #4]
	bl SysTask_Destroy
	mov r0, r4
	mov r1, #0
	mov r2, #8
	blx MI_CpuFill8
	pop {r4, pc}

ov77_021E7E18:
	push {r3-r5, lr}
	mov r5, r0
	mov r4, r1
	bl ov77_021E7D90
	mov r0, r5
	mov r1, r4
	bl ov77_021E7DE0
	pop {r3-r5, pc}

ov77_021E7E2C:
	push {r3-r5, lr}
	mov r5, r1
	mov r2, #9
	mov r4, r0
	bl ov77_021E7D14
	lsl r1, r5, #3
	add r2, r4, r1
	mov r1, #0x52
	lsl r1, r1, #2
	str r0, [r2, r1]
	pop {r3-r5, pc}

ov77_021E7E44:
	push {r3-r5, lr}
	mov r5, r1
	mov r2, #9
	mov r4, r0
	bl ov77_021E7C7C
	lsl r1, r5, #3
	add r2, r4, r1
	mov r1, #0x12
	lsl r1, r1, #4
	str r0, [r2, r1]
	pop {r3-r5, pc}

ov77_021E7E5C:
	push {r3-r5, lr}
	sub sp, #0x10
	mov r5, r0
	mov r0, #0
	str r0, [sp]
	str r0, [sp, #4]
	str r0, [sp, #8]
	ldr r0, [r5]
	mov r2, #0x61
	str r0, [sp, #0xC]
	mov r0, #0x2F
	lsl r0, r0, #4
	lsl r2, r2, #2
	mov r4, r1
	ldr r0, [r5, r0]
	ldr r2, [r5, r2]
	add r1, #0xF
	mov r3, #3
	bl GfGfxLoader_LoadScrnDataFromOpenNarc
	mov r0, r5
	mov r1, r4
	bl ov77_021E7E44
	mov r0, r5
	mov r1, r4
	bl ov77_021E7E2C
	mov r0, #0x5B
	lsl r0, r0, #2
	str r4, [r5, r0]
	add sp, #0x10
	pop {r3-r5, pc}
	.balign 4

ov77_021E7EA0:
	push {r3-r7, lr}
	mov r6, r0
	ldr r0, [r6]
	mov r7, r1
	mov r1, #0x10
	mov r5, r2
	bl Heap_Alloc
	mov r1, #0
	mov r2, #0x10
	mov r4, r0
	blx MI_CpuFill8
	mov r0, #0
	strh r0, [r4, #6]
	str r7, [r4, #8]
	str r6, [r4, #0xC]
	str r5, [r4]
	cmp r5, #0
	beq _ov77_021E7EA0_branch_1
	ldr r0, [r5]
	add r0, r0, #1
	str r0, [r5]
_ov77_021E7EA0_branch_1:
	ldr r0, _ov77_021E7EA0_pool_1
	mov r1, r4
	mov r2, #6
	bl SysTask_CreateOnMainQueue
	pop {r3-r7, pc}
	nop
_ov77_021E7EA0_pool_1:
	.word ov77_021E7EE0

ov77_021E7EE0:
	push {r3-r6, lr}
	sub sp, #4
	mov r5, r1
	mov r6, r0
	ldrh r0, [r5, #4]
	ldr r4, [r5, #0xC]
	cmp r0, #0
	beq _ov77_021E7EE0_branch_1
	cmp r0, #1
	beq _ov77_021E7EE0_branch_2
	cmp r0, #2
	beq _ov77_021E7EE0_branch_3
	b _ov77_021E7EE0_branch_4
_ov77_021E7EE0_branch_1:
	bl ScreenBrightnessData_InitAll
	mov r0, #1
	str r0, [sp]
	mov r0, #8
	mov r1, #0x10
	mov r2, #0
	mov r3, r0
	bl StartBrightnessTransition
	ldrh r0, [r5, #4]
	add sp, #4
	add r0, r0, #1
	strh r0, [r5, #4]
	pop {r3-r6, pc}
_ov77_021E7EE0_branch_2:
	bl DoAllScreenBrightnessTransitionStep
	mov r0, #1
	bl IsBrightnessTransitionActive
	cmp r0, #0
	beq _ov77_021E7EE0_branch_6
	mov r1, #0x5B
	lsl r1, r1, #2
	ldr r1, [r4, r1]
	mov r0, r4
	bl ov77_021E7E18
	ldr r1, [r5, #8]
	mov r0, r4
	bl ov77_021E7E5C
	bl ScreenBrightnessData_InitAll
	mov r0, #1
	str r0, [sp]
	mov r0, #8
	mov r1, #0
	mov r2, #0x10
	mov r3, r0
	bl StartBrightnessTransition
	ldrh r0, [r5, #4]
	add sp, #4
	add r0, r0, #1
	strh r0, [r5, #4]
	pop {r3-r6, pc}
_ov77_021E7EE0_branch_3:
	bl DoAllScreenBrightnessTransitionStep
	mov r0, #1
	bl IsBrightnessTransitionActive
	cmp r0, #0
	beq _ov77_021E7EE0_branch_6
	bl ScreenBrightnessData_InitAll
	ldrh r0, [r5, #4]
	add sp, #4
	add r0, r0, #1
	strh r0, [r5, #4]
	pop {r3-r6, pc}
_ov77_021E7EE0_branch_4:
	ldr r1, [r5]
	cmp r1, #0
	beq _ov77_021E7EE0_branch_5
	ldr r0, [r1]
	sub r0, r0, #1
	str r0, [r1]
_ov77_021E7EE0_branch_5:
	mov r0, r5
	bl Heap_Free
	mov r0, r6
	bl SysTask_Destroy
_ov77_021E7EE0_branch_6:
	add sp, #4
	pop {r3-r6, pc}

ov77_021E7F90:
	push {r3-r7, lr}
	mov r5, r0
	ldr r0, [r5]
	mov r6, r1
	mov r1, #0x18
	mov r7, r2
	str r3, [sp]
	bl Heap_Alloc
	mov r1, #0
	mov r2, #0x18
	mov r4, r0
	blx MI_CpuFill8
	mov r0, #0
	strh r0, [r4, #0xC]
	strb r6, [r4, #4]
	str r7, [r4, #0x10]
	mov r1, #3
	ldr r0, [sp]
	str r5, [r4, #0x14]
	str r0, [r4]
	mov r0, #0x1F
	strh r0, [r4, #8]
	mov r0, #0x61
	lsl r0, r0, #2
	ldrh r3, [r4, #6]
	ldr r0, [r5, r0]
	mov r2, r1
	bl BgSetPosTextAndCommit
	mov r0, #8
	ldrsh r0, [r4, r0]
	ldrh r2, [r4, #8]
	sub r0, r0, #1
	strh r0, [r4, #8]
	ldr r1, [r4, #0x10]
	mov r0, r5
	lsl r1, r1, #24
	lsr r1, r1, #24
	bl ov77_021E8010
	ldr r1, [r4, #0x10]
	ldrh r2, [r4, #8]
	lsl r1, r1, #24
	mov r0, r5
	lsr r1, r1, #24
	bl ov77_021E8010
	ldr r1, [r4]
	cmp r1, #0
	beq _ov77_021E7F90_branch_1
	ldr r0, [r1]
	add r0, r0, #1
	str r0, [r1]
_ov77_021E7F90_branch_1:
	ldr r0, _ov77_021E7F90_pool_1
	mov r1, r4
	mov r2, #5
	bl SysTask_CreateOnMainQueue
	pop {r3-r7, pc}
	nop
_ov77_021E7F90_pool_1:
	.word ov77_021E805C

ov77_021E8010:
	push {r4-r5, lr}
	sub sp, #0x1C
	mov r4, r0
	mov r0, #0xAD
	lsl r0, r0, #2
	add r3, r4, r0
	lsl r0, r1, #4
	mov r1, #0x20
	str r1, [sp]
	mov r1, #1
	add r0, r3, r0
	str r1, [sp, #4]
	ldr r1, [r0, #8]
	mov r5, #0
	str r1, [sp, #8]
	lsl r1, r2, #24
	str r5, [sp, #0xC]
	lsr r3, r1, #24
	str r3, [sp, #0x10]
	ldrb r1, [r0, #0xC]
	mov r2, r5
	str r1, [sp, #0x14]
	ldrb r0, [r0, #0xD]
	mov r1, #3
	str r0, [sp, #0x18]
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	bl CopyToBgTilemapRect
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #3
	bl ScheduleBgTilemapBufferTransfer
	add sp, #0x1C
	pop {r4-r5, pc}

ov77_021E805C:
	push {r4-r6, lr}
	mov r5, r1
	mov r6, r0
	mov r0, #0x61
	ldr r4, [r5, #0x14]
	lsl r0, r0, #2
	ldr r0, [r4, r0]
	mov r1, #3
	mov r2, #5
	mov r3, #0x10
	bl BgSetPosTextAndCommit
	ldrh r0, [r5, #6]
	add r0, #0x10
	strh r0, [r5, #6]
	mov r0, #8
	ldrsh r0, [r5, r0]
	add r0, #0x1F
	lsr r2, r0, #31
	lsl r1, r0, #27
	sub r1, r1, r2
	mov r0, #0x1B
	ror r1, r0
	add r0, r2, r1
	strh r0, [r5, #8]
	ldr r1, [r5, #0x10]
	ldrh r2, [r5, #8]
	lsl r1, r1, #24
	mov r0, r4
	lsr r1, r1, #24
	bl ov77_021E8010
	mov r0, #8
	ldrsh r0, [r5, r0]
	add r0, #0x1F
	lsr r2, r0, #31
	lsl r1, r0, #27
	sub r1, r1, r2
	mov r0, #0x1B
	ror r1, r0
	add r0, r2, r1
	strh r0, [r5, #8]
	ldr r1, [r5, #0x10]
	ldrh r2, [r5, #8]
	lsl r1, r1, #24
	mov r0, r4
	lsr r1, r1, #24
	bl ov77_021E8010
	ldrh r0, [r5, #6]
	cmp r0, #0xF0
	bcc _ov77_021E805C_branch_2
	ldr r1, [r5]
	cmp r1, #0
	beq _ov77_021E805C_branch_1
	ldr r0, [r1]
	sub r0, r0, #1
	str r0, [r1]
_ov77_021E805C_branch_1:
	mov r0, r5
	bl Heap_Free
	mov r0, r6
	bl SysTask_Destroy
_ov77_021E805C_branch_2:
	pop {r4-r6, pc}
	.balign 4

ov77_021E80E0:
	push {r3-r7, lr}
	mov r6, r0
	ldr r0, [r6]
	mov r4, r1
	mov r1, #0x20
	mov r7, r2
	str r3, [sp]
	bl Heap_Alloc
	mov r1, #0
	mov r2, #0x20
	mov r5, r0
	blx MI_CpuFill8
	mov r0, #0
	strh r0, [r5, #0x10]
	strb r4, [r5, #0xA]
	strb r7, [r5, #0xB]
	ldrb r0, [r5, #0xA]
	mov r1, #3
	strb r0, [r5, #0xC]
	add r0, r0, #1
	blx _s32_div_f
	strb r1, [r5, #0xD]
	bl LCRandom
	mov r1, #5
	blx _s32_div_f
	add r1, r1, #2
	lsl r0, r1, #1
	add r0, r1, r0
	strb r0, [r5, #9]
	ldrb r1, [r5, #0xB]
	ldrb r0, [r5, #0xA]
	sub r2, r1, r0
	bpl _ov77_021E80E0_branch_1
	ldrb r1, [r5, #9]
	add r0, r2, #3
	add r0, r1, r0
	b _ov77_021E80E0_branch_2
_ov77_021E80E0_branch_1:
	ldrb r0, [r5, #9]
	add r0, r0, r2
_ov77_021E80E0_branch_2:
	strb r0, [r5, #9]
	ldr r0, [sp]
	str r6, [r5, #0x1C]
	str r0, [r5]
	mov r0, #0x7E
	lsl r0, r0, #2
	ldr r0, [r6, r0]
	mov r4, #0
	str r0, [r5, #0x18]
_ov77_021E80E0_branch_3:
	ldrb r0, [r5, #0xC]
	cmp r4, r0
	beq _ov77_021E80E0_branch_4
	mov r0, r6
	mov r1, r4
	bl ov77_021E7E2C
_ov77_021E80E0_branch_4:
	add r4, r4, #1
	cmp r4, #3
	blt _ov77_021E80E0_branch_3
	ldr r1, [r5]
	cmp r1, #0
	beq _ov77_021E80E0_branch_5
	ldr r0, [r1]
	add r0, r0, #1
	str r0, [r1]
_ov77_021E80E0_branch_5:
	ldr r0, _ov77_021E80E0_pool_1
	mov r1, r5
	mov r2, #6
	bl SysTask_CreateOnMainQueue
	pop {r3-r7, pc}
	nop
_ov77_021E80E0_pool_1:
	.word ov77_021E817C

ov77_021E817C:
	push {r3-r7, lr}
	mov r4, r1
	mov r7, r0
	ldrh r0, [r4, #0xE]
	ldr r6, [r4, #0x1C]
	cmp r0, #5
	bls _ov77_021E817C_branch_1
	b _ov77_021E817C_branch_4
_ov77_021E817C_branch_1:
	add r0, r0, r0
	add r0, pc
	ldrh r0, [r0, #6]
	lsl r0, r0, #16
	asr r0, r0, #16
	add pc, r0
_ov77_021E817C_table_1:
	.short _ov77_021E817C_case_1 - _ov77_021E817C_table_1 - 2
	.short _ov77_021E817C_case_2 - _ov77_021E817C_table_1 - 2
	.short _ov77_021E817C_case_3 - _ov77_021E817C_table_1 - 2
	.short _ov77_021E817C_case_4 - _ov77_021E817C_table_1 - 2
	.short _ov77_021E817C_case_5 - _ov77_021E817C_table_1 - 2
	.short _ov77_021E817C_case_6 - _ov77_021E817C_table_1 - 2
_ov77_021E817C_case_1:
	bl ScreenBrightnessData_InitAll
	mov r0, #1
	str r0, [sp]
	mov r0, #0x10
	mov r1, r0
	mov r2, #0
	mov r3, #8
	bl StartBrightnessTransition
	ldrh r0, [r4, #0xE]
	add r0, r0, #1
	strh r0, [r4, #0xE]
	pop {r3-r7, pc}
_ov77_021E817C_case_2:
	bl DoAllScreenBrightnessTransitionStep
	mov r0, #1
	bl IsBrightnessTransitionActive
	cmp r0, #0
	bne _ov77_021E817C_branch_2
	b _ov77_021E817C_branch_8
_ov77_021E817C_branch_2:
	ldr r0, [r4, #0x18]
	mov r1, #0xC
	bl Sprite_SetAnimCtrlSeq
	ldr r0, [r4, #0x18]
	mov r1, #1
	bl Sprite_SetDrawPriority
	mov r1, #0x54
	ldr r0, [r4, #0x18]
	mov r2, r1
	bl Sprite_SetPositionXY
	ldr r0, [r4, #0x18]
	mov r1, #1
	bl Sprite_SetDrawFlag
	ldrb r1, [r4, #0xA]
	mov r0, r6
	bl ov77_021E7D90
	bl ScreenBrightnessData_InitAll
	mov r0, #1
	str r0, [sp]
	mov r0, #0x10
	mov r1, #0
	mov r2, r0
	mov r3, #8
	bl StartBrightnessTransition
	ldrh r0, [r4, #0xE]
	add r0, r0, #1
	strh r0, [r4, #0xE]
	pop {r3-r7, pc}
_ov77_021E817C_case_3:
	bl DoAllScreenBrightnessTransitionStep
	mov r0, #1
	bl IsBrightnessTransitionActive
	cmp r0, #0
	beq _ov77_021E817C_branch_8
	ldrh r0, [r4, #0xE]
	add r0, r0, #1
	strh r0, [r4, #0xE]
_ov77_021E817C_case_4:
	ldrb r1, [r4, #0xC]
	ldrb r2, [r4, #0xD]
	mov r0, r6
	add r3, r4, #4
	bl ov77_021E7F90
	ldrh r0, [r4, #0xE]
	add r0, r0, #1
	strh r0, [r4, #0xE]
	pop {r3-r7, pc}
_ov77_021E817C_case_5:
	ldr r0, [r4, #4]
	cmp r0, #0
	bne _ov77_021E817C_branch_8
	ldrb r0, [r4, #0xD]
	mov r1, #3
	strb r0, [r4, #0xC]
	ldrb r0, [r4, #0xD]
	add r0, r0, #1
	blx _s32_div_f
	strb r1, [r4, #0xD]
	ldrb r0, [r4, #8]
	add r0, r0, #1
	strb r0, [r4, #8]
	ldrb r1, [r4, #8]
	ldrb r0, [r4, #9]
	cmp r1, r0
	bcs _ov77_021E817C_branch_3
	mov r0, #3
	strh r0, [r4, #0xE]
	pop {r3-r7, pc}
_ov77_021E817C_branch_3:
	bl ScreenBrightnessData_InitAll
	mov r0, #1
	str r0, [sp]
	mov r0, #8
	mov r1, #0x10
	mov r2, #0
	mov r3, r0
	bl StartBrightnessTransition
	ldrh r0, [r4, #0xE]
	add r0, r0, #1
	strh r0, [r4, #0xE]
	pop {r3-r7, pc}
_ov77_021E817C_case_6:
	bl DoAllScreenBrightnessTransitionStep
	mov r0, #1
	bl IsBrightnessTransitionActive
	cmp r0, #0
	beq _ov77_021E817C_branch_8
	ldr r0, [r4, #0x18]
	mov r1, #0
	bl Sprite_SetDrawFlag
	ldr r0, [r4, #0x18]
	mov r1, #3
	bl Sprite_SetDrawPriority
	ldrb r1, [r4, #0xC]
	mov r0, r6
	bl ov77_021E7E44
	mov r0, #0x5B
	ldrb r1, [r4, #0xC]
	lsl r0, r0, #2
	str r1, [r6, r0]
	bl ScreenBrightnessData_InitAll
	mov r0, #1
	str r0, [sp]
	mov r0, #0x10
	mov r1, #0
	mov r2, r0
	mov r3, #8
	bl StartBrightnessTransition
	ldrh r0, [r4, #0xE]
	add r0, r0, #1
	strh r0, [r4, #0xE]
	pop {r3-r7, pc}
_ov77_021E817C_branch_4:
	bl DoAllScreenBrightnessTransitionStep
	mov r0, #1
	bl IsBrightnessTransitionActive
	cmp r0, #0
	beq _ov77_021E817C_branch_8
	mov r5, #0
_ov77_021E817C_branch_5:
	ldrb r0, [r4, #0xC]
	cmp r5, r0
	beq _ov77_021E817C_branch_6
	mov r0, r6
	mov r1, r5
	bl ov77_021E7DE0
_ov77_021E817C_branch_6:
	add r5, r5, #1
	cmp r5, #3
	blt _ov77_021E817C_branch_5
	ldr r1, [r4]
	cmp r1, #0
	beq _ov77_021E817C_branch_7
	ldr r0, [r1]
	sub r0, r0, #1
	str r0, [r1]
_ov77_021E817C_branch_7:
	mov r0, r4
	bl Heap_Free
	mov r0, r7
	bl SysTask_Destroy
_ov77_021E817C_branch_8:
	pop {r3-r7, pc}

ov77_021E830C:
	push {r3-r6, lr}
	sub sp, #0x1C
	mov r5, r0
	mov r0, #6
	str r0, [sp]
	mov r3, #0xAB
	str r0, [sp, #4]
	lsl r3, r3, #2
	ldr r6, [r5, r3]
	add r4, r2, #1
	str r6, [sp, #8]
	mov r6, r2
	mul r6, r0
	mul r0, r1
	lsl r2, r6, #24
	lsr r2, r2, #24
	lsl r0, r0, #24
	str r2, [sp, #0xC]
	lsr r0, r0, #24
	str r0, [sp, #0x10]
	add r0, r3, #4
	ldrb r0, [r5, r0]
	lsl r1, r4, #24
	lsr r1, r1, #24
	str r0, [sp, #0x14]
	add r0, r3, #5
	ldrb r0, [r5, r0]
	mov r2, #0xD
	mov r3, #9
	str r0, [sp, #0x18]
	mov r0, #0x61
	lsl r0, r0, #2
	ldr r0, [r5, r0]
	bl CopyToBgTilemapRect
	mov r0, #0x61
	lsl r0, r0, #2
	lsl r1, r4, #24
	ldr r0, [r5, r0]
	lsr r1, r1, #24
	bl ScheduleBgTilemapBufferTransfer
	add sp, #0x1C
	pop {r3-r6, pc}

ov77_021E8364:
	push {r4-r7, lr}
	sub sp, #0xC
	mov r6, r0
	str r3, [sp, #8]
	mov r7, r1
	ldr r0, [r6]
	mov r1, #0xC
	mov r5, r2
	bl Heap_Alloc
	mov r4, r0
	mov r1, #0
	mov r2, #0xC
	blx MI_CpuFill8
	str r6, [r4, #8]
	strb r7, [r4, #7]
	mov r3, #0x10
	ldr r0, _ov77_021E8364_pool_1
	str r3, [sp]
	str r0, [sp, #4]
	mov r0, #0x1E
	lsl r0, r0, #4
	ldr r0, [r6, r0]
	mov r1, #0
	mov r2, #0x70
	bl PaletteData_BlendPalette
	ldrb r1, [r4, #7]
	mov r0, r6
	mov r2, #1
	bl ov77_021E830C
	mov r0, #0x10
	strb r0, [r4, #6]
	str r5, [r4]
	cmp r5, #0
	beq _ov77_021E8364_branch_1
	ldr r0, [r5]
	add r0, r0, #1
	str r0, [r5]
_ov77_021E8364_branch_1:
	ldr r0, _ov77_021E8364_pool_2
	ldr r2, [sp, #8]
	mov r1, r4
	bl SysTask_CreateOnMainQueue
	add sp, #0xC
	pop {r4-r7, pc}
_ov77_021E8364_pool_1:
	.word 0x00006B5A
_ov77_021E8364_pool_2:
	.word ov77_021E83CC

ov77_021E83CC:
	push {r3-r5, lr}
	sub sp, #8
	mov r4, r1
	mov r5, r0
	ldrb r0, [r4, #6]
	mov r2, #0x70
	mov r3, #0x10
	str r0, [sp]
	ldr r0, _ov77_021E83CC_pool_1
	str r0, [sp, #4]
	mov r0, #0x1E
	ldr r1, [r4, #8]
	lsl r0, r0, #4
	ldr r0, [r1, r0]
	mov r1, #0
	bl PaletteData_BlendPalette
	ldrb r1, [r4, #6]
	sub r0, r1, #1
	strb r0, [r4, #6]
	cmp r1, #0
	bne _ov77_021E83CC_branch_2
	ldr r1, [r4]
	cmp r1, #0
	beq _ov77_021E83CC_branch_1
	ldr r0, [r1]
	sub r0, r0, #1
	str r0, [r1]
_ov77_021E83CC_branch_1:
	mov r0, r4
	bl Heap_Free
	mov r0, r5
	bl SysTask_Destroy
_ov77_021E83CC_branch_2:
	add sp, #8
	pop {r3-r5, pc}
_ov77_021E83CC_pool_1:
	.word 0x00006B5A

ov77_021E8418:
	push {r3-r7, lr}
	mov r6, r0
	str r3, [sp]
	mov r7, r1
	ldr r0, [r6]
	mov r1, #0x10
	mov r5, r2
	bl Heap_Alloc
	mov r4, r0
	mov r1, #0
	mov r2, #0x10
	blx MI_CpuFill8
	str r6, [r4, #0xC]
	strb r7, [r4, #6]
	mov r7, #0
	ldr r3, _ov77_021E8418_pool_1
	strb r7, [r4, #7]
	mov r0, #0x30
	strb r0, [r4, #8]
	mov r0, #2
	strb r0, [r4, #9]
	ldrb r1, [r4, #8]
	ldr r0, _ov77_021E8418_pool_2
	mov r2, r3
	add r1, #0x48
	strh r0, [r3]
	lsl r0, r1, #24
	lsr r1, r0, #24
	mov r0, #0x12
	lsl r0, r0, #10
	orr r0, r1
	strh r0, [r3, #4]
	sub r2, #0x40
	ldr r1, [r2]
	ldr r0, _ov77_021E8418_pool_3
	and r0, r1
	lsl r1, r3, #7
	orr r0, r1
	str r0, [r2]
	ldrb r1, [r4, #6]
	mov r0, r6
	mov r2, r7
	bl ov77_021E830C
	mov r0, r6
	mov r1, #4
	bl ov77_021E7308
	ldr r0, _ov77_021E8418_pool_4
	bl PlaySE
	str r5, [r4]
	cmp r5, #0
	beq _ov77_021E8418_branch_1
	ldr r0, [r5]
	add r0, r0, #1
	str r0, [r5]
_ov77_021E8418_branch_1:
	ldr r0, _ov77_021E8418_pool_5
	ldr r2, [sp]
	mov r1, r4
	bl SysTask_CreateOnMainQueue
	pop {r3-r7, pc}
	nop
_ov77_021E8418_pool_1:
	.word 0x04000040
_ov77_021E8418_pool_2:
	.word 0x00006898
_ov77_021E8418_pool_3:
	.word 0xFFFF1FFF
_ov77_021E8418_pool_4:
	.word 0x0000093C
_ov77_021E8418_pool_5:
	.word ov77_021E84B0

ov77_021E84B0:
	push {r3-r5, lr}
	mov r4, r1
	ldrb r3, [r4, #8]
	mov r5, r0
	ldr r0, [r4, #0xC]
	ldr r2, _ov77_021E84B0_pool_1
	ldr r1, _ov77_021E84B0_pool_2
	add r3, #0x48
	strh r2, [r1]
	lsl r2, r3, #24
	lsr r3, r2, #24
	mov r2, #0x12
	lsl r2, r2, #10
	orr r2, r3
	strh r2, [r1, #4]
	ldrb r2, [r4, #8]
	cmp r2, #0
	beq _ov77_021E84B0_branch_1
	ldrb r0, [r4, #9]
	sub r0, r2, r0
	strb r0, [r4, #8]
	pop {r3-r5, pc}
_ov77_021E84B0_branch_1:
	sub r1, #0x40
	ldr r3, [r1]
	ldr r2, _ov77_021E84B0_pool_3
	and r2, r3
	str r2, [r1]
	ldr r2, [r4]
	cmp r2, #0
	beq _ov77_021E84B0_branch_2
	ldr r1, [r2]
	sub r1, r1, #1
	str r1, [r2]
_ov77_021E84B0_branch_2:
	mov r1, #1
	bl ov77_021E7308
	mov r0, r4
	bl Heap_Free
	mov r0, r5
	bl SysTask_Destroy
	pop {r3-r5, pc}
	nop
_ov77_021E84B0_pool_1:
	.word 0x00006898
_ov77_021E84B0_pool_2:
	.word 0x04000040
_ov77_021E84B0_pool_3:
	.word 0xFFFF1FFF

ov77_021E8514:
	push {r3-r7, lr}
	mov r6, r0
	ldr r0, [r6]
	mov r5, r1
	mov r1, #0xC
	mov r7, r2
	bl Heap_Alloc
	mov r4, r0
	mov r1, #0
	mov r2, #0xC
	blx MI_CpuFill8
	mov r0, #0
	str r6, [r4, #8]
	strb r0, [r4, #6]
	str r5, [r4]
	cmp r5, #0
	beq _ov77_021E8514_branch_1
	ldr r0, [r5]
	add r0, r0, #1
	str r0, [r5]
_ov77_021E8514_branch_1:
	ldr r0, _ov77_021E8514_pool_1
	mov r1, r4
	mov r2, r7
	bl SysTask_CreateOnMainQueue
	pop {r3-r7, pc}
_ov77_021E8514_pool_1:
	.word ov77_021E8550

ov77_021E8550:
	push {r4-r6, lr}
	sub sp, #8
	mov r5, r1
	mov r6, r0
	ldrb r0, [r5, #6]
	ldr r4, [r5, #8]
	mov r1, #0
	str r0, [sp]
	ldr r0, _ov77_021E8550_pool_1
	mov r2, #0x70
	str r0, [sp, #4]
	mov r0, #0x1E
	lsl r0, r0, #4
	ldr r0, [r4, r0]
	mov r3, #0x20
	bl PaletteData_BlendPalette
	ldrb r0, [r5, #6]
	add r0, r0, #2
	strb r0, [r5, #6]
	ldrb r0, [r5, #6]
	cmp r0, #0x10
	bcc _ov77_021E8550_branch_2
	mov r1, #0
	mov r0, r4
	mov r2, r1
	bl ov77_021E830C
	mov r0, r4
	mov r1, #0
	mov r2, #1
	bl ov77_021E830C
	mov r1, #0
	ldr r0, _ov77_021E8550_pool_1
	str r1, [sp]
	str r0, [sp, #4]
	mov r0, #0x1E
	lsl r0, r0, #4
	ldr r0, [r4, r0]
	mov r2, #0x80
	mov r3, #0x10
	bl PaletteData_BlendPalette
	ldr r1, [r5]
	cmp r1, #0
	beq _ov77_021E8550_branch_1
	ldr r0, [r1]
	sub r0, r0, #1
	str r0, [r1]
_ov77_021E8550_branch_1:
	mov r0, r5
	bl Heap_Free
	mov r0, r6
	bl SysTask_Destroy
_ov77_021E8550_branch_2:
	add sp, #8
	pop {r4-r6, pc}
_ov77_021E8550_pool_1:
	.word 0x00006B5A

ov77_021E85C8:
	push {r3-r7, lr}
	mov r4, #0
	mov r6, #0x7E
	mov r5, r0
	mov r7, r4
	lsl r6, r6, #2
_ov77_021E85C8_branch_1:
	ldr r0, [r5, r6]
	mov r1, r7
	bl Sprite_SetDrawFlag
	add r4, r4, #1
	add r5, r5, #4
	cmp r4, #5
	blt _ov77_021E85C8_branch_1
	pop {r3-r7, pc}
	.balign 4

ov77_021E85E8:
	push {r3-r7, lr}
	mov r6, r0
	str r3, [sp]
	mov r7, r1
	ldr r0, [r6]
	mov r1, #0x10
	mov r5, r2
	bl Heap_Alloc
	mov r4, r0
	mov r1, #0
	mov r2, #0x10
	blx MI_CpuFill8
	str r6, [r4, #0xC]
	mov r0, #0
	strb r0, [r4, #6]
	mov r0, #0x7E
	strb r7, [r4, #7]
	lsl r0, r0, #2
	ldr r0, [r6, r0]
	add r7, #0xA
	str r0, [r4, #8]
	mov r1, r7
	bl Sprite_SetAnimCtrlSeq
	ldr r0, [r4, #8]
	mov r1, #0x44
	mov r2, #0x54
	bl Sprite_SetPositionXY
	ldr r0, [r4, #8]
	mov r1, #1
	bl Sprite_SetDrawFlag
	ldr r0, _ov77_021E85E8_pool_1
	bl PlaySE
	str r5, [r4]
	cmp r5, #0
	beq _ov77_021E85E8_branch_1
	ldr r0, [r5]
	add r0, r0, #1
	str r0, [r5]
_ov77_021E85E8_branch_1:
	ldr r0, _ov77_021E85E8_pool_2
	ldr r2, [sp]
	mov r1, r4
	bl SysTask_CreateOnMainQueue
	pop {r3-r7, pc}
_ov77_021E85E8_pool_1:
	.word 0x0000093B
_ov77_021E85E8_pool_2:
	.word ov77_021E8654

ov77_021E8654:
	push {r3-r5, lr}
	mov r4, r1
	ldrb r3, [r4, #6]
	mov r2, #0x54
	mov r5, r0
	sub r2, r2, r3
	lsl r2, r2, #16
	ldr r0, [r4, #8]
	mov r1, #0x44
	asr r2, r2, #16
	bl Sprite_SetPositionXY
	ldrb r0, [r4, #6]
	add r0, r0, #2
	strb r0, [r4, #6]
	ldrb r0, [r4, #6]
	cmp r0, #0x10
	bcc _ov77_021E8654_branch_2
	ldr r1, [r4]
	cmp r1, #0
	beq _ov77_021E8654_branch_1
	ldr r0, [r1]
	sub r0, r0, #1
	str r0, [r1]
_ov77_021E8654_branch_1:
	mov r0, r4
	bl Heap_Free
	mov r0, r5
	bl SysTask_Destroy
_ov77_021E8654_branch_2:
	pop {r3-r5, pc}
	.balign 4

ov77_021E8694:
	push {r3-r7, lr}
	mov r5, r0
	ldr r0, [r5]
	mov r6, r1
	mov r1, #0x24
	str r2, [sp]
	mov r7, r3
	bl Heap_Alloc
	mov r4, r0
	mov r1, #0
	mov r2, #0x24
	blx MI_CpuFill8
	str r5, [r4, #0x20]
	strh r7, [r4, #0xA]
	add r1, sp, #8
	mov r0, #0x10
	ldrsh r0, [r1, r0]
	strh r0, [r4, #0xC]
	strb r6, [r4, #6]
	bl LCRandom
	lsr r1, r0, #31
	lsl r2, r0, #30
	sub r2, r2, r1
	mov r0, #0x1E
	ror r2, r0
	add r0, r1, r2
	add r0, r0, #6
	cmp r0, #0
	ble _ov77_021E8694_branch_1
	bl LCRandom
	lsr r1, r0, #31
	lsl r2, r0, #30
	sub r2, r2, r1
	mov r0, #0x1E
	ror r2, r0
	add r0, r1, r2
	add r0, r0, #6
	lsl r0, r0, #12
	blx _f_itof
	mov r1, r0
	mov r0, #0x3F
	lsl r0, r0, #24
	blx _fadd
	b _ov77_021E8694_branch_2
_ov77_021E8694_branch_1:
	bl LCRandom
	lsr r1, r0, #31
	lsl r2, r0, #30
	sub r2, r2, r1
	mov r0, #0x1E
	ror r2, r0
	add r0, r1, r2
	add r0, r0, #6
	lsl r0, r0, #12
	blx _f_itof
	mov r1, #0x3F
	lsl r1, r1, #24
	blx _fsub
_ov77_021E8694_branch_2:
	blx _f_ftoi
	str r0, [r4, #0x18]
	mov r0, #0x20
	strh r0, [r4, #0xE]
	mov r0, #0xA
	ldrsh r0, [r4, r0]
	cmp r0, #0
	ble _ov77_021E8694_branch_3
	lsl r0, r0, #12
	blx _f_itof
	mov r1, r0
	mov r0, #0x3F
	lsl r0, r0, #24
	blx _fadd
	b _ov77_021E8694_branch_4
_ov77_021E8694_branch_3:
	lsl r0, r0, #12
	blx _f_itof
	mov r1, #0x3F
	lsl r1, r1, #24
	blx _fsub
_ov77_021E8694_branch_4:
	blx _f_ftoi
	str r0, [r4, #0x14]
	mov r0, #4
	bl ov77_021E7128
	mov r1, #0x15
	lsl r0, r0, #3
	lsl r1, r1, #4
	add r0, r0, r1
	add r1, #0x18
	blx _s32_div_f
	ldr r0, [sp]
	strb r1, [r4, #8]
	add r0, r0, #3
	lsl r0, r0, #2
	add r1, r5, r0
	mov r0, #0x7B
	lsl r0, r0, #2
	ldr r0, [r1, r0]
	add r6, #8
	mov r1, r6
	str r0, [r4, #0x1C]
	bl Sprite_SetAnimCtrlSeq
	add r3, sp, #8
	mov r2, #0x10
	ldrsh r2, [r3, r2]
	ldr r0, [r4, #0x1C]
	mov r1, r7
	bl Sprite_SetPositionXY
	ldr r0, [r4, #0x1C]
	mov r1, #1
	bl Sprite_SetDrawFlag
	ldr r0, _ov77_021E8694_pool_1
	bl PlaySE
	ldr r1, [sp, #0x1C]
	str r1, [r4]
	cmp r1, #0
	beq _ov77_021E8694_branch_5
	ldr r0, [r1]
	add r0, r0, #1
	str r0, [r1]
_ov77_021E8694_branch_5:
	add r2, sp, #8
	ldrb r2, [r2, #0x18]
	ldr r0, _ov77_021E8694_pool_2
	mov r1, r4
	bl SysTask_CreateOnMainQueue
	pop {r3-r7, pc}
	nop
_ov77_021E8694_pool_1:
	.word 0x00000938
_ov77_021E8694_pool_2:
	.word ov77_021E87C0

ov77_021E87C0:
	push {r4-r6, lr}
	mov r4, r1
	mov r5, r0
	ldrb r0, [r4, #4]
	cmp r0, #0
	beq _ov77_021E87C0_branch_1
	cmp r0, #1
	b _ov77_021E87C0_branch_4
_ov77_021E87C0_branch_1:
	ldrb r0, [r4, #8]
	ldr r5, [r4, #0x18]
	bl GF_SinDegNoWrap
	asr r1, r0, #31
	asr r3, r5, #31
	mov r2, r5
	blx _ll_mul
	mov r5, #2
	mov r3, r0
	mov r2, #0xA
	mov r6, #0
	lsl r5, r5, #10
	add r3, r3, r5
	adc r1, r6
	ldrsh r2, [r4, r2]
	lsl r1, r1, #20
	lsr r3, r3, #12
	orr r3, r1
	asr r1, r3, #12
	add r1, r2, r1
	mov r2, #0xC
	ldrsh r3, [r4, r2]
	mov r2, #0x10
	ldrsh r2, [r4, r2]
	lsl r1, r1, #16
	ldr r0, [r4, #0x1C]
	sub r2, r3, r2
	lsl r2, r2, #16
	asr r1, r1, #16
	asr r2, r2, #16
	bl Sprite_SetPositionXY
	ldrb r0, [r4, #8]
	add r0, #8
	strb r0, [r4, #8]
	mov r0, #0x5A
	ldrb r1, [r4, #8]
	lsl r0, r0, #2
	cmp r1, r0
	blt _ov77_021E87C0_branch_2
	mov r0, r6
	strb r0, [r4, #8]
_ov77_021E87C0_branch_2:
	mov r0, #0x10
	ldrsh r1, [r4, r0]
	add r1, r1, #1
	strh r1, [r4, #0x10]
	ldrsh r1, [r4, r0]
	mov r0, #0xE
	ldrsh r0, [r4, r0]
	sub r0, r0, #6
	cmp r1, r0
	ble _ov77_021E87C0_branch_3
	lsr r3, r1, #31
	lsl r2, r1, #31
	sub r2, r2, r3
	mov r1, #0x1F
	ror r2, r1
	ldr r0, [r4, #0x1C]
	add r1, r3, r2
	bl Sprite_SetDrawFlag
_ov77_021E87C0_branch_3:
	mov r0, #0x10
	ldrsh r1, [r4, r0]
	mov r0, #0xE
	ldrsh r0, [r4, r0]
	cmp r1, r0
	blt _ov77_021E87C0_branch_6
	mov r0, #0xF
	strb r0, [r4, #5]
	ldrb r0, [r4, #4]
	add r0, r0, #1
	strb r0, [r4, #4]
	pop {r4-r6, pc}
_ov77_021E87C0_branch_4:
	ldrb r1, [r4, #5]
	sub r0, r1, #1
	strb r0, [r4, #5]
	cmp r1, #0
	bne _ov77_021E87C0_branch_6
	ldr r0, [r4, #0x1C]
	mov r1, #0
	bl Sprite_SetDrawFlag
	ldr r1, [r4]
	cmp r1, #0
	beq _ov77_021E87C0_branch_5
	ldr r0, [r1]
	sub r0, r0, #1
	str r0, [r1]
_ov77_021E87C0_branch_5:
	mov r0, r4
	bl Heap_Free
	mov r0, r5
	bl SysTask_Destroy
_ov77_021E87C0_branch_6:
	pop {r4-r6, pc}
	.balign 4

ov77_021E8894:
	push {r4-r5, lr}
	sub sp, #0xC
	mov r5, r0
	mov r4, r2
	cmp r1, #1
	beq _ov77_021E8894_branch_1
	cmp r1, #2
	beq _ov77_021E8894_branch_2
	cmp r1, #3
	beq _ov77_021E8894_branch_3
	add sp, #0xC
	pop {r4-r5, pc}
_ov77_021E8894_branch_1:
	mov r1, #0x54
	str r1, [sp]
	add r5, #0x34
	str r5, [sp, #4]
	mov r1, #8
	str r1, [sp, #8]
	mov r1, r4
	mov r2, #0
	mov r3, #0x44
	bl ov77_021E8694
	add sp, #0xC
	pop {r4-r5, pc}
_ov77_021E8894_branch_2:
	bl LCRandom
	lsr r2, r0, #31
	lsl r1, r0, #28
	sub r1, r1, r2
	mov r0, #0x1C
	ror r1, r0
	add r0, r2, r1
	add r0, #0x54
	lsl r0, r0, #16
	asr r0, r0, #16
	str r0, [sp]
	mov r0, r5
	add r0, #0x34
	str r0, [sp, #4]
	mov r0, #8
	str r0, [sp, #8]
	mov r0, r5
	mov r1, r4
	mov r2, #0
	mov r3, #0x38
	bl ov77_021E8694
	bl LCRandom
	lsr r2, r0, #31
	lsl r1, r0, #28
	sub r1, r1, r2
	mov r0, #0x1C
	ror r1, r0
	add r0, r2, r1
	add r0, #0x54
	lsl r0, r0, #16
	asr r0, r0, #16
	str r0, [sp]
	mov r0, r5
	add r0, #0x34
	str r0, [sp, #4]
	mov r0, #8
	str r0, [sp, #8]
	mov r0, r5
	mov r1, r4
	mov r2, #1
	mov r3, #0x50
	bl ov77_021E8694
	add sp, #0xC
	pop {r4-r5, pc}
_ov77_021E8894_branch_3:
	bl LCRandom
	lsr r2, r0, #31
	lsl r1, r0, #28
	sub r1, r1, r2
	mov r0, #0x1C
	ror r1, r0
	add r0, r2, r1
	add r0, #0x54
	lsl r0, r0, #16
	asr r0, r0, #16
	str r0, [sp]
	mov r0, r5
	add r0, #0x34
	str r0, [sp, #4]
	mov r0, #8
	str r0, [sp, #8]
	mov r0, r5
	mov r1, r4
	mov r2, #0
	mov r3, #0x44
	bl ov77_021E8694
	bl LCRandom
	lsr r2, r0, #31
	lsl r1, r0, #28
	sub r1, r1, r2
	mov r0, #0x1C
	ror r1, r0
	add r0, r2, r1
	add r0, #0x54
	lsl r0, r0, #16
	asr r0, r0, #16
	str r0, [sp]
	mov r0, r5
	add r0, #0x34
	str r0, [sp, #4]
	mov r0, #8
	str r0, [sp, #8]
	mov r0, r5
	mov r1, r4
	mov r2, #1
	mov r3, #0x54
	bl ov77_021E8694
	bl LCRandom
	lsr r2, r0, #31
	lsl r1, r0, #28
	sub r1, r1, r2
	mov r0, #0x1C
	ror r1, r0
	add r0, r2, r1
	add r0, #0x54
	lsl r0, r0, #16
	asr r0, r0, #16
	str r0, [sp]
	mov r0, r5
	add r0, #0x34
	str r0, [sp, #4]
	mov r0, #8
	str r0, [sp, #8]
	mov r0, r5
	mov r1, r4
	mov r2, #2
	mov r3, #0x34
	bl ov77_021E8694
	add sp, #0xC
	pop {r4-r5, pc}

ov77_021E89B4:
	push {r3-r7, lr}
	mov r5, r0
	str r3, [sp]
	mov r6, r1
	ldr r0, [r5]
	mov r1, #0x30
	mov r7, r2
	bl Heap_Alloc
	mov r4, r0
	mov r1, #0
	mov r2, #0x30
	blx MI_CpuFill8
	str r5, [r4, #0x2C]
	mov r0, #0x44
	strh r0, [r4, #0xA]
	mov r0, #0x54
	strh r0, [r4, #0xC]
	ldr r0, [sp]
	add r1, sp, #8
	strh r0, [r4, #0xE]
	mov r0, #0x10
	ldrsh r0, [r1, r0]
	strh r0, [r4, #0x10]
	strb r6, [r4, #6]
	mov r0, #0xE
	ldrsh r1, [r4, r0]
	mov r0, #0xA
	ldrsh r0, [r4, r0]
	sub r0, r1, r0
	cmp r0, #0
	ble _ov77_021E89B4_branch_1
	lsl r0, r0, #12
	blx _f_itof
	mov r1, r0
	mov r0, #0x3F
	lsl r0, r0, #24
	blx _fadd
	b _ov77_021E89B4_branch_2
_ov77_021E89B4_branch_1:
	lsl r0, r0, #12
	blx _f_itof
	mov r1, #0x3F
	lsl r1, r1, #24
	blx _fsub
_ov77_021E89B4_branch_2:
	blx _f_ftoi
	mov r1, #1
	lsl r1, r1, #16
	blx FX_Div
	str r0, [r4, #0x14]
	mov r0, #0x10
	ldrsh r1, [r4, r0]
	mov r0, #0xC
	ldrsh r0, [r4, r0]
	sub r0, r1, r0
	cmp r0, #0
	ble _ov77_021E89B4_branch_3
	lsl r0, r0, #12
	blx _f_itof
	mov r1, r0
	mov r0, #0x3F
	lsl r0, r0, #24
	blx _fadd
	b _ov77_021E89B4_branch_4
_ov77_021E89B4_branch_3:
	lsl r0, r0, #12
	blx _f_itof
	mov r1, #0x3F
	lsl r1, r1, #24
	blx _fsub
_ov77_021E89B4_branch_4:
	blx _f_ftoi
	mov r1, #1
	lsl r1, r1, #16
	blx FX_Div
	str r0, [r4, #0x18]
	mov r0, #0x10
	strb r0, [r4, #8]
	add r0, r7, #3
	lsl r0, r0, #2
	add r1, r5, r0
	mov r0, #0x7B
	lsl r0, r0, #2
	ldr r0, [r1, r0]
	add r6, #0xD
	mov r1, r6
	str r0, [r4, #0x28]
	bl Sprite_SetAnimCtrlSeq
	add r1, sp, #8
	ldrb r1, [r1, #0x14]
	ldr r0, [r4, #0x28]
	bl Sprite_SetDrawPriority
	mov r0, #0xA
	ldrsh r0, [r4, r0]
	cmp r0, #0
	ble _ov77_021E89B4_branch_5
	lsl r0, r0, #12
	blx _f_itof
	mov r1, r0
	mov r0, #0x3F
	lsl r0, r0, #24
	blx _fadd
	b _ov77_021E89B4_branch_6
_ov77_021E89B4_branch_5:
	lsl r0, r0, #12
	blx _f_itof
	mov r1, #0x3F
	lsl r1, r1, #24
	blx _fsub
_ov77_021E89B4_branch_6:
	blx _f_ftoi
	str r0, [r4, #0x1C]
	mov r0, #0xC
	ldrsh r0, [r4, r0]
	cmp r0, #0
	ble _ov77_021E89B4_branch_7
	lsl r0, r0, #12
	blx _f_itof
	mov r1, r0
	mov r0, #0x3F
	lsl r0, r0, #24
	blx _fadd
	b _ov77_021E89B4_branch_8
_ov77_021E89B4_branch_7:
	lsl r0, r0, #12
	blx _f_itof
	mov r1, #0x3F
	lsl r1, r1, #24
	blx _fsub
_ov77_021E89B4_branch_8:
	blx _f_ftoi
	str r0, [r4, #0x20]
	mov r0, #0
	str r0, [r4, #0x24]
	mov r1, r4
	ldr r0, [r4, #0x28]
	add r1, #0x1C
	bl Sprite_SetMatrix
	ldr r0, [r4, #0x28]
	mov r1, #1
	bl Sprite_SetDrawFlag
	ldr r1, [sp, #0x20]
	str r1, [r4]
	cmp r1, #0
	beq _ov77_021E89B4_branch_9
	ldr r0, [r1]
	add r0, r0, #1
	str r0, [r1]
_ov77_021E89B4_branch_9:
	ldr r0, _ov77_021E89B4_pool_1
	mov r1, r4
	mov r2, #8
	bl SysTask_CreateOnMainQueue
	pop {r3-r7, pc}
_ov77_021E89B4_pool_1:
	.word ov77_021E8B14

ov77_021E8B14:
	push {r3-r5, lr}
	mov r4, r1
	mov r5, r0
	ldrh r0, [r4, #4]
	cmp r0, #0
	beq _ov77_021E8B14_branch_1
	cmp r0, #1
	beq _ov77_021E8B14_branch_2
	cmp r0, #2
	b _ov77_021E8B14_branch_3
_ov77_021E8B14_branch_1:
	ldr r2, [r4, #0x1C]
	ldr r0, [r4, #0x14]
	add r1, #0x1C
	add r0, r2, r0
	str r0, [r4, #0x1C]
	ldr r2, [r4, #0x20]
	ldr r0, [r4, #0x18]
	add r0, r2, r0
	str r0, [r4, #0x20]
	ldr r0, [r4, #0x28]
	bl Sprite_SetMatrix
	ldrb r0, [r4, #8]
	sub r0, r0, #1
	strb r0, [r4, #8]
	ldrb r0, [r4, #8]
	cmp r0, #0
	bne _ov77_021E8B14_branch_5
	mov r1, #0xE
	mov r2, #0x10
	ldrsh r1, [r4, r1]
	ldrsh r2, [r4, r2]
	ldr r0, [r4, #0x28]
	bl Sprite_SetPositionXY
	mov r0, #0xF
	strb r0, [r4, #8]
	ldrh r0, [r4, #4]
	add r0, r0, #1
	strh r0, [r4, #4]
	pop {r3-r5, pc}
_ov77_021E8B14_branch_2:
	ldrb r0, [r4, #8]
	sub r0, r0, #1
	strb r0, [r4, #8]
	ldrb r0, [r4, #8]
	cmp r0, #0
	bne _ov77_021E8B14_branch_5
	ldrh r0, [r4, #4]
	add r0, r0, #1
	strh r0, [r4, #4]
	pop {r3-r5, pc}
_ov77_021E8B14_branch_3:
	ldr r0, [r4, #0x28]
	mov r1, #0
	bl Sprite_SetDrawFlag
	ldr r1, [r4]
	cmp r1, #0
	beq _ov77_021E8B14_branch_4
	ldr r0, [r1]
	sub r0, r0, #1
	str r0, [r1]
_ov77_021E8B14_branch_4:
	mov r0, r4
	bl Heap_Free
	mov r0, r5
	bl SysTask_Destroy
_ov77_021E8B14_branch_5:
	pop {r3-r5, pc}

ov77_021E8B9C:
	push {r3-r7, lr}
	sub sp, #0x18
	mov r1, #0x4D
	ldrsb r1, [r0, r1]
	str r0, [sp, #0xC]
	cmp r1, #0
	beq _ov77_021E8B9C_branch_6
	bge _ov77_021E8B9C_branch_1
	mov r0, #0
	str r0, [sp, #0x14]
	neg r1, r1
	b _ov77_021E8B9C_branch_2
_ov77_021E8B9C_branch_1:
	mov r0, #1
	str r0, [sp, #0x14]
_ov77_021E8B9C_branch_2:
	sub r0, r1, #1
	mov r1, #3
	blx _s32_div_f
	add r7, r0, #1
	cmp r7, #5
	ble _ov77_021E8B9C_branch_3
	mov r7, #5
_ov77_021E8B9C_branch_3:
	mov r4, #0
	cmp r7, #0
	ble _ov77_021E8B9C_branch_5
	sub r0, r7, #1
	lsl r1, r0, #2
	ldr r0, _ov77_021E8B9C_pool_1
	ldr r5, [r0, r1]
	ldr r0, [sp, #0xC]
	str r0, [sp, #0x10]
	add r0, #0x34
	str r0, [sp, #0x10]
_ov77_021E8B9C_branch_4:
	lsl r0, r5, #24
	lsr r1, r0, #24
	lsl r0, r1, #1
	add r6, r1, r0
	ldr r0, _ov77_021E8B9C_pool_2
	ldr r3, _ov77_021E8B9C_pool_2
	add r1, r0, r6
	ldrb r0, [r1, #1]
	mov r2, r4
	str r0, [sp]
	ldrb r0, [r1, #2]
	ldr r1, [sp, #0x14]
	str r0, [sp, #4]
	ldr r0, [sp, #0x10]
	str r0, [sp, #8]
	ldrb r3, [r3, r6]
	ldr r0, [sp, #0xC]
	bl ov77_021E89B4
	add r4, r4, #1
	add r5, r5, #1
	cmp r4, r7
	blt _ov77_021E8B9C_branch_4
_ov77_021E8B9C_branch_5:
	ldr r0, _ov77_021E8B9C_pool_3
	bl PlaySE
_ov77_021E8B9C_branch_6:
	add sp, #0x18
	pop {r3-r7, pc}
	nop
_ov77_021E8B9C_pool_1:
	.word ov77_021EA020
_ov77_021E8B9C_pool_2:
	.word ov77_021EA054
_ov77_021E8B9C_pool_3:
	.word 0x00000939

ov77_021E8C24:
	push {r4-r6, lr}
	sub sp, #0x20
	ldr r5, _ov77_021E8C24_pool_1
	add r3, sp, #0
	mov r6, r0
	mov r4, r1
	mov r2, r3
	ldmia r5!, {r0-r1}
	stmia r3!, {r0-r1}
	ldmia r5!, {r0-r1}
	stmia r3!, {r0-r1}
	ldmia r5!, {r0-r1}
	stmia r3!, {r0-r1}
	ldmia r5!, {r0-r1}
	stmia r3!, {r0-r1}
	add r1, r4, #1
	lsl r1, r1, #2
	ldr r1, [r2, r1]
	mov r0, r6
	blx _u32_div_f
	mov r0, r1
	lsl r2, r4, #2
	add r1, sp, #0
	ldr r1, [r1, r2]
	blx _u32_div_f
	add sp, #0x20
	pop {r4-r6, pc}
	nop
_ov77_021E8C24_pool_1:
	.word ov77_021EA034

ov77_021E8C64:
	push {r3-r7, lr}
	mov r5, r0
	ldr r7, _ov77_021E8C64_pool_1
	mov r6, #0
	mov r4, r5
_ov77_021E8C64_branch_1:
	ldr r0, [r5, #0x6C]
	lsl r0, r0, #31
	lsr r0, r0, #31
	beq _ov77_021E8C64_branch_2
	mov r0, r5
	add r0, #0x3D
	ldrb r0, [r0]
	ldrb r1, [r7, r0]
	b _ov77_021E8C64_branch_3
_ov77_021E8C64_branch_2:
	bl LCRandom
	mov r1, #0x15
	blx _s32_div_f
_ov77_021E8C64_branch_3:
	mov r0, r4
	add r0, #0x66
	strh r1, [r0]
	mov r0, #0x18
	mov r2, r1
	mul r2, r0
	mov r0, #0x7E
	lsl r0, r0, #2
	sub r1, r0, r2
	mov r0, r4
	add r0, #0x5A
	strh r1, [r0]
	mov r1, r4
	add r1, #0x60
	mov r0, #0
	add r6, r6, #1
	add r4, r4, #2
	strh r0, [r1]
	cmp r6, #3
	blt _ov77_021E8C64_branch_1
	pop {r3-r7, pc}
_ov77_021E8C64_pool_1:
	.word ov77_021EA110

ov77_021E8CB8:
	push {r4-r7, lr}
	sub sp, #0x14
	mov r7, r0
	mov r0, #0
	str r0, [sp, #8]
	str r0, [sp, #4]
	mov r0, #0x28
	str r0, [sp]
_ov77_021E8CB8_branch_1:
	ldr r0, [sp]
	mov r4, #0
	lsl r0, r0, #16
	asr r0, r0, #16
	mov r5, #0x58
	str r0, [sp, #0x10]
_ov77_021E8CB8_branch_2:
	ldr r2, [sp, #8]
	mov r0, r7
	mov r1, r4
	bl ov77_021E9290
	str r0, [sp, #0xC]
	ldr r0, [sp, #4]
	lsl r1, r5, #16
	add r0, r4, r0
	lsl r0, r0, #2
	add r6, r7, r0
	mov r0, #0x92
	lsl r0, r0, #2
	ldr r0, [r6, r0]
	ldr r2, [sp, #0x10]
	asr r1, r1, #16
	bl Sprite_SetPositionXY
	mov r0, #0x92
	lsl r0, r0, #2
	ldr r1, [sp, #0xC]
	ldr r0, [r6, r0]
	add r1, r1, #3
	bl Sprite_SetAnimCtrlSeq
	mov r0, #0x92
	lsl r0, r0, #2
	ldr r0, [r6, r0]
	mov r1, #0
	bl Sprite_SetAnimationFrame
	add r4, r4, #1
	add r5, #0x28
	cmp r4, #3
	blt _ov77_021E8CB8_branch_2
	ldr r0, [sp, #4]
	add r0, r0, #3
	str r0, [sp, #4]
	ldr r0, [sp]
	add r0, #0x18
	str r0, [sp]
	ldr r0, [sp, #8]
	add r0, r0, #1
	str r0, [sp, #8]
	cmp r0, #5
	blt _ov77_021E8CB8_branch_1
	add sp, #0x14
	pop {r4-r7, pc}

ov77_021E8D34:
	push {r3-r7, lr}
	mov r7, r0
	mov r6, r7
	mov r4, #0
	mov r5, r7
	add r6, #0xA4
_ov77_021E8D34_branch_1:
	mov r1, r5
	add r1, #0xA4
	mov r0, #0
	str r0, [r1]
	mov r0, r5
	add r0, #0xB4
	str r4, [r0]
	mov r0, r5
	add r0, #0xBC
	str r7, [r0]
	ldr r0, _ov77_021E8D34_pool_1
	mov r1, r6
	mov r2, r4
	bl SysTask_CreateOnMainQueue
	mov r1, r5
	add r1, #0xB8
	add r4, r4, #1
	str r0, [r1]
	add r5, #0x1C
	add r6, #0x1C
	cmp r4, #3
	blt _ov77_021E8D34_branch_1
	mov r0, #0xC
	add r7, #0x4E
	strb r0, [r7]
	pop {r3-r7, pc}
	nop
_ov77_021E8D34_pool_1:
	.word ov77_021E8F48

ov77_021E8D7C:
	push {r3-r5, lr}
	mov r5, r0
	mov r4, #0
_ov77_021E8D7C_branch_1:
	mov r0, r5
	add r0, #0xB8
	ldr r0, [r0]
	bl SysTask_Destroy
	add r4, r4, #1
	add r5, #0x1C
	cmp r4, #3
	blt _ov77_021E8D7C_branch_1
	pop {r3-r5, pc}
	.balign 4

ov77_021E8D98:
	mov r2, #0x1C
	mov r3, r1
	mul r3, r2
	add r1, r0, r3
	add r0, r0, r3
	mov r2, #1
	add r1, #0xA4
	str r2, [r1]
	add r0, #0xAE
	strb r2, [r0]
	bx lr
	.balign 4

ov77_021E8DB0:
	push {r3-r7, lr}
	mov r5, r0
	ldr r0, [r5, #0x6C]
	lsl r0, r0, #31
	lsr r0, r0, #31
	beq _ov77_021E8DB0_branch_2
	ldr r7, _ov77_021E8DB0_pool_1
	mov r6, #0
	mov r4, r5
_ov77_021E8DB0_branch_1:
	mov r0, r5
	add r0, #0x3B
	ldrb r0, [r0]
	mov r1, #0x15
	ldrb r0, [r7, r0]
	add r0, r0, #2
	blx _s32_div_f
	mov r0, r4
	add r0, #0xAF
	strb r1, [r0]
	mov r0, r5
	add r0, #0x3B
	ldrb r1, [r0]
	lsl r0, r1, #3
	add r0, r1, r0
	add r0, #0xA
	add r1, r6, r0
	mov r0, r4
	add r0, #0xB0
	add r6, r6, #1
	add r4, #0x1C
	str r1, [r0]
	cmp r6, #3
	blt _ov77_021E8DB0_branch_1
	pop {r3-r7, pc}
_ov77_021E8DB0_branch_2:
	mov r0, r5
	add r0, #0x3B
	ldrb r0, [r0]
	cmp r0, #0
	bne _ov77_021E8DB0_branch_4
	mov r0, r5
	add r0, #0x3C
	ldrb r0, [r0]
	cmp r0, #0
	bne _ov77_021E8DB0_branch_3
	mov r0, #2
	bl ov77_021E7128
	add r0, r0, #5
	bl ov77_021E95A0
	b _ov77_021E8DB0_branch_5
_ov77_021E8DB0_branch_3:
	mov r0, #6
	b _ov77_021E8DB0_branch_5
_ov77_021E8DB0_branch_4:
	bl ov77_021E95A0
_ov77_021E8DB0_branch_5:
	mov r2, #0
_ov77_021E8DB0_branch_6:
	mov r1, r5
	add r1, #0xB0
	add r2, r2, #1
	add r5, #0x1C
	str r0, [r1]
	cmp r2, #3
	blt _ov77_021E8DB0_branch_6
	pop {r3-r7, pc}
	nop
_ov77_021E8DB0_pool_1:
	.word ov77_021EA110

ov77_021E8E38:
	mov r2, #0x1C
	mul r2, r1
	add r0, r0, r2
	mov r3, #2
	add r0, #0xA4
	str r3, [r0]
	bx lr
	.balign 4

ov77_021E8E48:
	push {r3-r7, lr}
	sub sp, #0x28
	str r0, [sp, #8]
	str r1, [sp, #0xC]
	str r2, [sp, #0x10]
	str r3, [sp, #0x14]
	mov r5, #0
	mov r6, #1
_ov77_021E8E48_branch_1:
	mov r0, r6
	bl ov77_021E95A0
	mov r7, r0
	cmp r6, #4
	bne _ov77_021E8E48_branch_4
	ldr r0, [sp, #0xC]
	cmp r0, #0
	beq _ov77_021E8E48_branch_7
	ldr r0, [sp, #0x14]
	lsl r1, r5, #2
	add r0, r0, r1
	str r0, [sp, #0x18]
	ldr r0, [sp, #0xC]
	mov r4, #0
	add r0, r0, #1
	str r0, [sp, #0x20]
_ov77_021E8E48_branch_2:
	ldr r0, [sp, #0x20]
	mov r1, r4
	str r0, [sp]
	mov r0, #0
	str r0, [sp, #4]
	ldr r0, [sp, #8]
	mov r2, r7
	mov r3, #1
	bl ov77_021E93B0
	cmp r0, #0
	beq _ov77_021E8E48_branch_3
	ldr r0, [sp, #0x18]
	mov r1, r5
	stmia r0!, {r4}
	str r0, [sp, #0x18]
	ldr r0, [sp, #0x10]
	lsl r1, r1, #2
	add r5, r5, #1
	str r6, [r0, r1]
_ov77_021E8E48_branch_3:
	add r4, r4, #1
	cmp r4, #2
	ble _ov77_021E8E48_branch_2
	b _ov77_021E8E48_branch_7
_ov77_021E8E48_branch_4:
	ldr r0, [sp, #0x14]
	lsl r1, r5, #2
	add r0, r0, r1
	str r0, [sp, #0x1C]
	ldr r0, [sp, #0xC]
	mov r4, #0
	add r0, r0, #1
	str r0, [sp, #0x24]
_ov77_021E8E48_branch_5:
	ldr r0, [sp, #0x24]
	ldr r3, [sp, #0xC]
	str r0, [sp]
	mov r0, #0
	str r0, [sp, #4]
	ldr r0, [sp, #8]
	mov r1, r4
	mov r2, r7
	add r3, r3, #2
	bl ov77_021E93B0
	cmp r0, #0
	beq _ov77_021E8E48_branch_6
	ldr r0, [sp, #0x1C]
	mov r1, r5
	stmia r0!, {r4}
	str r0, [sp, #0x1C]
	ldr r0, [sp, #0x10]
	lsl r1, r1, #2
	add r5, r5, #1
	str r6, [r0, r1]
_ov77_021E8E48_branch_6:
	add r4, r4, #1
	cmp r4, #5
	blt _ov77_021E8E48_branch_5
_ov77_021E8E48_branch_7:
	add r6, r6, #1
	cmp r6, #6
	ble _ov77_021E8E48_branch_1
	mov r0, r5
	add sp, #0x28
	pop {r3-r7, pc}
	.balign 4

ov77_021E8EF8:
	push {r4, lr}
	mov r4, r0
	mov r2, r1
	mov r1, r4
	add r1, #0x3B
	ldrb r1, [r1]
	add r2, r2, #2
	mov r3, #0
	bl ov77_021E941C
	cmp r0, #0
	beq _ov77_021E8EF8_branch_1
	add r4, #0x3B
	ldrb r0, [r4]
	pop {r4, pc}
_ov77_021E8EF8_branch_1:
	mov r0, #0
	mvn r0, r0
	pop {r4, pc}

ov77_021E8F1C:
	push {r3-r7, lr}
	mov r7, r0
	mov r5, r7
	mov r6, #0
	mov r4, r7
	add r5, #0xA4
_ov77_021E8F1C_branch_1:
	mov r0, r4
	add r0, #0xAE
	ldrb r0, [r0]
	cmp r0, #0
	beq _ov77_021E8F1C_branch_2
	mov r0, r5
	mov r1, r7
	bl ov77_021E91E8
_ov77_021E8F1C_branch_2:
	add r6, r6, #1
	add r4, #0x1C
	add r5, #0x1C
	cmp r6, #3
	blt _ov77_021E8F1C_branch_1
	pop {r3-r7, pc}
	.balign 4

ov77_021E8F48:
	push {r4-r6, lr}
	mov r5, r1
	ldr r4, [r5, #0x18]
	ldr r6, _ov77_021E8F48_pool_1
_ov77_021E8F48_branch_1:
	ldr r2, [r5]
	mov r0, r5
	lsl r2, r2, #2
	ldr r2, [r6, r2]
	mov r1, r4
	blx r2
	cmp r0, #1
	beq _ov77_021E8F48_branch_1
	pop {r4-r6, pc}
	nop
_ov77_021E8F48_pool_1:
	.word ov77_021EA0A8

ov77_021E8F68:
	mov r0, #0
	bx lr

ov77_021E8F6C:
	push {r3, lr}
	mov r2, r0
	mov r0, r1
	ldr r1, [r2, #0x10]
	mov r2, r0
	add r2, #0x4E
	ldrb r2, [r2]
	bl ov77_021E9150
	mov r0, #0
	pop {r3, pc}
	.balign 4

ov77_021E8F84:
	mov r2, #8
	ldrsh r2, [r0, r2]
	cmp r2, #0x15
	blt _ov77_021E8F84_branch_1
	mov r0, #1
	bx lr
_ov77_021E8F84_branch_1:
	ldr r3, [r1, #0x6C]
	lsl r3, r3, #31
	lsr r3, r3, #31
	beq _ov77_021E8F84_branch_2
	ldr r0, [r0, #0x10]
	add r0, r1, r0
	add r0, #0x50
	ldrb r0, [r0]
	cmp r0, #0
	bne _ov77_021E8F84_branch_7
	add r1, #0x4F
	ldrb r1, [r1]
	ldr r0, _ov77_021E8F84_pool_1
	ldrb r0, [r0, r1]
	cmp r2, r0
	ble _ov77_021E8F84_branch_7
	mov r0, #1
	bx lr
_ov77_021E8F84_branch_2:
	mov r3, r1
	add r3, #0x3B
	ldrb r3, [r3]
	cmp r3, #0
	bne _ov77_021E8F84_branch_3
	ldr r3, [r0, #0x10]
	cmp r3, #2
	bne _ov77_021E8F84_branch_3
	mov r0, #0
	bx lr
_ov77_021E8F84_branch_3:
	add r1, #0x3C
	ldrb r3, [r1]
	cmp r3, #0
	bne _ov77_021E8F84_branch_4
	ldr r1, [r0, #0x10]
	cmp r1, #2
	bge _ov77_021E8F84_branch_4
	mov r0, #0
	bx lr
_ov77_021E8F84_branch_4:
	cmp r3, #1
	bne _ov77_021E8F84_branch_5
	cmp r2, #4
	ble _ov77_021E8F84_branch_5
	mov r0, #1
	bx lr
_ov77_021E8F84_branch_5:
	cmp r3, #2
	beq _ov77_021E8F84_branch_6
	mov r0, #0
	bx lr
_ov77_021E8F84_branch_6:
	ldr r0, [r0, #0x10]
	cmp r0, #0
	bne _ov77_021E8F84_branch_7
	cmp r2, #4
	ble _ov77_021E8F84_branch_7
	mov r0, #1
	bx lr
_ov77_021E8F84_branch_7:
	mov r0, #0
	bx lr
_ov77_021E8F84_pool_1:
	.word ov77_021EA10C

ov77_021E9004:
	push {r3-r5, lr}
	mov r4, r1
	mov r5, r0
	ldr r0, [r4, #0x6C]
	ldr r1, [r5, #0x10]
	lsl r0, r0, #31
	lsr r0, r0, #31
	beq _ov77_021E9004_branch_1
	mov r0, r4
	mov r1, r5
	bl ov77_021E9714
	mov r0, r5
	mov r1, r4
	bl ov77_021E8F84
	cmp r0, #0
	beq _ov77_021E9004_branch_6
	mov r0, #8
	ldrsh r0, [r5, r0]
	cmp r0, #0x15
	blt _ov77_021E9004_branch_6
	mov r0, #0
	strh r0, [r5, #8]
	b _ov77_021E9004_branch_6
_ov77_021E9004_branch_1:
	cmp r1, #0
	beq _ov77_021E9004_branch_2
	cmp r1, #1
	beq _ov77_021E9004_branch_3
	cmp r1, #2
	beq _ov77_021E9004_branch_4
	b _ov77_021E9004_branch_5
_ov77_021E9004_branch_2:
	mov r0, r4
	mov r1, r5
	bl ov77_021E95A4
	b _ov77_021E9004_branch_5
_ov77_021E9004_branch_3:
	mov r0, r4
	mov r1, r5
	bl ov77_021E95F0
	b _ov77_021E9004_branch_5
_ov77_021E9004_branch_4:
	mov r0, r4
	mov r1, r5
	bl ov77_021E96B8
_ov77_021E9004_branch_5:
	mov r0, r5
	mov r1, r4
	bl ov77_021E8F84
	cmp r0, #0
	beq _ov77_021E9004_branch_6
	mov r0, #8
	ldrsh r0, [r5, r0]
	cmp r0, #0x15
	blt _ov77_021E9004_branch_6
	mov r0, #0
	strh r0, [r5, #8]
_ov77_021E9004_branch_6:
	mov r0, #3
	str r0, [r5]
	mov r0, #1
	pop {r3-r5, pc}

ov77_021E9080:
	push {r3-r7, lr}
	mov r5, r0
	ldr r0, [r5, #0x10]
	mov r4, r1
	str r0, [sp]
	add r1, #0x5A
	lsl r0, r0, #1
	add r7, r1, r0
	ldrsh r0, [r1, r0]
	mov r1, #0x18
	mov r6, #0
	blx _s32_div_f
	mov r2, r1
	beq _ov77_021E9080_branch_2
	mov r0, r4
	add r0, #0x4E
	ldrb r0, [r0]
	cmp r2, r0
	blt _ov77_021E9080_branch_1
	mov r2, r0
_ov77_021E9080_branch_1:
	ldr r1, [sp]
	mov r0, r4
	bl ov77_021E91AC
	mov r2, r0
	mov r6, #1
	b _ov77_021E9080_branch_3
_ov77_021E9080_branch_2:
	mov r0, #8
	ldrsh r0, [r5, r0]
	cmp r0, #0
	beq _ov77_021E9080_branch_3
	sub r0, r0, #1
	strh r0, [r5, #8]
	mov r0, r4
	add r4, #0x4E
	ldrb r2, [r4]
	ldr r1, [sp]
	bl ov77_021E9150
	mov r0, r6
	ldrsh r0, [r7, r0]
	mov r1, #0x18
	blx _s32_div_f
	mov r2, r1
	mov r6, #1
_ov77_021E9080_branch_3:
	cmp r2, #0
	bne _ov77_021E9080_branch_4
	mov r0, #8
	ldrsh r0, [r5, r0]
	cmp r0, #0
	bne _ov77_021E9080_branch_4
	mov r0, #3
	strh r0, [r5, #6]
	mov r0, #0
	strh r0, [r5, #4]
	mov r0, #4
	str r0, [r5]
	ldr r0, _ov77_021E9080_pool_1
	bl PlaySE
	cmp r6, #0
	bne _ov77_021E9080_branch_4
	mov r0, #1
	pop {r3-r7, pc}
_ov77_021E9080_branch_4:
	mov r0, #0
	pop {r3-r7, pc}
_ov77_021E9080_pool_1:
	.word 0x00000625

ov77_021E910C:
	push {r4-r5}
	ldr r2, [r0, #0x10]
	mov r4, #6
	lsl r3, r2, #1
	ldrsh r2, [r0, r4]
	add r1, #0x60
	strh r2, [r1, r3]
	ldrsh r5, [r0, r4]
	sub r4, r4, #7
	add r2, r0, #6
	mul r4, r5
	strh r4, [r0, #6]
	ldrh r5, [r0, #4]
	add r4, r5, #1
	strh r4, [r0, #4]
	mov r4, #1
	tst r4, r5
	beq _ov77_021E910C_branch_1
	mov r4, #0
	ldrsh r4, [r2, r4]
	sub r4, r4, #1
	strh r4, [r2]
_ov77_021E910C_branch_1:
	mov r2, #6
	ldrsh r2, [r0, r2]
	cmp r2, #0
	bne _ov77_021E910C_branch_2
	mov r2, #0
	str r2, [r0]
	strb r2, [r0, #0xA]
	strh r2, [r1, r3]
_ov77_021E910C_branch_2:
	mov r0, #0
	pop {r4-r5}
	bx lr
	.balign 4

ov77_021E9150:
	push {r3-r7, lr}
	mov r7, r0
	add r0, r7, r1
	add r0, #0x53
	ldrb r0, [r0]
	cmp r0, #0
	beq _ov77_021E9150_branch_1
	lsl r5, r1, #1
	mov r1, r7
	add r1, #0x5A
	ldrsh r0, [r1, r5]
	add r6, r1, r5
	sub r0, r0, r2
	strh r0, [r1, r5]
	ldrsh r1, [r1, r5]
	cmp r1, #0
	bge _ov77_021E9150_branch_2
	mov r0, #0x7E
	lsl r0, r0, #2
	add r0, r1, r0
	strh r0, [r6]
	b _ov77_021E9150_branch_2
_ov77_021E9150_branch_1:
	mov r4, r7
	lsl r5, r1, #1
	add r4, #0x5A
	ldrsh r0, [r4, r5]
	mov r1, #0x7E
	lsl r1, r1, #2
	add r0, r0, r2
	strh r0, [r4, r5]
	ldrsh r0, [r4, r5]
	add r6, r4, r5
	blx _s32_div_f
	strh r1, [r4, r5]
_ov77_021E9150_branch_2:
	mov r0, #0
	ldrsh r0, [r6, r0]
	mov r1, #0x18
	blx _s32_div_f
	mov r1, #0x15
	sub r1, r1, r0
	add r0, r7, r5
	add r0, #0x66
	strh r1, [r0]
	pop {r3-r7, pc}

ov77_021E91AC:
	push {r3-r7, lr}
	mov r7, r0
	mov r5, r1
	mov r1, r7
	add r1, #0x5A
	lsl r0, r5, #1
	add r6, r1, r0
	ldrsh r0, [r1, r0]
	mov r1, #0x18
	mov r4, r2
	blx _s32_div_f
	cmp r1, #0
	beq _ov77_021E91AC_branch_2
	cmp r1, r4
	bge _ov77_021E91AC_branch_1
	mov r4, r1
_ov77_021E91AC_branch_1:
	mov r0, r7
	mov r1, r5
	mov r2, r4
	bl ov77_021E9150
	mov r0, #0
	ldrsh r0, [r6, r0]
	mov r1, #0x18
	blx _s32_div_f
_ov77_021E91AC_branch_2:
	mov r0, r1
	pop {r3-r7, pc}
	.balign 4

ov77_021E91E8:
	push {r3-r7, lr}
	sub sp, #0x18
	ldr r0, [r0, #0x10]
	str r1, [sp]
	str r0, [sp, #8]
	ldr r7, [sp, #8]
	mov r0, #0
	str r0, [sp, #0xC]
	mov r4, r0
	mov r0, r7
	lsl r1, r0, #1
	ldr r0, [sp]
	add r0, r0, r1
	str r0, [sp, #4]
	mov r1, #0x28
	mov r0, r7
	mul r1, r0
	add r1, #0x58
	lsl r0, r1, #16
	asr r0, r0, #16
	str r0, [sp, #0x10]
_ov77_021E91E8_branch_1:
	ldr r1, [sp, #4]
	mov r0, #0x5A
	ldrsh r0, [r1, r0]
	mov r1, #0x78
	add r0, r0, r4
	blx _s32_div_f
	str r1, [sp, #0x14]
	ldr r6, [sp, #0x14]
	ldr r3, [sp, #4]
	mov r2, #0x60
	ldr r0, [sp]
	lsl r1, r7, #2
	add r5, r0, r1
	mov r0, #0x92
	lsl r0, r0, #2
	ldrsh r2, [r3, r2]
	add r6, #0x28
	ldr r0, [r5, r0]
	add r2, r6, r2
	lsl r2, r2, #16
	ldr r1, [sp, #0x10]
	asr r2, r2, #16
	bl Sprite_SetPositionXY
	ldr r0, [sp, #0x14]
	mov r1, #0x18
	blx _s32_div_f
	mov r2, r0
	ldr r0, [sp]
	ldr r1, [sp, #8]
	bl ov77_021E9290
	add r6, r0, #3
	mov r0, #0x92
	lsl r0, r0, #2
	ldr r0, [r5, r0]
	bl Sprite_GetAnimationNumber
	cmp r6, r0
	beq _ov77_021E91E8_branch_2
	mov r0, #0x92
	lsl r0, r0, #2
	ldr r0, [r5, r0]
	mov r1, r6
	bl Sprite_SetAnimCtrlSeq
	mov r0, #0x92
	lsl r0, r0, #2
	ldr r0, [r5, r0]
	mov r1, #0
	bl Sprite_SetAnimationFrame
_ov77_021E91E8_branch_2:
	ldr r0, [sp, #0xC]
	add r7, r7, #3
	add r0, r0, #1
	add r4, #0x18
	str r0, [sp, #0xC]
	cmp r0, #5
	blt _ov77_021E91E8_branch_1
	add sp, #0x18
	pop {r3-r7, pc}

ov77_021E9290:
	push {r3-r5, lr}
	mov r4, r1
	mov r5, r0
	lsl r0, r4, #1
	add r1, r5, r0
	mov r0, #0x66
	ldrsh r0, [r1, r0]
	mov r1, #0x15
	add r0, r2, r0
	blx _s32_div_f
	cmp r1, #0
	bge _ov77_021E9290_branch_1
	add r1, #0x15
_ov77_021E9290_branch_1:
	ldr r0, [r5, #0x6C]
	lsl r0, r0, #31
	lsr r0, r0, #31
	beq _ov77_021E9290_branch_2
	mov r0, #0x54
	mov r2, r4
	mul r2, r0
	ldr r0, _ov77_021E9290_pool_1
	lsl r1, r1, #2
	add r0, r0, r2
	ldr r0, [r1, r0]
	pop {r3-r5, pc}
_ov77_021E9290_branch_2:
	mov r0, #0x54
	mov r2, r4
	mul r2, r0
	ldr r0, _ov77_021E9290_pool_2
	lsl r1, r1, #2
	add r0, r0, r2
	ldr r0, [r1, r0]
	pop {r3-r5, pc}
_ov77_021E9290_pool_1:
	.word ov77_021EA428
_ov77_021E9290_pool_2:
	.word ov77_021EA32C

ov77_021E92DC:
	push {r3-r7, lr}
	mov r6, r1
	mov r5, r0
	lsl r0, r6, #1
	add r1, r5, r0
	mov r0, #0x5A
	ldrsh r0, [r1, r0]
	mov r1, #0x18
	mov r7, r2
	mov r4, #0
	blx _s32_div_f
	cmp r1, #0
	beq _ov77_021E92DC_branch_1
	add r0, r5, r6
	add r0, #0x53
	ldrb r0, [r0]
	cmp r0, #0
	bne _ov77_021E92DC_branch_1
	sub r4, r4, #1
_ov77_021E92DC_branch_1:
	mov r0, r5
	mov r1, r6
	add r2, r7, r4
	bl ov77_021E9290
	pop {r3-r7, pc}

ov77_021E9310:
	push {r3-r7, lr}
	mov r7, r0
	str r1, [sp]
	mov r5, r2
	mov r6, r3
	mov r4, #1
_ov77_021E9310_branch_1:
	sub r4, r4, #1
	add r2, r4, #1
	ldr r1, [sp]
	mov r0, r7
	add r2, r2, r5
	bl ov77_021E92DC
	cmp r0, r6
	bne _ov77_021E9310_branch_1
	neg r0, r4
	pop {r3-r7, pc}
	.balign 4

ov77_021E9334:
	push {r3-r7, lr}
	sub sp, #8
	mov r7, r0
	mov r0, r1
	add r0, r7, r0
	add r0, #0x53
	ldrb r0, [r0]
	mov r4, #0
	mvn r4, r4
	str r1, [sp]
	str r2, [sp, #4]
	cmp r0, #0
	beq _ov77_021E9334_branch_1
	mov r6, #1
	b _ov77_021E9334_branch_2
_ov77_021E9334_branch_1:
	mov r6, r4
_ov77_021E9334_branch_2:
	neg r5, r6
_ov77_021E9334_branch_3:
	add r5, r5, r6
	ldr r1, [sp]
	mov r0, r7
	add r2, r5, #2
	add r4, r4, #1
	bl ov77_021E92DC
	ldr r1, [sp, #4]
	cmp r0, r1
	bne _ov77_021E9334_branch_3
	mov r0, r4
	add sp, #8
	pop {r3-r7, pc}

ov77_021E9370:
	push {r3-r7, lr}
	sub sp, #0x10
	str r3, [sp, #0xC]
	str r0, [sp]
	mov r5, #0
	ldr r0, [sp, #0xC]
	mov r4, r5
	str r1, [sp, #4]
	str r2, [sp, #8]
	ldr r6, [sp, #0x28]
	ldr r7, [sp, #0x2C]
	cmp r0, #0
	ble _ov77_021E9370_branch_3
_ov77_021E9370_branch_1:
	ldr r0, [sp]
	ldr r1, [sp, #4]
	sub r2, r6, r4
	bl ov77_021E92DC
	ldr r1, [sp, #8]
	cmp r0, r1
	bne _ov77_021E9370_branch_2
	lsl r0, r5, #2
	add r1, r4, #1
	add r5, r5, #1
	str r1, [r7, r0]
_ov77_021E9370_branch_2:
	ldr r0, [sp, #0xC]
	add r4, r4, #1
	cmp r4, r0
	blt _ov77_021E9370_branch_1
_ov77_021E9370_branch_3:
	mov r0, r5
	add sp, #0x10
	pop {r3-r7, pc}

ov77_021E93B0:
	push {r3-r7, lr}
	sub sp, #8
	mov r7, r0
	ldr r0, [sp, #0x20]
	mov r4, #0
	str r0, [sp, #0x20]
	ldr r0, [sp, #0x24]
	mov r6, r3
	str r2, [sp]
	str r0, [sp, #0x24]
	str r4, [sp, #4]
	cmp r6, #0
	ble _ov77_021E93B0_branch_5
	mov r0, #6
	ldr r2, _ov77_021E93B0_pool_1
	mul r0, r1
	add r5, r2, r0
_ov77_021E93B0_branch_1:
	ldr r0, [sp, #0x20]
	cmp r4, r0
	bne _ov77_021E93B0_branch_2
	ldrb r3, [r5, #1]
	ldr r2, [sp, #0x24]
	ldrb r1, [r5]
	mov r0, r7
	add r2, r2, r3
	bl ov77_021E92DC
	b _ov77_021E93B0_branch_3
_ov77_021E93B0_branch_2:
	ldrb r1, [r5]
	ldrb r2, [r5, #1]
	mov r0, r7
	bl ov77_021E92DC
_ov77_021E93B0_branch_3:
	ldr r1, [sp]
	cmp r0, r1
	bne _ov77_021E93B0_branch_4
	ldr r0, [sp, #4]
	add r0, r0, #1
	str r0, [sp, #4]
	cmp r0, r6
	bne _ov77_021E93B0_branch_4
	add sp, #8
	mov r0, #1
	pop {r3-r7, pc}
_ov77_021E93B0_branch_4:
	add r4, r4, #1
	add r5, r5, #2
	cmp r4, r6
	blt _ov77_021E93B0_branch_1
_ov77_021E93B0_branch_5:
	mov r0, #0
	add sp, #8
	pop {r3-r7, pc}
	nop
_ov77_021E93B0_pool_1:
	.word ov77_021EA0E8

ov77_021E941C:
	push {r3-r7, lr}
	sub sp, #0x10
	mov r4, #0
	mov r6, r2
	mov r7, r0
	str r3, [sp]
	str r4, [sp, #8]
	cmp r6, #0
	ble _ov77_021E941C_branch_5
	lsl r0, r1, #3
	add r0, r1, r0
	str r0, [sp, #4]
	sub r0, r6, #1
	ldr r5, _ov77_021E941C_pool_1
	str r0, [sp, #0xC]
_ov77_021E941C_branch_1:
	ldr r0, [sp, #0xC]
	cmp r4, r0
	bne _ov77_021E941C_branch_2
	ldrb r3, [r5, #1]
	ldr r2, [sp]
	ldrb r1, [r5]
	mov r0, r7
	add r2, r2, r3
	bl ov77_021E92DC
	b _ov77_021E941C_branch_3
_ov77_021E941C_branch_2:
	ldrb r1, [r5]
	ldrb r2, [r5, #1]
	mov r0, r7
	bl ov77_021E92DC
_ov77_021E941C_branch_3:
	mov r2, r4
	ldr r1, [sp, #4]
	add r2, #0xA
	add r1, r2, r1
	cmp r0, r1
	bne _ov77_021E941C_branch_4
	ldr r0, [sp, #8]
	add r0, r0, #1
	str r0, [sp, #8]
	cmp r0, r6
	bne _ov77_021E941C_branch_4
	add sp, #0x10
	mov r0, #1
	pop {r3-r7, pc}
_ov77_021E941C_branch_4:
	add r4, r4, #1
	add r5, r5, #2
	cmp r4, r6
	blt _ov77_021E941C_branch_1
_ov77_021E941C_branch_5:
	mov r0, #0
	add sp, #0x10
	pop {r3-r7, pc}
_ov77_021E941C_pool_1:
	.word ov77_021EA0A0

ov77_021E9488:
	push {r4-r7, lr}
	sub sp, #0xC
	str r0, [sp]
	ldr r0, [sp, #0x20]
	mov r6, #0
	str r1, [sp, #4]
	mov r7, r2
	str r3, [sp, #8]
	str r0, [sp, #0x20]
	mov r4, r6
	mov r5, r0
_ov77_021E9488_branch_1:
	ldr r2, [sp, #8]
	add r3, r4, #1
	ldr r0, [sp]
	ldr r1, [sp, #4]
	add r2, r3, r2
	bl ov77_021E92DC
	cmp r0, r7
	bne _ov77_021E9488_branch_3
	ldr r0, [sp, #0x20]
	cmp r0, #0
	beq _ov77_021E9488_branch_2
	str r4, [r5]
_ov77_021E9488_branch_2:
	add r5, r5, #4
	add r6, r6, #1
_ov77_021E9488_branch_3:
	add r4, r4, #1
	cmp r4, #3
	blt _ov77_021E9488_branch_1
	mov r0, r6
	add sp, #0xC
	pop {r4-r7, pc}

ov77_021E94C8:
	push {r3-r5, lr}
	sub sp, #8
	ldr r5, [sp, #0x18]
	mov r4, r0
	str r5, [sp]
	mov r5, r4
	lsl r3, r3, #16
	add r5, #0xF8
	lsr r3, r3, #16
	str r5, [sp, #4]
	bl ov77_021E9370
	cmp r0, #0
	bne _ov77_021E94C8_branch_1
	add sp, #8
	mov r0, #0
	pop {r3-r5, pc}
_ov77_021E94C8_branch_1:
	bl ov77_021E7128
	lsl r0, r0, #2
	add r0, r4, r0
	add r0, #0xF8
	ldr r0, [r0]
	add sp, #8
	pop {r3-r5, pc}
	.balign 4

ov77_021E94FC:
	push {r4-r7, lr}
	sub sp, #0x14
	mov r6, #0
	str r0, [sp, #8]
	str r1, [sp, #0xC]
	mov r7, r2
	str r3, [sp, #0x10]
	mov r4, r6
	mov r5, r3
_ov77_021E94FC_branch_1:
	mov r0, #1
	str r0, [sp]
	ldr r0, [sp, #8]
	ldr r2, [sp, #0xC]
	mov r1, r4
	mov r3, #2
	str r7, [sp, #4]
	bl ov77_021E93B0
	cmp r0, #0
	beq _ov77_021E94FC_branch_3
	ldr r0, [sp, #0x10]
	cmp r0, #0
	beq _ov77_021E94FC_branch_2
	str r4, [r5]
_ov77_021E94FC_branch_2:
	add r5, r5, #4
	add r6, r6, #1
_ov77_021E94FC_branch_3:
	add r4, r4, #1
	cmp r4, #5
	blt _ov77_021E94FC_branch_1
	mov r0, r6
	add sp, #0x14
	pop {r4-r7, pc}

ov77_021E953C:
	push {r3-r7, lr}
	sub sp, #8
	mov r4, r1
	mov r7, r0
	mov r6, r2
	cmp r4, #3
	bne _ov77_021E953C_branch_3
	mov r5, #0
_ov77_021E953C_branch_1:
	mov r0, #2
	str r0, [sp]
	mov r0, r7
	mov r1, r5
	mov r2, r4
	mov r3, #1
	str r6, [sp, #4]
	bl ov77_021E93B0
	cmp r0, #0
	beq _ov77_021E953C_branch_2
	add sp, #8
	mov r0, #1
	pop {r3-r7, pc}
_ov77_021E953C_branch_2:
	add r5, r5, #1
	cmp r5, #2
	ble _ov77_021E953C_branch_1
	add sp, #8
	mov r0, #0
	pop {r3-r7, pc}
_ov77_021E953C_branch_3:
	mov r5, #0
_ov77_021E953C_branch_4:
	mov r0, #2
	str r0, [sp]
	mov r0, r7
	mov r1, r5
	mov r2, r4
	mov r3, #3
	str r6, [sp, #4]
	bl ov77_021E93B0
	cmp r0, #0
	beq _ov77_021E953C_branch_5
	add sp, #8
	mov r0, #1
	pop {r3-r7, pc}
_ov77_021E953C_branch_5:
	add r5, r5, #1
	cmp r5, #5
	blt _ov77_021E953C_branch_4
	mov r0, #0
	add sp, #8
	pop {r3-r7, pc}
	.balign 4

ov77_021E95A0:
	sub r0, r0, #1
	bx lr

ov77_021E95A4:
	push {r4, lr}
	mov r4, r1
	mov r1, r0
	add r1, #0x3B
	ldrb r1, [r1]
	cmp r1, #0
	bne _ov77_021E95A4_branch_1
	mov r1, r0
	add r1, #0x3C
	ldrb r1, [r1]
	cmp r1, #0
	beq _ov77_021E95A4_branch_2
	bl ov77_021E9734
	strh r0, [r4, #8]
	pop {r4, pc}
_ov77_021E95A4_branch_1:
	cmp r1, #4
	bne _ov77_021E95A4_branch_2
	ldr r1, [r4, #0xC]
	bl ov77_021E975C
	strh r0, [r4, #8]
	pop {r4, pc}
_ov77_021E95A4_branch_2:
	mov r1, r0
	add r1, #0x3C
	ldrb r1, [r1]
	cmp r1, #0
	ldr r1, [r4, #0xC]
	bne _ov77_021E95A4_branch_3
	bl ov77_021E97A4
	strh r0, [r4, #8]
	pop {r4, pc}
_ov77_021E95A4_branch_3:
	bl ov77_021E9854
	strh r0, [r4, #8]
	pop {r4, pc}
	.balign 4

ov77_021E95F0:
	push {r4, lr}
	mov r4, r1
	mov r1, r0
	add r1, #0x3B
	ldrb r1, [r1]
	cmp r1, #0
	bne _ov77_021E95F0_branch_4
	mov r1, r0
	add r1, #0x3C
	ldrb r1, [r1]
	cmp r1, #0
	beq _ov77_021E95F0_branch_1
	cmp r1, #1
	beq _ov77_021E95F0_branch_2
	cmp r1, #2
	b _ov77_021E95F0_branch_3
_ov77_021E95F0_branch_1:
	ldr r1, [r4, #0xC]
	bl ov77_021E9A40
	strh r0, [r4, #8]
	pop {r4, pc}
_ov77_021E95F0_branch_2:
	bl ov77_021E9A14
	strh r0, [r4, #8]
	pop {r4, pc}
_ov77_021E95F0_branch_3:
	mov r0, #0
	strh r0, [r4, #8]
	pop {r4, pc}
_ov77_021E95F0_branch_4:
	cmp r1, #4
	bne _ov77_021E95F0_branch_5
	bl ov77_021E9A14
	strh r0, [r4, #8]
	pop {r4, pc}
_ov77_021E95F0_branch_5:
	mov r1, r0
	add r1, #0x3C
	ldrb r1, [r1]
	cmp r1, #0
	ldr r1, [r4, #0xC]
	bne _ov77_021E95F0_branch_6
	bl ov77_021E9A40
	strh r0, [r4, #8]
	pop {r4, pc}
_ov77_021E95F0_branch_6:
	bl ov77_021E9AB0
	strh r0, [r4, #8]
	pop {r4, pc}

ov77_021E9650:
	push {r3-r7, lr}
	sub sp, #8
	mov r6, r0
	add r0, #0x3B
	ldrb r0, [r0]
	mov r7, r1
	mov r5, #0
	cmp r0, #0
	bne _ov77_021E9650_branch_1
	add sp, #8
	mov r0, r5
	pop {r3-r7, pc}
_ov77_021E9650_branch_1:
	add r0, sp, #0
	mov r1, r5
	mov r2, #5
	blx MI_CpuFill8
	mov r4, r5
_ov77_021E9650_branch_2:
	mov r2, #8
	ldrsh r2, [r7, r2]
	mov r0, r6
	mov r1, r4
	neg r2, r2
	bl ov77_021E953C
	cmp r0, #0
	beq _ov77_021E9650_branch_3
	add r1, r4, #1
	add r0, sp, #0
	strb r1, [r0, r5]
	add r5, r5, #1
_ov77_021E9650_branch_3:
	add r4, r4, #1
	cmp r4, #5
	ble _ov77_021E9650_branch_2
	cmp r5, #1
	bne _ov77_021E9650_branch_4
	add r0, sp, #0
	add r6, #0x3B
	ldrb r1, [r0]
	ldrb r0, [r6]
	cmp r1, r0
	beq _ov77_021E9650_branch_5
	add sp, #8
	mov r0, #1
	pop {r3-r7, pc}
_ov77_021E9650_branch_4:
	ble _ov77_021E9650_branch_5
	add sp, #8
	mov r0, #1
	pop {r3-r7, pc}
_ov77_021E9650_branch_5:
	mov r0, #0
	add sp, #8
	pop {r3-r7, pc}

ov77_021E96B8:
	push {r3-r5, lr}
	mov r5, r0
	mov r4, r1
	mov r1, r5
	add r1, #0x3B
	ldrb r1, [r1]
	cmp r1, #0
	beq _ov77_021E96B8_branch_1
	cmp r1, #4
	bne _ov77_021E96B8_branch_2
_ov77_021E96B8_branch_1:
	mov r0, r5
	bl ov77_021E9BE4
	strh r0, [r4, #8]
	b _ov77_021E96B8_branch_5
_ov77_021E96B8_branch_2:
	cmp r1, #6
	beq _ov77_021E96B8_branch_3
	cmp r1, #5
	beq _ov77_021E96B8_branch_3
	mov r1, r5
	add r1, #0x3C
	ldrb r1, [r1]
	cmp r1, #0
	beq _ov77_021E96B8_branch_4
_ov77_021E96B8_branch_3:
	ldr r1, [r4, #0xC]
	mov r0, r5
	bl ov77_021E9C30
	strh r0, [r4, #8]
	b _ov77_021E96B8_branch_5
_ov77_021E96B8_branch_4:
	ldr r1, [r4, #0xC]
	bl ov77_021E9C14
	strh r0, [r4, #8]
_ov77_021E96B8_branch_5:
	mov r0, r5
	mov r1, r4
	bl ov77_021E9650
	cmp r0, #0
	beq _ov77_021E96B8_branch_6
	mov r0, r5
	bl ov77_021E9BE4
	strh r0, [r4, #8]
_ov77_021E96B8_branch_6:
	pop {r3-r5, pc}
	.balign 4

ov77_021E9714:
	push {r4, lr}
	mov r4, r1
	ldr r2, [r4, #0x10]
	add r2, r0, r2
	add r2, #0x50
	ldrb r2, [r2]
	cmp r2, #0
	beq _ov77_021E9714_branch_1
	bl ov77_021E9D08
	strh r0, [r4, #8]
	pop {r4, pc}
_ov77_021E9714_branch_1:
	bl ov77_021E9D18
	strh r0, [r4, #8]
	pop {r4, pc}

ov77_021E9734:
	push {r3-r7, lr}
	sub sp, #0x10
	mov r5, r0
	mov r4, #1
	add r6, sp, #4
	mov r7, #0
_ov77_021E9734_branch_1:
	sub r4, r4, #1
	mov r0, r5
	mov r1, r7
	mov r2, #3
	mov r3, r4
	str r6, [sp]
	bl ov77_021E9488
	cmp r0, #0
	bne _ov77_021E9734_branch_1
	neg r0, r4
	add sp, #0x10
	pop {r3-r7, pc}
	.balign 4

ov77_021E975C:
	push {r3-r5, lr}
	sub sp, #8
	mov r4, r1
	mov r1, #0
	mov r2, r4
	add r3, sp, #0
	mov r5, r0
	bl ov77_021E9994
	cmp r0, #0
	beq _ov77_021E975C_branch_1
	add sp, #8
	mov r0, #0
	pop {r3-r5, pc}
_ov77_021E975C_branch_1:
	mov r0, r5
	add r0, #0x3C
	ldrb r0, [r0]
	cmp r0, #0
	bne _ov77_021E975C_branch_2
	mov r0, #3
	bl ov77_021E7128
	lsl r1, r0, #1
	add r0, sp, #0
	add sp, #8
	ldrh r0, [r0, r1]
	pop {r3-r5, pc}
_ov77_021E975C_branch_2:
	mov r0, r5
	mov r1, #0
	mov r2, r4
	mov r3, #4
	bl ov77_021E99D0
	add sp, #8
	pop {r3-r5, pc}
	.balign 4

ov77_021E97A4:
	push {r3-r7, lr}
	sub sp, #0x28
	mov r6, r0
	mov r7, r1
	mov r5, #1
	mov r4, #0
_ov77_021E97A4_branch_1:
	sub r5, r5, #1
	add r0, sp, #0x1C
	str r0, [sp]
	mov r0, r6
	mov r1, #0
	mov r2, r7
	mov r3, r5
	bl ov77_021E9488
	str r0, [sp, #8]
	cmp r0, #0
	beq _ov77_021E97A4_branch_2
	mov r0, #0
	str r0, [sp]
	mov r0, r6
	mov r1, #0
	mov r2, #3
	mov r3, r5
	bl ov77_021E9488
	cmp r0, #0
	bne _ov77_021E97A4_branch_2
	mov r4, #1
_ov77_021E97A4_branch_2:
	cmp r4, #0
	beq _ov77_021E97A4_branch_1
	cmp r5, #0
	bne _ov77_021E97A4_branch_3
	add sp, #0x28
	mov r0, #0
	pop {r3-r7, pc}
_ov77_021E97A4_branch_3:
	ldr r0, [sp, #8]
	add r1, sp, #0x1C
	sub r0, r0, #1
	lsl r0, r0, #2
	ldr r1, [r1, r0]
	str r0, [sp, #0xC]
	cmp r1, #2
	bne _ov77_021E97A4_branch_4
	add sp, #0x28
	neg r0, r5
	pop {r3-r7, pc}
_ov77_021E97A4_branch_4:
	mov r0, #3
	mov r7, #1
	sub r0, r0, r1
	mov r4, r7
	str r5, [sp, #0x10]
	cmp r0, #1
	ble _ov77_021E97A4_branch_7
_ov77_021E97A4_branch_5:
	sub r0, r5, r4
	str r0, [sp, #4]
	mov r0, #0
	str r0, [sp]
	ldr r3, [sp, #4]
	mov r0, r6
	mov r1, #0
	mov r2, #3
	bl ov77_021E9488
	cmp r0, #0
	bne _ov77_021E97A4_branch_6
	ldr r1, [sp, #4]
	lsl r2, r7, #2
	add r0, sp, #0x10
	add r7, r7, #1
	str r1, [r0, r2]
_ov77_021E97A4_branch_6:
	ldr r0, [sp, #0xC]
	add r1, sp, #0x1C
	ldr r1, [r1, r0]
	mov r0, #3
	add r4, r4, #1
	sub r0, r0, r1
	cmp r4, r0
	blt _ov77_021E97A4_branch_5
_ov77_021E97A4_branch_7:
	mov r0, r7
	bl ov77_021E7128
	lsl r1, r0, #2
	add r0, sp, #0x10
	ldr r0, [r0, r1]
	neg r0, r0
	add sp, #0x28
	pop {r3-r7, pc}

ov77_021E9854:
	push {r3-r7, lr}
	sub sp, #0x30
	str r1, [sp, #0x10]
	mov r1, #0
	str r1, [sp, #0xC]
	add r1, sp, #0x24
	str r1, [sp]
	ldr r1, [sp, #0xC]
	ldr r2, [sp, #0x10]
	mov r3, r1
	mov r4, r0
	bl ov77_021E9488
	mov r5, r0
	beq _ov77_021E9854_branch_4
	mov r1, #0
	mov r0, r4
	mov r2, #3
	mov r3, r1
	str r1, [sp]
	bl ov77_021E9488
	cmp r0, #0
	bne _ov77_021E9854_branch_1
	add sp, #0x30
	mov r0, #0
	pop {r3-r7, pc}
_ov77_021E9854_branch_1:
	mov r2, #0
	cmp r5, #0
	ble _ov77_021E9854_branch_4
	add r3, sp, #0x24
	add r7, sp, #0x14
_ov77_021E9854_branch_2:
	ldr r0, [r3]
	cmp r0, #2
	bge _ov77_021E9854_branch_3
	neg r1, r0
	ldr r0, [sp, #0xC]
	ldr r6, [sp, #0xC]
	lsl r0, r0, #2
	add r6, r6, #1
	str r6, [sp, #0xC]
	str r1, [r7, r0]
_ov77_021E9854_branch_3:
	add r2, r2, #1
	add r3, r3, #4
	cmp r2, r5
	blt _ov77_021E9854_branch_2
_ov77_021E9854_branch_4:
	ldr r0, [sp, #0xC]
	mov r1, #0
	add r2, sp, #0x14
	lsl r0, r0, #2
	add r0, r2, r0
	str r1, [sp]
	str r0, [sp, #4]
	ldr r2, [sp, #0x10]
	mov r0, r4
	mov r3, #4
	bl ov77_021E9370
	ldr r1, [sp, #0xC]
	mov r7, #0
	add r0, r1, r0
	str r0, [sp, #0xC]
	str r7, [sp, #8]
	cmp r0, #0
	ble _ov77_021E9854_branch_12
	add r6, sp, #0x14
_ov77_021E9854_branch_5:
	ldr r3, [r6]
	cmp r3, #1
	bge _ov77_021E9854_branch_8
	ldr r0, _ov77_021E9854_pool_1
	lsl r1, r3, #2
	add r0, r0, r1
	ldr r0, [r0, #4]
	mov r5, #0
	cmp r0, #0
	ble _ov77_021E9854_branch_11
_ov77_021E9854_branch_6:
	mov r0, #0
	add r3, r5, #1
	str r0, [sp]
	mov r0, r4
	mov r1, #0
	mov r2, #3
	neg r3, r3
	bl ov77_021E9488
	cmp r0, #0
	bne _ov77_021E9854_branch_7
	lsl r0, r7, #2
	add r0, r4, r0
	add r1, r5, #1
	add r0, #0xF8
	add r7, r7, #1
	str r1, [r0]
_ov77_021E9854_branch_7:
	ldr r0, [r6]
	add r5, r5, #1
	lsl r1, r0, #2
	ldr r0, _ov77_021E9854_pool_1
	add r0, r0, r1
	ldr r0, [r0, #4]
	cmp r5, r0
	blt _ov77_021E9854_branch_6
	b _ov77_021E9854_branch_11
_ov77_021E9854_branch_8:
	ldr r0, _ov77_021E9854_pool_1
	lsl r1, r3, #2
	add r0, r0, r1
	ldr r0, [r0, #4]
	mov r5, #0
	cmp r0, #0
	ble _ov77_021E9854_branch_11
_ov77_021E9854_branch_9:
	mov r0, #0
	add r3, r5, r3
	str r0, [sp]
	mov r0, r4
	mov r1, #0
	mov r2, #3
	neg r3, r3
	bl ov77_021E9488
	cmp r0, #0
	bne _ov77_021E9854_branch_10
	ldr r0, [r6]
	add r1, r5, r0
	lsl r0, r7, #2
	add r0, r4, r0
	add r0, #0xF8
	add r7, r7, #1
	str r1, [r0]
_ov77_021E9854_branch_10:
	ldr r3, [r6]
	ldr r0, _ov77_021E9854_pool_1
	lsl r1, r3, #2
	add r0, r0, r1
	ldr r0, [r0, #4]
	add r5, r5, #1
	cmp r5, r0
	blt _ov77_021E9854_branch_9
_ov77_021E9854_branch_11:
	ldr r0, [sp, #8]
	add r6, r6, #4
	add r1, r0, #1
	ldr r0, [sp, #0xC]
	str r1, [sp, #8]
	cmp r1, r0
	blt _ov77_021E9854_branch_5
_ov77_021E9854_branch_12:
	cmp r7, #0
	bne _ov77_021E9854_branch_13
	mov r0, r4
	bl ov77_021E9734
	add sp, #0x30
	pop {r3-r7, pc}
_ov77_021E9854_branch_13:
	mov r0, r7
	bl ov77_021E7128
	lsl r0, r0, #2
	add r0, r4, r0
	add r0, #0xF8
	ldr r0, [r0]
	add sp, #0x30
	pop {r3-r7, pc}
_ov77_021E9854_pool_1:
	.word ov77_021EA0D0

ov77_021E9994:
	push {r4-r7, lr}
	sub sp, #0xC
	mov r4, #0
	mov r6, r0
	mov r7, r1
	str r2, [sp]
	str r3, [sp, #4]
	str r4, [sp, #8]
	mov r5, r3
_ov77_021E9994_branch_1:
	ldr r3, [sp]
	mov r0, r6
	mov r1, r7
	mov r2, r4
	bl ov77_021E9310
	cmp r0, #0
	bne _ov77_021E9994_branch_2
	add r1, r4, #1
	str r1, [sp, #8]
_ov77_021E9994_branch_2:
	ldr r1, [sp, #4]
	cmp r1, #0
	beq _ov77_021E9994_branch_3
	strh r0, [r5]
_ov77_021E9994_branch_3:
	add r4, r4, #1
	add r5, r5, #2
	cmp r4, #3
	blt _ov77_021E9994_branch_1
	ldr r0, [sp, #8]
	add sp, #0xC
	pop {r4-r7, pc}

ov77_021E99D0:
	push {r3-r5, lr}
	sub sp, #8
	mov r5, #0
	lsl r3, r3, #16
	mov r4, r0
	str r5, [sp]
	mov r5, r4
	add r5, #0xF8
	lsr r3, r3, #16
	str r5, [sp, #4]
	bl ov77_021E9370
	cmp r0, #0
	bne _ov77_021E99D0_branch_1
	add sp, #8
	mov r0, #0
	pop {r3-r5, pc}
_ov77_021E99D0_branch_1:
	bl ov77_021E7128
	lsl r0, r0, #2
	add r0, r4, r0
	add r0, #0xF8
	ldr r4, [r0]
	ldr r0, _ov77_021E99D0_pool_1
	lsl r1, r4, #2
	ldr r0, [r0, r1]
	bl ov77_021E7128
	add r0, r4, r0
	add sp, #8
	pop {r3-r5, pc}
	nop
_ov77_021E99D0_pool_1:
	.word ov77_021EA0BC

ov77_021E9A14:
	push {r3-r7, lr}
	mov r5, r0
	mov r4, #1
	mov r7, #0
_ov77_021E9A14_branch_1:
	sub r4, r4, #1
	mov r0, r5
	mov r1, #5
	mov r2, r4
	mov r3, r7
	bl ov77_021E94FC
	add r6, r7, r0
	mov r0, r5
	mov r1, #4
	mov r2, r4
	mov r3, #0
	bl ov77_021E94FC
	add r0, r6, r0
	bne _ov77_021E9A14_branch_1
	neg r0, r4
	pop {r3-r7, pc}

ov77_021E9A40:
	push {r3-r7, lr}
	sub sp, #8
	mov r6, r0
	mov r7, r1
	mov r1, r6
	add r1, #0xF8
	str r1, [sp]
	mov r1, #0
	mov r2, r7
	mov r3, r1
	mov r4, #1
	bl ov77_021E9488
	cmp r0, #0
	bne _ov77_021E9A40_branch_1
	bl GF_AssertFail
	add sp, #8
	mov r0, #0
	pop {r3-r7, pc}
_ov77_021E9A40_branch_1:
	bl ov77_021E7128
	lsl r0, r0, #2
	add r0, r6, r0
	add r0, #0xF8
	ldr r0, [r0]
	lsl r0, r0, #16
	lsr r5, r0, #16
	mov r0, #2
	bl ov77_021E7128
	cmp r0, #0
	beq _ov77_021E9A40_branch_3
	cmp r5, #0
	bne _ov77_021E9A40_branch_2
	mov r5, #3
	b _ov77_021E9A40_branch_3
_ov77_021E9A40_branch_2:
	cmp r5, #2
	bne _ov77_021E9A40_branch_3
	mov r5, #4
_ov77_021E9A40_branch_3:
	mov r0, #1
	str r0, [sp]
	sub r4, r4, #1
	mov r0, r6
	mov r1, r5
	mov r2, r7
	mov r3, #2
	str r4, [sp, #4]
	bl ov77_021E93B0
	cmp r0, #0
	beq _ov77_021E9A40_branch_3
	neg r0, r4
	add sp, #8
	pop {r3-r7, pc}
	.balign 4

ov77_021E9AB0:
	push {r4-r7, lr}
	sub sp, #0x2C
	mov r6, r1
	add r1, sp, #0x20
	str r1, [sp]
	mov r1, #0
	mov r2, r6
	mov r3, r1
	mov r5, r0
	bl ov77_021E9488
	str r0, [sp, #4]
	cmp r0, #0
	bne _ov77_021E9AB0_branch_2
	mov r0, r5
	add r0, #0x3C
	ldrb r0, [r0]
	cmp r0, #1
	bne _ov77_021E9AB0_branch_1
	mov r0, r5
	bl ov77_021E9A14
	add sp, #0x2C
	pop {r4-r7, pc}
_ov77_021E9AB0_branch_1:
	add sp, #0x2C
	mov r0, #0
	pop {r4-r7, pc}
_ov77_021E9AB0_branch_2:
	mov r2, #0
	mov r0, r5
	mov r1, r6
	mov r3, r2
	bl ov77_021E94FC
	cmp r0, #0
	beq _ov77_021E9AB0_branch_3
	add sp, #0x2C
	mov r0, #0
	pop {r4-r7, pc}
_ov77_021E9AB0_branch_3:
	ldr r0, [sp, #4]
	mov r4, #0
	str r4, [sp, #8]
	cmp r0, #0
	ble _ov77_021E9AB0_branch_11
	add r7, sp, #0x20
_ov77_021E9AB0_branch_4:
	ldr r0, [r7]
	cmp r0, #0
	beq _ov77_021E9AB0_branch_5
	cmp r0, #1
	beq _ov77_021E9AB0_branch_7
	cmp r0, #2
	beq _ov77_021E9AB0_branch_8
	b _ov77_021E9AB0_branch_10
_ov77_021E9AB0_branch_5:
	mov r0, #0
	str r0, [sp]
	mov r0, r5
	mov r1, #1
	mov r2, r6
	mov r3, #4
	bl ov77_021E94C8
	cmp r0, #0
	beq _ov77_021E9AB0_branch_6
	lsl r2, r4, #2
	add r1, sp, #0xC
	add r4, r4, #1
	str r0, [r1, r2]
_ov77_021E9AB0_branch_6:
	mov r0, #1
	str r0, [sp]
	mov r0, r5
	mov r1, #1
	mov r2, r6
	mov r3, #4
	bl ov77_021E94C8
	cmp r0, #0
	beq _ov77_021E9AB0_branch_10
	lsl r2, r4, #2
	add r1, sp, #0xC
	add r4, r4, #1
	str r0, [r1, r2]
	b _ov77_021E9AB0_branch_10
_ov77_021E9AB0_branch_7:
	mov r0, #1
	str r0, [sp]
	mov r0, r5
	mov r1, #1
	mov r2, r6
	mov r3, #4
	bl ov77_021E94C8
	cmp r0, #0
	beq _ov77_021E9AB0_branch_10
	lsl r2, r4, #2
	add r1, sp, #0xC
	add r4, r4, #1
	str r0, [r1, r2]
	b _ov77_021E9AB0_branch_10
_ov77_021E9AB0_branch_8:
	mov r0, #1
	str r0, [sp]
	mov r0, r5
	mov r1, #1
	mov r2, r6
	mov r3, #4
	bl ov77_021E94C8
	cmp r0, #0
	beq _ov77_021E9AB0_branch_9
	lsl r2, r4, #2
	add r1, sp, #0xC
	add r4, r4, #1
	str r0, [r1, r2]
_ov77_021E9AB0_branch_9:
	mov r0, #2
	str r0, [sp]
	mov r0, r5
	mov r1, #1
	mov r2, r6
	mov r3, #4
	bl ov77_021E94C8
	cmp r0, #0
	beq _ov77_021E9AB0_branch_10
	lsl r2, r4, #2
	add r1, sp, #0xC
	add r4, r4, #1
	str r0, [r1, r2]
_ov77_021E9AB0_branch_10:
	ldr r0, [sp, #8]
	add r7, r7, #4
	add r1, r0, #1
	ldr r0, [sp, #4]
	str r1, [sp, #8]
	cmp r1, r0
	blt _ov77_021E9AB0_branch_4
_ov77_021E9AB0_branch_11:
	cmp r4, #0
	bne _ov77_021E9AB0_branch_13
	mov r0, r5
	add r0, #0x3C
	ldrb r0, [r0]
	cmp r0, #1
	bne _ov77_021E9AB0_branch_12
	mov r0, r5
	bl ov77_021E9A14
	add sp, #0x2C
	pop {r4-r7, pc}
_ov77_021E9AB0_branch_12:
	add sp, #0x2C
	mov r0, #0
	pop {r4-r7, pc}
_ov77_021E9AB0_branch_13:
	mov r0, r4
	bl ov77_021E7128
	lsl r1, r0, #2
	add r0, sp, #0xC
	ldr r0, [r0, r1]
	add sp, #0x2C
	pop {r4-r7, pc}

ov77_021E9BE4:
	push {r3-r7, lr}
	mov r6, r0
	mov r5, #1
_ov77_021E9BE4_branch_1:
	mov r7, #0
	sub r5, r5, #1
	mov r4, r7
_ov77_021E9BE4_branch_2:
	cmp r4, #3
	beq _ov77_021E9BE4_branch_3
	mov r0, r6
	mov r1, r4
	mov r2, r5
	bl ov77_021E953C
	cmp r0, #0
	beq _ov77_021E9BE4_branch_3
	mov r7, #1
_ov77_021E9BE4_branch_3:
	add r4, r4, #1
	cmp r4, #5
	ble _ov77_021E9BE4_branch_2
	cmp r7, #0
	bne _ov77_021E9BE4_branch_1
	neg r0, r5
	pop {r3-r7, pc}
	.balign 4

ov77_021E9C14:
	push {r4-r6, lr}
	mov r5, r0
	mov r6, r1
	mov r4, #1
_ov77_021E9C14_branch_1:
	sub r4, r4, #1
	mov r0, r5
	mov r1, r6
	mov r2, r4
	bl ov77_021E953C
	cmp r0, #0
	beq _ov77_021E9C14_branch_1
	neg r0, r4
	pop {r4-r6, pc}

ov77_021E9C30:
	push {r4-r7, lr}
	sub sp, #0x34
	mov r2, #0
	add r3, sp, #0x20
	mov r5, r0
	mov r6, r1
	bl ov77_021E94FC
	str r0, [sp, #4]
	cmp r0, #0
	bne _ov77_021E9C30_branch_1
	add sp, #0x34
	mov r0, #0
	pop {r4-r7, pc}
_ov77_021E9C30_branch_1:
	mov r0, r5
	mov r1, r6
	mov r2, #0
	bl ov77_021E953C
	cmp r0, #0
	beq _ov77_021E9C30_branch_2
	add sp, #0x34
	mov r0, #0
	pop {r4-r7, pc}
_ov77_021E9C30_branch_2:
	ldr r0, [sp, #4]
	mov r4, #0
	mov r7, r4
	cmp r0, #0
	ble _ov77_021E9C30_branch_5
	lsl r0, r0, #2
	str r0, [sp, #8]
_ov77_021E9C30_branch_3:
	ldr r0, [sp, #8]
	add r1, sp, #0x20
	ldr r0, [r1, r0]
	cmp r0, #4
	bhi _ov77_021E9C30_branch_4
	add r0, r0, r0
	add r0, pc
	ldrh r0, [r0, #6]
	lsl r0, r0, #16
	asr r0, r0, #16
	add pc, r0
_ov77_021E9C30_table_1:
	.short _ov77_021E9C30_case_1 - _ov77_021E9C30_table_1 - 2
	.short _ov77_021E9C30_case_2 - _ov77_021E9C30_table_1 - 2
	.short _ov77_021E9C30_case_3 - _ov77_021E9C30_table_1 - 2
	.short _ov77_021E9C30_case_1 - _ov77_021E9C30_table_1 - 2
	.short _ov77_021E9C30_case_3 - _ov77_021E9C30_table_1 - 2
_ov77_021E9C30_case_1:
	mov r0, #0
	str r0, [sp]
	mov r0, r5
	mov r1, #2
	mov r2, r6
	mov r3, #4
	bl ov77_021E94C8
	mov r2, r0
	beq _ov77_021E9C30_branch_4
	lsl r1, r4, #2
	add r0, sp, #0xC
	add r4, r4, #1
	str r2, [r0, r1]
	b _ov77_021E9C30_branch_4
_ov77_021E9C30_case_2:
	mov r0, #1
	str r0, [sp]
	mov r0, r5
	mov r1, #2
	mov r2, r6
	mov r3, #4
	bl ov77_021E94C8
	mov r2, r0
	beq _ov77_021E9C30_branch_4
	lsl r1, r4, #2
	add r0, sp, #0xC
	add r4, r4, #1
	str r2, [r0, r1]
	b _ov77_021E9C30_branch_4
_ov77_021E9C30_case_3:
	mov r0, #2
	str r0, [sp]
	mov r0, r5
	mov r1, #2
	mov r2, r6
	mov r3, #4
	bl ov77_021E94C8
	mov r2, r0
	beq _ov77_021E9C30_branch_4
	lsl r1, r4, #2
	add r0, sp, #0xC
	add r4, r4, #1
	str r2, [r0, r1]
_ov77_021E9C30_branch_4:
	ldr r0, [sp, #4]
	add r7, r7, #1
	cmp r7, r0
	blt _ov77_021E9C30_branch_3
_ov77_021E9C30_branch_5:
	cmp r4, #0
	bne _ov77_021E9C30_branch_6
	add sp, #0x34
	mov r0, #0
	pop {r4-r7, pc}
_ov77_021E9C30_branch_6:
	mov r0, r4
	bl ov77_021E7128
	lsl r1, r0, #2
	add r0, sp, #0xC
	ldr r0, [r0, r1]
	add sp, #0x34
	pop {r4-r7, pc}

ov77_021E9D08:
	ldr r3, _ov77_021E9D08_pool_1
	mov r2, r1
	ldr r1, [r2, #0x10]
	ldr r2, [r2, #0xC]
	bx r3
	nop
_ov77_021E9D08_pool_1:
	.word ov77_021E9334

ov77_021E9D18:
	push {r3-r7, lr}
	mov r4, r1
	ldr r1, [r4, #0x10]
	ldr r2, [r4, #0xC]
	mov r5, r0
	bl ov77_021E9334
	mov r1, r5
	add r1, #0x4F
	ldrb r2, [r1]
	ldr r1, _ov77_021E9D18_pool_1
	ldrb r1, [r1, r2]
	cmp r0, r1
	ble _ov77_021E9D18_branch_4
	ldr r0, [r4, #0x10]
	cmp r0, #2
	beq _ov77_021E9D18_branch_1
	mov r0, #0
	pop {r3-r7, pc}
_ov77_021E9D18_branch_1:
	mov r4, #0
	mov r6, #3
	mov r7, r4
_ov77_021E9D18_branch_2:
	mov r0, r5
	add r0, #0x3B
	ldrb r0, [r0]
	cmp r0, r4
	beq _ov77_021E9D18_branch_3
	mov r0, r5
	mov r1, r4
	mov r2, r6
	mov r3, r7
	bl ov77_021E941C
	cmp r0, #0
	beq _ov77_021E9D18_branch_3
	mov r0, #2
	bl ov77_021E7128
	add r0, r0, #1
	pop {r3-r7, pc}
_ov77_021E9D18_branch_3:
	add r4, r4, #1
	cmp r4, #3
	blt _ov77_021E9D18_branch_2
	mov r0, #0
_ov77_021E9D18_branch_4:
	pop {r3-r7, pc}
	nop
_ov77_021E9D18_pool_1:
	.word ov77_021EA10C

Coins_SetValue:
	push {r3-r5, lr}
	mov r5, r0
	ldr r0, _Coins_SetValue_pool_1
	mov r4, r1
	cmp r4, r0
	bls _Coins_SetValue_branch_1
	bl GF_AssertFail
_Coins_SetValue_branch_1:
	strh r4, [r5]
	pop {r3-r5, pc}
_Coins_SetValue_pool_1:
	.word 0x0000C350

Slot_GetGameCornerHardness:
	ldr r0, _Slot_GetGameCornerHardness_pool_1
	ldr r0, [r0]
	bx lr
	.balign 4
_Slot_GetGameCornerHardness_pool_1:
	.word gSlotMachineLuck

	.global Slot_GameCornerInit
Slot_GameCornerInit:
	push {r4-r6, lr}
	mov r6, r1
	ldr r1, [r6]
	mov r5, r0
	cmp r1, #0
	bne _Slot_GameCornerInit_branch_1
	ldr r1, _Slot_GameCornerInit_pool_1
	ldr r1, [r1]
	cmp r1, #0
	bne _Slot_GameCornerInit_branch_1
	bl OverlayManager_GetArgs
	mov r4, r0
	ldr r0, _Slot_GameCornerInit_pool_2
	mov r1, #0
	mov r2, #0x1C
	blx MI_CpuFill8
	ldr r0, [r4, #0x10]
	bl Slot_GetGameCornerHardness
	ldr r1, _Slot_GameCornerInit_pool_1
	str r0, [r1, #8]
	ldr r0, [r4, #0x10]
	str r0, [r1, #0x18]
	ldr r0, [r4, #8]
	str r0, [r1, #0x1C]
	ldr r0, _Slot_GameCornerInit_pool_2
	str r4, [r1]
	str r0, [r5, #0x18]
_Slot_GameCornerInit_branch_1:
	mov r0, r5
	mov r1, r6
	bl ov77_021E4E40
	pop {r4-r6, pc}
	nop
_Slot_GameCornerInit_pool_1:
	.word sLaunchArgs
_Slot_GameCornerInit_pool_2:
	.word sSlotArgs

	.global Slot_GameCornerMain
Slot_GameCornerMain:
	ldr r3, _Slot_GameCornerMain_pool_1
	bx r3
_Slot_GameCornerMain_pool_1:
	.word ov77_021E4EA8

	.global Slot_GameCornerExit
Slot_GameCornerExit:
	push {r4, lr}
	mov r4, r0
	bl ov77_021E4F04
	cmp r0, #0
	bne _Slot_GameCornerExit_branch_1
	mov r0, #0
	pop {r4, pc}
_Slot_GameCornerExit_branch_1:
	ldr r0, _Slot_GameCornerExit_pool_1
	ldr r1, [r0]
	str r1, [r4, #0x18]
	mov r1, #0
	str r1, [r0]
	mov r0, #1
	pop {r4, pc}
	nop
_Slot_GameCornerExit_pool_1:
	.word sLaunchArgs

	.data
ov77_021E9D78:
	.short 0x0046, 0x0047, 0x0045, 0x0044, 0xFFFF, 0xFFFF, 0x0059
	.balign 4

ov77_021E9D88:
	.word 0x00000001, 0x00000000, 0x00000000, 0x00000000

ov77_021E9D98:
	.word 0x00000002, 0x00010000, 0x00004000, 0x00000010
	.word 0x00000010

ov77_021E9DAC:
	.word 0x00000000, 0x00000000, 0x00000800, 0x00000000
	.word 0x041F0001, 0x00000000, 0x00000000

ov77_021E9DC8:
	.word 0x00000000, 0x00000000, 0x00000800, 0x00000000
	.word 0x001E0001, 0x00000100, 0x00000000

ov77_021E9DE4:
	.word 0x00000000, 0x00000000, 0x00000800, 0x00000000
	.word 0x001D0001, 0x00000200, 0x00000000

ov77_021E9E00:
	.word 0x00000000, 0x00000000, 0x00000800, 0x00000000
	.word 0x001D0001, 0x00000200, 0x00000000

ov77_021E9E1C:
	.word 0x00000000, 0x00000000, 0x00000800, 0x00000000
	.word 0x001E0001, 0x00000100, 0x00000000

ov77_021E9E38:
	.word 0x00000000, 0x00000000, 0x00000800, 0x00000000
	.word 0x001F0001, 0x00000000, 0x00000000

ov77_021E9E54:
	.word 0x00000000, 0x00000000, 0x00000800, 0x00000000
	.word 0x041C0001, 0x00000300, 0x00000000

ov77_021E9E70:
	.word 0x00000000, 0x00000080, 0x00000000, 0x00000020
	.word 0x00000000, 0x00000080, 0x00000000, 0x00000020

ov77_021E9E90:
	.word 0x00000001, 0x00000000, 0x00000004, 0x00000000
	.word 0x00000010, 0x00000000, 0x00000100, 0x00000000
	.word 0x00000000, 0x00000000

ov77_021E9EB8:
	.word 0x1B010204, 0x005B0D04, 0x1C000205, 0x03C80B02
	.word 0x06160205, 0x03BC0B02, 0x06160A05, 0x03B00B02
	.word 0x06161205, 0x03A40B02

ov77_021E9EE0:
	.word 0x00000001, 0x00280058, 0x00080000, 0x00000000
	.word 0x00000000, 0x00000002, 0x00000001, 0x00000000
	.word 0x00000000, 0x00000000

ov77_021E9F08:
	.word 0x00000001, 0x00B800E8, 0x00000000, 0x00000001
	.word 0x00000000, 0x00000002, 0x00000001, 0x00000000
	.word 0x00000000, 0x00000000, 0x00000000, 0x00740050
	.word 0x00010000, 0x00000002, 0x00000000, 0x00000001
	.word 0x00000001, 0x00000000, 0x00000000, 0x00000000
	.word 0x00000000, 0x00600080, 0x00000000, 0x00000008
	.word 0x00000000, 0x00000001, 0x00000001, 0x00000000
	.word 0x00000000, 0x00000000, 0x00000000, 0x00000000
	.word 0x00090000, 0x00000003, 0x00000000, 0x00000001
	.word 0x00000001, 0x00000000, 0x00000000, 0x00000000

ov77_021E9FA8:
	.word 0x00D0C0AD

ov77_021E9FAC:
	.word ov77_021E5D00, ov77_021E5D50, ov77_021E5DA8, ov77_021E5E1C
	.word ov77_021E5E68, ov77_021E5EC0, ov77_021E5F14, ov77_021E5FB8
	.word ov77_021E6014, ov77_021E6098, ov77_021E619C, ov77_021E624C
	.word ov77_021E62A4, ov77_021E62D4, ov77_021E6360, ov77_021E63DC
	.word ov77_021E6420, ov77_021E649C, ov77_021E64E8, ov77_021E6574
	.word ov77_021E6638, ov77_021E66F8, ov77_021E6758, ov77_021E67F0
	.word ov77_021E6850, ov77_021E68D4, ov77_021E6974, ov77_021E69FC

ov77_021EA01C:
	.short 0x1B0E
	.balign 4

ov77_021EA020:
	.word 0x00000000, 0x00000001, 0x00000003, 0x00000006
	.word 0x0000000A

ov77_021EA034:
	.word 0x00000001, 0x0000000A, 0x00000064, 0x000003E8
	.word 0x00002710, 0x000186A0, 0x000F4240, 0x00989680

ov77_021EA054:
	.byte 0x44, 0x50, 0x03, 0x30, 0x50, 0x03, 0x58, 0x50, 0x03, 0x44, 0x4A, 0x03, 0x28, 0x50, 0x04, 0x60
	.byte 0x50, 0x04, 0x30, 0x50, 0x03, 0x58, 0x50, 0x03, 0x28, 0x38, 0x04, 0x60, 0x38, 0x04, 0x30, 0x50
	.byte 0x03, 0x58, 0x50, 0x03, 0x44, 0x38, 0x04, 0x28, 0x38, 0x05, 0x60, 0x38, 0x05
	.balign 4

ov77_021EA084:
	.byte 0x14, 0x14, 0x14
	.balign 4

ov77_021EA088:
	.byte 0x01, 0x00, 0x01, 0x02, 0x02
	.balign 4

ov77_021EA090:
	.byte 0x05, 0x04, 0x02, 0x01, 0x03, 0x00
	.balign 4

ov77_021EA098:
	.byte 0x00, 0x00, 0x0F, 0x0A, 0x02, 0x64, 0x64
	.balign 4

ov77_021EA0A0:
	.byte 0x00, 0x02, 0x01, 0x02, 0x02, 0x02
	.balign 4

ov77_021EA0A8:
	.word ov77_021E8F68, ov77_021E8F6C, ov77_021E9004, ov77_021E9080
	.word ov77_021E910C

ov77_021EA0BC:
	.word 0x00000003, 0x00000003, 0x00000002, 0x00000001
	.word 0x00000001

ov77_021EA0D0:
	.word 0x00000001, 0x00000002, 0x00000003, 0x00000003
	.word 0x00000002, 0x00000001

ov77_021EA0E8:
	.byte 0x00, 0x01, 0x01, 0x01, 0x02, 0x01, 0x00, 0x02, 0x01, 0x02, 0x02, 0x02, 0x00, 0x03, 0x01, 0x03
	.byte 0x02, 0x03, 0x00, 0x01, 0x01, 0x02, 0x02, 0x03, 0x00, 0x03, 0x01, 0x02, 0x02, 0x01
	.balign 4

ov77_021EA108:
	.byte 0x01, 0x02, 0x03
	.balign 4

ov77_021EA10C:
	.byte 0x02, 0x03, 0x0A
	.balign 4

ov77_021EA110:
	.byte 0x0D, 0x06, 0x14
	.balign 4

ov77_021EA114:
	.byte 0x01, 0x01, 0x01
	.balign 4

ov77_021EA118:
	.byte 0x0F, 0x0A, 0x00
	.balign 4

ov77_021EA11C:
	.byte 0x02, 0x04, 0x02, 0x04, 0x02, 0x04, 0x04, 0x06

ov77_021EA124:
	.byte 0x05, 0x0F, 0x0A, 0x0A, 0x05, 0x0A, 0x0A, 0x14, 0x05
	.balign 4

ov77_021EA130:
	.byte 0x05, 0x19, 0x23, 0x05, 0x23, 0x23, 0x00, 0x14, 0x1E, 0x00, 0x1E, 0x1E

ov77_021EA13C:
	.byte 0x28, 0x28, 0x05, 0x05, 0x05, 0x05, 0x05, 0x3C, 0x3C, 0x0A, 0x0A, 0x0A, 0x0A, 0x0A, 0x28, 0x28
	.byte 0x05, 0x05, 0x05, 0x05, 0x05
	.balign 4

ov77_021EA154:
	.byte 0x64, 0x00, 0x00, 0x0F, 0x1E, 0x1E, 0x0F, 0x1E, 0x1E, 0x0F, 0x1E, 0x1E, 0x0F, 0x1E, 0x1E, 0x64
	.byte 0x00, 0x00, 0x64, 0x00, 0x00
	.balign 4

ov77_021EA16C:
	.byte 0x1E, 0x2D, 0x0F, 0x20, 0x2A, 0x11, 0x22, 0x27, 0x14, 0x24, 0x24, 0x17, 0x3C, 0x5A, 0x1E, 0x40
	.byte 0x54, 0x22, 0x44, 0x4E, 0x28, 0x48, 0x48, 0x2E

ov77_021EA184:
	.byte 0x18, 0x1C, 0x30, 0x1D, 0x21, 0x26, 0x22, 0x26, 0x1C, 0x27, 0x2B, 0x12, 0x14, 0x0A, 0x46, 0x19
	.byte 0x0F, 0x3C, 0x1E, 0x14, 0x32, 0x23, 0x19, 0x28, 0x28, 0x0F, 0x2D, 0x2D, 0x14, 0x23, 0x32, 0x19
	.byte 0x19, 0x37, 0x1E, 0x0F

ov77_021EA1A8:
	.byte 0x64, 0x00, 0x5F, 0x05, 0x50, 0x46, 0x19, 0x55, 0x0A, 0x4B, 0x46, 0x14, 0x4B, 0x0F, 0x46, 0x55
	.byte 0x05, 0x4B, 0x0F, 0x41, 0x3C, 0x1E, 0x41, 0x14, 0x3C, 0x3C, 0x19, 0x41, 0x14, 0x37, 0x55, 0x0A
	.byte 0x37, 0x19, 0x32, 0x37, 0x23, 0x37, 0x19, 0x32, 0x37, 0x1E, 0x2D, 0x1E, 0x32, 0x50, 0x0F, 0x2D
	.byte 0x1E, 0x32, 0x32, 0x28, 0x23, 0x23, 0x32, 0x32, 0x23, 0x23, 0x23, 0x32, 0x4B, 0x14, 0x19, 0x28
	.byte 0x32, 0x2D, 0x2D, 0x19, 0x28, 0x32, 0x2D, 0x28, 0x0F, 0x2D, 0x32, 0x46, 0x19, 0x0F, 0x2D, 0x32
	.byte 0x28, 0x32, 0x05, 0x32, 0x32, 0x28, 0x2D, 0x05, 0x32, 0x32
	.balign 4

ov77_021EA204:
	.short 0x012C, 0x01DB, 0x0000, 0x0096, 0x01DB, 0x0000, 0x0190, 0x01F4
	.short 0x0000, 0x0258, 0x00FA, 0x0000, 0x02BC, 0x00C8, 0x0000, 0x0320
	.short 0x0064, 0x0000, 0x0258, 0x00FA, 0x0000, 0x0190, 0x012C, 0x0000
	.short 0x0320, 0x0064, 0x0000, 0x0258, 0x00FA, 0x0000, 0x0190, 0x012C
	.short 0x0000, 0x0320, 0x0064, 0x0000, 0x0258, 0x0190, 0x0000, 0x0190
	.short 0x0258, 0x0000, 0x0320, 0x00C8, 0x0000, 0x012C, 0x02BC, 0x0000
	.short 0x0258, 0x0190, 0x0000, 0x0064, 0x0384, 0x0000, 0x012C, 0x02BC
	.short 0x0000, 0x0258, 0x0190, 0x0000, 0x0064, 0x0384, 0x0000
	.balign 4

ov77_021EA284:
	.short 0x029E, 0x004B, 0x004B, 0x004B, 0x004B, 0x000F, 0x000F, 0x02BC
	.short 0x0050, 0x0028, 0x0028, 0x0028, 0x0032, 0x0032, 0x0290, 0x000A
	.short 0x006E, 0x006E, 0x006E, 0x0002, 0x0002, 0x028A, 0x004B, 0x004B
	.short 0x004B, 0x004B, 0x0019, 0x0019, 0x0258, 0x0050, 0x0028, 0x0028
	.short 0x0028, 0x0064, 0x0064, 0x026E, 0x000A, 0x0078, 0x0078, 0x0078
	.short 0x0004, 0x0004, 0x0258, 0x004B, 0x004B, 0x004B, 0x004B, 0x0032
	.short 0x0032, 0x01F4, 0x0050, 0x0028, 0x0028, 0x0028, 0x0096, 0x0096
	.short 0x024C, 0x000A, 0x0082, 0x0082, 0x0082, 0x0006, 0x0006, 0x01F4
	.short 0x004B, 0x004B, 0x004B, 0x004B, 0x0064, 0x0064, 0x00C8, 0x0050
	.short 0x0028, 0x0028, 0x0028, 0x012C, 0x012C, 0x022A, 0x000A, 0x008C
	.short 0x008C, 0x008C, 0x0008, 0x0008

ov77_021EA32C:
	.word 0x00000002, 0x00000005, 0x00000004, 0x00000001
	.word 0x00000000, 0x00000002, 0x00000003, 0x00000004
	.word 0x00000000, 0x00000002, 0x00000003, 0x00000005
	.word 0x00000000, 0x00000002, 0x00000001, 0x00000004
	.word 0x00000002, 0x00000001, 0x00000000, 0x00000005
	.word 0x00000000, 0x00000004, 0x00000005, 0x00000002
	.word 0x00000000, 0x00000001, 0x00000003, 0x00000000
	.word 0x00000003, 0x00000002, 0x00000004, 0x00000000
	.word 0x00000002, 0x00000004, 0x00000001, 0x00000002
	.word 0x00000000, 0x00000005, 0x00000003, 0x00000001
	.word 0x00000000, 0x00000002, 0x00000003, 0x00000005
	.word 0x00000002, 0x00000004, 0x00000003, 0x00000000
	.word 0x00000001, 0x00000002, 0x00000005, 0x00000002
	.word 0x00000000, 0x00000001, 0x00000004, 0x00000003
	.word 0x00000000, 0x00000001, 0x00000002, 0x00000000
	.word 0x00000001, 0x00000002, 0x00000000

ov77_021EA428:
	.word 0x00000019, 0x0000001C, 0x0000001F, 0x00000006
	.word 0x00000006, 0x00000006, 0x00000006, 0x00000010
	.word 0x00000013, 0x00000016, 0x00000006, 0x00000006
	.word 0x00000006, 0x00000006, 0x00000007, 0x0000000A
	.word 0x0000000D, 0x00000006, 0x00000006, 0x00000006
	.word 0x00000006, 0x0000001A, 0x0000001D, 0x00000020
	.word 0x00000006, 0x00000006, 0x00000006, 0x00000006
	.word 0x00000011, 0x00000014, 0x00000017, 0x00000006
	.word 0x00000006, 0x00000006, 0x00000006, 0x00000008
	.word 0x0000000B, 0x0000000E, 0x00000006, 0x00000006
	.word 0x00000006, 0x00000006, 0x0000001B, 0x0000001E
	.word 0x00000021, 0x00000006, 0x00000006, 0x00000006
	.word 0x00000006, 0x00000012, 0x00000015, 0x00000018
	.word 0x00000006, 0x00000006, 0x00000006, 0x00000006
	.word 0x00000009, 0x0000000C, 0x0000000F, 0x00000006
	.word 0x00000006, 0x00000006, 0x00000006

sLuckDistribution:
	.byte 0x07, 0x03
	.byte 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00

sLaunchArgs:
	.byte 0x00, 0x00, 0x00, 0x00

sSlotArgs:
	.byte 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF


#endif // SLOT_MACHINES

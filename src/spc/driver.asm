; SPC700 program only. ARAM positions, not cartridge offsets.
.MEMORYMAP
    DEFAULTSLOT 0
    SLOTSIZE $10000
    SLOT 0 $0000
.ENDME
.ROMBANKMAP
    BANKSTOTAL 1
    BANKSIZE $10000
    BANKS 1
.ENDRO
.BANK 0 SLOT 0
.DEFINE IplEntry $FFC0
.DEFINE KeyOnMask $22
.DEFINE KeyOffMask $23
.DEFINE BaseUpdateMask $24
.DEFINE EffectUpdateMask $25
.DEFINE VoiceTicks $26
.DEFINE BaseMask $53
.DEFINE EffectMask $86
.DEFINE SpecialMask $87
.DEFINE MixerFlags $88
; Echo timing in timer-1 units. During delay changes 82 still holds the
; DSP EDL nibble in force before the write. 83 accumulates elapsed ticks.
.DEFINE RequestedDelay $81
.DEFINE PreviousDelay $82
.DEFINE EchoElapsed $83
.DEFINE DriverFlags $89
.DEFINE RequestId $8E
.DEFINE RequestArg $8F
.DEFINE RequestWord $90
.DEFINE VoiceBit $92
.DEFINE ScanPtr $94
.DEFINE TransferPtr $98
.DEFINE WorkIndex $9C
.DEFINE PendingVoices $A4
.DEFINE VoiceByte $A6
.DEFINE VoiceOffset $A7
.DEFINE ShapeStep $B6
.DEFINE RampDivider $BE
.DEFINE ApuControl $F1
.DEFINE DspAddress $F2
.DEFINE DspData $F3
.DEFINE HostToken $F4
.DEFINE HostArg1 $F5
.DEFINE HostArg2 $F6
.DEFINE HostArg3 $F7
.DEFINE Timer0Target $FA
.DEFINE Timer1Target $FB
.DEFINE Timer0Count $FD
.DEFINE Timer1Count $FE
.DEFINE BaseEcho $54
.DEFINE EffectEcho $55
.DEFINE BaseNoise $56
.DEFINE EffectNoise $57
.DEFINE BasePitchMod $58
.DEFINE EffectPitchMod $59
.DEFINE EchoMask $8A
.DEFINE NoiseMask $8B
.DEFINE PitchModMask $8C
.DEFINE DspFlags $8D
.DEFINE DirtyLevels $D1
.DEFINE MuteMask $A8
.DEFINE VoiceCursor $02
.DEFINE VoiceCursorHi $03
.DEFINE RepeatIndex $27
.INCLUDE "scheduler.asm"
.INCLUDE "voices.asm"
.INCLUDE "mixer.asm"
.INCLUDE "requests.asm"
.INCLUDE "control.asm"
.INCLUDE "transfer.asm"
.INCLUDE "state.asm"
.INCLUDE "commands.asm"
.INCLUDE "instruments.asm"
.INCLUDE "tables.asm"

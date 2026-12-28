.ORG $0AA0
ShapeLow:
    .DW Shape00   ; 00
    .DW At0B20   ; 01
    .DW At0B1D   ; 02
    .DW Shape03   ; 03
    .DW At0B1D   ; 04
    .DW Shape05   ; 05
    .DW At0B1D   ; 06
    .DW Shape07   ; 07
ShapeMiddle:
    .DW Shape00   ; 08
    .DW At0B20   ; 09
    .DW At0B1D   ; 0A
    .DW Shape0B   ; 0B
    .DW At0B1D   ; 0C
    .DW Shape0D   ; 0D
    .DW At0B1D   ; 0E
    .DW Shape0F   ; 0F
ShapeHigh:
    .DW Shape10   ; 10
    .DW At0B20   ; 11
    .DW Shape10   ; 12
    .DW Shape13   ; 13
    .DW Shape10   ; 14
    .DW Shape15   ; 15
    .DW Shape10   ; 16
    .DW Shape17   ; 17
.ORG $1645
TransferOps:
    .DW WaitTransferToken   ; 00
    .DW WaitTransferToken   ; 01
    .DW SendBlock   ; 02
    .DW ReceiveTriples   ; 03
    .DW WaitTransferToken   ; 04
    .DW ReceiveAndService   ; 05
    .DW ExchangeBlock   ; 06
    .DW CopyResidentBlock   ; 07
; Host transfer methods precede these vectors. Voice bytes use C4..FF.
VoiceOps:
    .DW SetVoiceLevel   ; C4
    .DW RampVoiceLevel   ; C5
    .DW SetVoicePan   ; C6
    .DW RampVoicePan   ; C7
    .DW DriverOp0C   ; C8
    .DW DriverOp0D   ; C9
    .DW DriverOp0E   ; CA
    .DW DriverOp0F   ; CB
    .DW DriverOp10   ; CC
    .DW DriverOp11   ; CD
    .DW DriverOp12   ; CE
    .DW SetNoiseClock   ; CF
    .DW EnableNoise   ; D0
    .DW DisableNoise   ; D1
    .DW EnablePitchMod   ; D2
    .DW DisablePitchMod   ; D3
    .DW EnableVoiceEcho   ; D4
    .DW DisableVoiceEcho   ; D5
    .DW SetVoiceOctave   ; D6
    .DW RaiseOctave   ; D7
    .DW LowerOctave   ; D8
    .DW SetVoiceTranspose   ; D9
    .DW AddVoiceTranspose   ; DA
    .DW DriverOp1F   ; DB
    .DW SelectInstrument   ; DC
    .DW SetAttack   ; DD
    .DW SetDecay   ; DE
    .DW SetSustainLevel   ; DF
    .DW SetSustainRate   ; E0
    .DW ReloadEnvelope   ; E1
    .DW PushRepeat   ; E2
    .DW NextRepeat   ; E3
    .DW DriverOp28   ; E4
    .DW NullHandler   ; E5
    .DW DriverOp2A   ; E6
    .DW NullHandler   ; E7
    .DW SetVoiceTicks   ; E8
    .DW RedirectVoice   ; E9
    .DW RedirectAlternate   ; EA
    .DW EndVoice   ; EB
    .DW EndVoice   ; EC
    .DW EndVoice   ; ED
    .DW EndVoice   ; EE
    .DW SetSpecialVoices   ; EF
    .DW SetTickRate   ; F0
    .DW RampTickRate   ; F1
    .DW SetSecondaryLevel   ; F2
    .DW SkipAdditionalByte   ; F3
    .DW SetVoiceScale   ; F4
    .DW DriverOp39   ; F5
    .DW At1C83   ; F6
    .DW DriverOp3B   ; F7
    .DW DriverOp3C   ; F8
    .DW DriverOp3D   ; F9
    .DW DriverOp3E   ; FA
    .DW DriverOp3F   ; FB
    .DW DriverOp40   ; FC
    .DW DispatchVoiceRoute   ; FD
    .DW EndVoice   ; FE
    .DW EndVoice   ; FF
VoiceWidths:
    .DB 1, 2, 1, 2, 2, 3, 0, 3
    .DB 0, 2, 0, 1, 0, 0, 0, 0
    .DB 0, 0, 1, 0, 0, 1, 1, 1
    .DB 1, 1, 1, 1, 1, 0, 1, 0
    .DB 0, 0, 0, 0, 1, 1, 1, 0
    .DB 0, 0, 0, 0, 1, 2, 1, 2
    .DB 1, 3, 2, 1, 1, 1, 3, 0
    .DB 0, 1, 0, 0
ScanOps:
    .DW 0   ; 00
    .DW 0   ; 01
    .DW 0   ; 02
    .DW 0   ; 03
    .DW 0   ; 04
    .DW 0   ; 05
    .DW 0   ; 06
    .DW 0   ; 07
    .DW 0   ; 08
    .DW 0   ; 09
    .DW 0   ; 0A
    .DW 0   ; 0B
    .DW 0   ; 0C
    .DW 0   ; 0D
    .DW 0   ; 0E
    .DW 0   ; 0F
    .DW 0   ; 10
    .DW 0   ; 11
    .DW 0   ; 12
    .DW 0   ; 13
    .DW 0   ; 14
    .DW 0   ; 15
    .DW 0   ; 16
    .DW 0   ; 17
    .DW ScanOp18   ; 18
    .DW 0   ; 19
    .DW 0   ; 1A
    .DW 0   ; 1B
    .DW 0   ; 1C
    .DW 0   ; 1D
    .DW 0   ; 1E
    .DW ScanOp1F   ; 1F
    .DW ScanOp18   ; 20
    .DW ScanOp18   ; 21
    .DW ScanOp18   ; 22
    .DW ScanOp18   ; 23
    .DW 0   ; 24
    .DW ScanOp25   ; 25
    .DW ScanOp26   ; 26
    .DW 0   ; 27
    .DW 0   ; 28
    .DW 0   ; 29
    .DW 0   ; 2A
    .DW 0   ; 2B
    .DW 0   ; 2C
    .DW 0   ; 2D
    .DW 0   ; 2E
    .DW 0   ; 2F
    .DW 0   ; 30
    .DW ScanOp31   ; 31
    .DW At1C91   ; 32
    .DW 0   ; 33
    .DW 0   ; 34
    .DW 0   ; 35
    .DW ScanOp36   ; 36
    .DW 0   ; 37
    .DW 0   ; 38
    .DW 0   ; 39
    .DW 0   ; 3A
    .DW 0   ; 3B
RequestOps:
    .DW Request00   ; 00
    .DW LoadExtendedSet   ; 01
    .DW Request00   ; 02
    .DW LoadExtendedSet   ; 03
    .DW SaveThenLoadBase   ; 04
    .DW SaveThenLoadExtended   ; 05
    .DW SaveThenLoadBase   ; 06
    .DW SaveThenLoadExtended   ; 07
    .DW RouteVoices67   ; 08
    .DW RouteVoices45   ; 09
    .DW RouteVoices23   ; 0A
    .DW RouteVoices01   ; 0B
    .DW Request0C   ; 0C
    .DW Request0D   ; 0D
    .DW NullHandler   ; 0E
    .DW NullHandler   ; 0F
PrepareOps:
    .DW PrepareRequest   ; 00
    .DW PrepareRequest   ; 01
    .DW PrepareRequest   ; 02
    .DW PrepareRequest   ; 03
    .DW PrepareRequest   ; 04
    .DW PrepareRequest   ; 05
    .DW PrepareRequest   ; 06
    .DW PrepareRequest   ; 07
PrepareTail:
    .DB 0, 0, 0, 0, 0, 0, 0, 0
    .DB 0, 0, 0, 0, 0, 0, 0, 0
ControlOps:
    .DW RampBothGroups   ; 00
    .DW RampBase   ; 01
    .DW RampEffects   ; 02
    .DW NullHandler   ; 03
    .DW NullHandler   ; 04
    .DW SetBothRamps   ; 05
    .DW Control06   ; 06
    .DW SetPitchRamp   ; 07
    .DW SetTransferNibble   ; 08
    .DW NullHandler   ; 09
    .DW NullHandler   ; 0A
    .DW NullHandler   ; 0B
    .DW NullHandler   ; 0C
    .DW SilenceAll   ; 0D
    .DW SetRoutingFlag   ; 0E
    .DW Control0F   ; 0F
    .DW Control10   ; 10
    .DW ReleaseBaseVoices   ; 11
    .DW StopSelectedEffects   ; 12
    .DW Control13   ; 13
    .DW ReplaceMuteMask   ; 14
    .DW Control15   ; 15
    .DW SetTimerRate   ; 16
    .DW NullHandler   ; 17
    .DW ClearMuteBits   ; 18
    .DW SetMuteBits   ; 19
    .DW NullHandler   ; 1A
    .DW NullHandler   ; 1B
    .DW SetEchoDelay   ; 1C
    .DW NullHandler   ; 1D
    .DW ReceiveTransfer   ; 1E
    .DW CheckIplReset   ; 1F
; Parallel arrays indexed 19 down to 1 via base minus one.
ShadowRegisters:
    .DB 76, 45, 61, 108, 92, 12, 28, 77
    .DB 44, 60, 13, 15, 31, 47, 63, 79
    .DB 95, 111, 127
ShadowSources:
    .DB 34, 140, 139, 141, 35, 222, 223, 138
    .DB 224, 225, 118, 102, 104, 106, 108, 110
    .DB 112, 114, 116
.ORG $1E0A
RouteOps:
    .DW RouteVoices01   ; 00
    .DW RouteVoices01   ; 01
    .DW RouteVoices23   ; 02
    .DW RouteVoices23   ; 03
    .DW RouteVoices45   ; 04
    .DW RouteVoices45   ; 05
    .DW RouteVoices67   ; 06
    .DW RouteVoices67   ; 07
.ORG $1E38
PitchFactors:
    .DW 2169
    .DW 2298
    .DW 2435
    .DW 2580
    .DW 2733
    .DW 2896
    .DW 3068
    .DW 3250
    .DW 3444
    .DW 3649
    .DW 3866
    .DW 4096
    .DW 4339
LevelCurve:
    .DB 15, 31, 48, 66, 85, 106, 127, 150
    .DB 174, 200, 227, 0
FilterTaps:
    .DB 127, 0, 0, 0, 0, 0, 0, 0
    .DB 12, 33, 43, 43, 19, 254, 243, 249
    .DB 88, 191, 219, 240, 254, 7, 12, 12
    .DB 52, 51, 0, 217, 229, 1, 252, 235
Durations:
    .DB 192, 96, 64, 72, 48, 32, 36, 24
    .DB 16, 12, 8, 6, 4, 3

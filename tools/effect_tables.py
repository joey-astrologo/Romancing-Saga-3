"""C1 presentation dispatch. Indices are in directory order, independent of code order."""
from struct import iter_unpack

from .cartridge import bus, require

# Table, same-bank address, number of physical method words. AA and AB
# mask to six index bits. That does not imply 64 groups or four methods each.
GROUPS = (
    ("FxDisableLineEffectsMethods", 0x6645, 3),
    ("FxSetLeftWindowsMethods", 0x66E3, 2),
    ("FxSetTargetMapRowMethods", 0x6759, 1),
    ("FxSeedWindowPhasesMethods", 0x67A5, 2),
    ("FxStartRowCountMethods", 0x683C, 4),
    ("FxRestoreEffectModeMethods", 0x6881, 4),
    ("FxSetNearMode7CenterMethods", 0x69EF, 1),
    ("FxSetFarMode7CenterMethods", 0x6A0D, 1),
    ("FxResetAngleIndexMethods", 0x6A25, 2),
    ("FxWindowAtParticipantsMethods", 0x6AA2, 4),
    ("FxToggleResultFlipMethods", 0x6D8C, 2),
    ("FxFillSplitScrollMethods", 0x6DB7, 3),
    ("FxResetWindowRadiiMethods", 0x6E55, 4),
    ("FxOrbitBg2Methods", 0x6F03, 1),
    ("FxLineUpActorMethods", 0x7097, 2),
    ("FxLowerMapPriorityMethods", 0x6F44, 4),
    ("FxSetBandScrollMethods", 0x7021, 2),
    ("FxSetVerticalBandsMethods", 0x70D6, 3),
    ("FxPlaceHighRowMethods", 0x71C1, 4),
    ("FxUseFirstPointMethods", 0x7200, 4),
    ("FxResetResultCursorsMethods", 0x7285, 3),
    ("FxSplitTargetRowsMethods", 0x734D, 2),
    ("FxOrbitTwoLayersMethods", 0x73DE, 2),
    ("FxSetNineStepBandMethods", 0x743E, 4),
    ("FxCopyEnemyColorsMethods", 0x7505, 2),
    ("FxMarkActorOriginMethods", 0x754A, 4),
    ("FxReverseTargetStepMethods", 0x75D6, 2),
    ("FxDriftTwoLayersMethods", 0x7641, 1),
    ("FxSetPerspectiveBandsMethods", 0x7666, 1),
    ("FxSetFourteenBandsMethods", 0x77C9, 2),
    ("FxResetWindowDistortionMethods", 0x785F, 4),
    ("FxBlendExceptTargetMethods", 0x7A63, 4),
    ("FxRevealTargetMethods", 0x7B06, 3),
    ("FxMarkVerticalSpanMethods", 0x7C47, 3),
    ("FxIntegrateRotatedRowsMethods", 0x7CE8, 1),
    ("FxMapCurrentEnemyMethods", 0x7D1F, 3),
    ("FxAlignToTargetHeightMethods", 0x7D6B, 1),
    ("FxShortenLoopMethods", 0x7D88, 1),
    ("FxClearActorFootprintMethods", 0x7D99, 1),
    ("FxBorrowEnemyPaletteMethods", 0x7E29, 3),
    ("FxUseLeadActorMethods", 0x7E8B, 3),
    ("FxSetChildTilesAMethods", 0x7EBA, 2),
    ("FxBlendOutsidePairMethods", 0x7F3A, 3),
    ("FxSeedColumnWaveMethods", 0x7FC3, 2),
    ("FxMarkSecondOriginMethods", 0x8074, 2),
    ("FxMarkActorAMethods", 0x80CE, 3),
    ("FxSpanActorAMethods", 0x8119, 3),
    ("FxMarkTrackAMethods", 0x8188, 3),
    ("FxSpanTrackAMethods", 0x81C1, 3),
    ("FxPlaceBesideResultMethods", 0x821E, 3),
    ("FxStampAboveTargetMethods", 0x82C1, 1),
    ("FxClearActorStatusMethods", 0x82FA, 1),
    ("FxRetireTargetMethods", 0x830E, 1),
    ("FxSelectBg2PageZeroMethods", 0x832B, 4),
    ("FxContractOrbitMethods", 0x835A, 1),
    ("FxDimLinesMethods", 0x8377, 1),
    ("FxBlendActorMethods", 0x83A5, 2),
    ("FxStartMode7SequenceMethods", 0x83EB, 3),
    ("FxInitializeChildOrbitsMethods", 0x8545, 3),
    ("FxStepHorizontalLinesMethods", 0x85FC, 1),
    ("FxPreparePicture13BMethods", 0x862A, 4),
    ("FxPreparePicture136Methods", 0x869C, 4),
    ("FxSetPivotLowMethods", 0x86DE, 2),
    ("FxPrepareSplitScrollMethods", 0x86F0, 3),
    ("FxShiftSceneYMethods", 0x8802, 1),
    ("FxSwitchBackdropMethods", 0x88A9, 1),
    ("FxOverrideBg2MapMethods", 0x88C1, 2),
    ("FxLoadE6BlendTargetMethods", 0x88ED, 1),
    ("FxSuspendBackdropHdmaMethods", 0x8915, 2),
    ("FxSelectQuadrantModeMethods", 0x892E, 1),
    ("FxReplaceActorMethods", 0x8952, 2),
    ("FxSetEnemyDisplayModeMethods", 0x8986, 1),
    ("FxSplitWindowRowsMethods", 0x89A2, 1),
    ("FxResetScrollDivisorMethods", 0x89D0, 2),
    ("FxResetColorSweepMethods", 0x8A42, 2),
)
METHODS = {name: (0x10000+p, n, 0x165A3, 0xBF, -p, "bank-local jumps")
           for name, p, n in GROUPS}
COMMANDS = "PresentationCommands"
DIRECTORIES = {"EffectDirectoryA": GROUPS[:62], "EffectDirectoryB": GROUPS[62:]}
LAYOUTS = {
    COMMANDS: (0x1B2CB, 256, 0x13AA0, 0xBF, 0, "bank-local command descriptors"),
    "EffectDirectoryA": (0x165AF, 62, 0x16580, 0xBF, 0, "method offsets"),
    "EffectDirectoryB": (0x1662B, 13, 0x16590, 0xBF, 0, "method offsets"),
    **METHODS,
}
ZERO_LENGTH = {0x19, 0x24, 0x96, 0x97, 0x98, 0xBC}


def field(name, offset, op, size):
    if name == COMMANDS:
        return (offset % 4, op, size) in ((0, ".dw", 2), (2, ".db", 2))
    return op == ".dw" and size == (2 if name in DIRECTORIES else 2*METHODS[name][1])


def command(index, handler, flags, size):
    require(not flags & 0x3C and flags & 3 != 3 and size <= 5 and
            (size == 0) == (index in ZERO_LENGTH), "Invalid presentation descriptor")
    return dict(opcode=index, handler=bus(0x10000+handler), side=flags & 3,
                transfer_wait=bool(flags & 64), yield_frame=bool(flags & 128), advance=size)


def method_slot(opcode, param, base):
    index = (param & 252) >> 2
    # AA can address two more words in the physical AB directory.
    choices = GROUPS[:64] if opcode == 0xAA else GROUPS[62:]
    require(opcode in (0xAA, 0xAB) and index < len(choices), "Unreviewed effect group")
    _, p, count = choices[index]
    require(p == base and (param & 3) < count, "Unreviewed effect method")
    return p+2*(param & 3)


def inspect(name, image, refs, raw):
    if name == COMMANDS:
        require(refs.get(0x13AA7) == 4 and image[0x13AA7:0x13AAB] == bytes.fromhex("BF CDB2 C1"),
                "Missing flag and length reader")
        values = list(iter_unpack("<HBB", raw))
        require(len({v for v, _, _ in values}) == 239 and all(0x10000+v in refs for v, _, _ in values),
                "Unreviewed command entry")
        return [command(i, *row) for i, row in enumerate(values)]
    words = [v for v, in iter_unpack("<H", raw)]
    if name in DIRECTORIES:
        groups = DIRECTORIES[name]
        require(words == [p for _, p, _ in groups], "Effect group pointer mismatch")
        return [dict(index=i, table=n, slots=k) for i, (n, _, k) in enumerate(groups)]
    require(len(set(words)) == len(words) and all(0x10000+v in refs for v in words),
            "Unreviewed effect method")
    return [dict(method=i, handler=bus(0x10000+v)) for i, v in enumerate(words)]

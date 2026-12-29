"""Keep the Japanese movie streams, actor terminator and troop records intact."""
from tools.cartridge import require, SIZE

# (Blackberry file offset, exclusive end) -> first safe address.
# The empty 24th frame is tested by reading one more FF after the
# last double FF at EA:71AA. Preserve a guard after D8:BEF0 as well.
SKILL_LISTS={(0x18bef0,0x18bff8):0x18bef3,(0x2a71aa,0x2a72fd):0x2a71ad,
             (0x38ff44,0x38ffef):0x38ff45}
WALLET_CODE=0x2a1ff0
WALLET_STRIP=0x2f8270   # end of the same free slot as LastCell
WALLET_LOWER=0x37ffd7
CAMP=0x2f8230
# EF:7500–75FF is immediately after the relocated name pool. The
# corresponding expansion address is owned by prior event 853, not a mirror.
ART={(0x188c40,0x188c80):0x2f7500,(0x1affa0,0x1b0000):0x2f7540,(0x1fffa0,0x200000):0x2f75a0}
MOVES={**SKILL_LISTS,**ART,(0x2a1fef,0x2a2010):WALLET_CODE,(0x2a2250,0x2a2270):WALLET_STRIP,
       (0x37ffd6,0x37ffff):WALLET_LOWER,(0x2f822f,0x2f826f):CAMP}


def relocate(p,n,areas=MOVES):
    for (a,b),dest in areas.items():
        if p<b and p+n>a:
            require(a<=p<p+n<=b,"Straddled English relocation")
            return dest+p-a
    return p


def prepare(records):
    # The nine-byte return routine shares the reserved gap after the
    # Skills entry point. Its four-byte caller replaces stock code.
    gap,=[r for r in records["partials"]["guards"] if r[1]==0x5da21d]
    require(gap[2:4]==[35,0],"Unexpected Skills reserve")
    gap[1]+=9
    gap[2]-=9
    # Reserve ByteMiss inside Magnolia's original inter-routine padding.
    hole,=[x for x in records["detail"]["align"] if x[0]==0x5bf4e9]
    require(hole[1:]==[23,"magnolia_slots_more.edits"],"Spell guard allocation")
    hole[0]+=4
    hole[1]-=4
    for item in records["techniques"]:
        item[2]=relocate(item[2],len(item[4])*3,SKILL_LISTS)
    for item in records["partials"]["fragments"]:
        if item[0]==0x2f822f:
            item[0]=CAMP
    for sheet in records["art"]:
        sheet[0]=relocate(sheet[0],len(sheet[4])*len(sheet[4][0])//4,ART)
    records["wallet"]={0x2a2250:WALLET_STRIP,0x37ffd6:WALLET_LOWER}


def assembly(units):
    for unit in units:
        name=unit["file"]
        if name=="hemlock_categories.asm":
            unit["define"].append("RestoreCategories=1")
            unit["placements"].extend([[0x5da21d,29,9],[0x54051,38,4]])
        if name=="dispatch_5b.asm":
            block,=[x for x in unit["placements"] if x[0]==0x5bf480]
            require(block[2]==105,"Unexpected Magnolia extent")
            block[2]+=4
            unit["define"].append("GuardUnderlay=1")
        if name in ("action_birch.asm","action_linden.asm","dispatch_5e.asm"):
            wipe,first,second=ART.values()
            unit["define"] += [f"Weave={wipe%65536}",f"FirstPierce={first%65536}",
                               f"LastPierce={second%65536}",f"WeaveBank={0xc0+(wipe>>16)}",
                               f"FirstBank={0xc0+(first>>16)}",f"LastBank={0xc0+(second>>16)}"]
        if name=="camp_willow.asm":
            unit["define"] += [f"LastCell={0xc00000+CAMP}",f"CellOffset={0x2fd251-CAMP}"]
        if name=="wallet_english.asm":
            unit["define"] += [f"WalletCode={0xc00000+WALLET_CODE}",f"WalletStrip={WALLET_STRIP%65536}",
                               f"StripBank={0xc0+(WALLET_STRIP>>16)}",f"WalletLower={WALLET_LOWER%65536}"]
        for placement in unit["placements"]:
            p,offset,n=placement
            placement[0]=relocate(p,n)


def replicas(rows):
    for start,end,src in rows:
        require(start==src+SIZE,"Noncanonical replica")
        if (src,end-SIZE) in ART:
            continue
        # The historical duplicate omitted two FF high operand bytes.
        if src in (0x3a592f,0x3a5932):
            end+=1
        dest=relocate(src,end-start)
        yield dest+SIZE,dest+SIZE+end-start,dest


def protected(owners):
    for row in owners:
        if row.get("name","").startswith(("Res_MovieFrames_","Res_ActorTasks_","Res_Troops_",
                                         "Res_WipeWhite_","Res_ActorGraphics_","Res_BlockSets_","Res_RegionPoints_")):
            yield int(row["start"],16),int(row["end"],16)
    yield 0x2a71ac,0x2a71ad
    yield 0x18bef2,0x18bef3
    # The half-weight resistance masks read by C2:C730 are also
    # instruction bytes. Keep this cross-reference even in a UI rewrite.
    for actor in range(0x2000,0x2500,128):
        p=0x3e979a+actor
        yield p,p+1

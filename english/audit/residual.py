"""Reconcile the independent stock text and graphics readers with the installed language."""
from bisect import bisect_right
from collections import Counter,defaultdict
from struct import unpack_from
from PIL import Image,ImageDraw
from tools.cartridge import sha,require
from tools.resources import text
from ..build import ROOT,OUT,read,encoded,shared
from ..catalog import Catalog
from .history import REFERENCE

AUDIT=OUT.parent/"phase7"
GRAPHICS=dict(FrameTiles=2,StatusTiles=4,BattleSymbols=4,HelpTiles=2,GearSigns=2,
              MenuStrips=2,WindowTiles=2,RunTiles=4,LinkedTiles=4,PalWarning=2)


def sheet(stock,image,owners):
    tiles=[]
    for key,depth in GRAPHICS.items():
        r,=[r for r in owners if r.get("name","").startswith("Res_"+key+"_")]
        a,z=(int(r[k],16)for k in ("start","end"))
        tiles.append((key,a,z,depth))
    tiles.append(("Menu tail · first 2240 bytes",0x2d9306,0x2d9306+2240,2))
    dest=Image.new("RGB",(520,1500),"#162335")
    draw=ImageDraw.Draw(dest)
    y=0
    for key,a,z,depth in tiles:
        draw.text((6,y+3),f"{key}    {a:06X}  {depth}bpp",fill="#f4bd63")
        y+=18
        n=(z-a)//(8*depth)
        for i,source in enumerate((stock,image)):
            pic=Image.new("L",(128,8*((n+15)//16)))
            for j in range(n):
                for v in range(8):
                    p=a+j*depth*8+v*2
                    for u in range(8):
                        value=sum((source[p+k//2*16+k%2]>>(7-u)&1)<<k for k in range(depth))
                        pic.putpixel((j%16*8+u,j//16*8+v),min(255,73*value))
            dest.paste(pic.resize((256,pic.height*2),Image.NEAREST),(i*264,y))
        y+=pic.height*2
    require(y<=dest.height,"Truncated review sheet")
    dest.crop((0,0,dest.width,y)).save(OUT/"adjacent.png")


def word(data,p):
    return unpack_from("<H",data,p)[0]


def trade_rows(image,font,labels):
    """Read 6C pointers from the final image independently of the allocator."""
    def get(ptr):
        p=0x6c0000+ptr
        stop=image.index(255,p+1,p+100)
        name="".join(font.alphabet[i]for i in image[p+1:stop])
        require(name and font.size(name)==1+image[p],"Business width")
        return name
    firms={}
    for i,(original,name,origin) in labels["companies"]+labels["extra"]:
        ptr=word(image,0x6c5820+2*i)
        require(i==len(firms) and get(ptr)==name and font.size(name)<=116,"Business name")
        firms[i]=name
    require(len(firms)==255,"Incomplete firms")
    slots={}
    for i in range(536):
        ptr=word(image,0x6c6240+2*i)
        if ptr:
            slots[i]=get(ptr)
    return firms,slots


def scan(owners,raw,prior):
    """Bind every candidate to its actual stock owner, including unaligned hits."""
    require(all(prior[k]==v for k,v in raw.items()),"New residual text or xref, review before release")
    starts=[int(r["start"],16)for r in owners]
    def owner(p):
        r=owners[bisect_right(starts,p)-1]
        require(int(r["start"],16)<=p<int(r["end"],16),"Unowned scan result")
        return r
    unassigned=[]
    for r in raw["rows"]:
        if r["zone"]=="Outside":
            a,b=owner(r["start"]),owner(r["end"]-1)
            unassigned.append(dict(r,first=a,last=b))
    opaque=Counter(r["first"]["start"]for r in unassigned if r["first"]["kind"]=="opaque")
    require(opaque=={"02FFE2":1,"06489E":4,"2D9306":6,"3FBB42":1},"New opaque scan match")
    require(not any(r["zone"]=="Outside" for r in raw["refs"]),"Unexpected external pointer")
    return dict(original=len(raw["rows"]),zones=Counter(r["zone"]for r in raw["rows"]),
                outside=unassigned,opaque=opaque,references=[dict(r,source=owner(r["offset"]),
                destination=owner(r["target"]))for r in raw["refs"]])


def fixed_rows(stock,labels,menu,companies):
    army=labels["army"]
    battle=labels["battle"]
    forms={i:label for i,label,*_ in labels["menu"]["forms"]}
    places=labels["menu"]["places"]
    moves=dict(battle["moves"])
    journal=dict(labels["menu"]["journal"])
    # Independent menu decoder includes formation aliases and the status titles.
    at={int(r["native"].replace(":",""),16)-0xc00000:r["installed"]
        for r in menu["labels"]if r["group"] in ("Formations","Titles")}
    require(len(at)==54 and max(stock[0x3e0601:0x3e0f00:48])==25,"Title usage")
    names=dict(army["names"])
    require(set(names)==set(range(96)),"Character name population")
    for i in range(256):
        p=0x3d1480+8*i
        yield ("CharacterNames",i,p,text.fixed(stock[p:p+8]),"army / actor name" if i in names else
               "legacy name bank beyond commander, party and alias range",names.get(i))
    for family,offset,w,count,reader in text.FIXED:
        for i in range(count):
            p=0x3d0000+offset+i*w
            fields=text.fixed(stock[p:p+w])
            original=fields["text"]
            target=None
            if family=="FormationNames":
                target=at.get(p)
                if i in forms:
                    require(forms[i]==target,"Formation help association")
                if i>=32:
                    reason="second block, monitored high byte only"
                elif not target:
                    require(i in (20,21,22,23,27,28),"Unassigned formation")
                    reason="numbered formation placeholder"
                else:
                    reason="commander / formation menu"
            elif family=="EnemyNames":
                target=dict(battle["targets"])[i]
                reason="target strips"
            elif family=="Titles":
                target=at.get(p)
                reason="status / title" if i<28 else "numbered title beyond 48 templates"
            elif family=="PlaceNames":
                if i<len(places):
                    target=places[i]
                    reason="places / map markers"
                else:
                    require(original.startswith("サブマップ"),"Additional place name")
                    reason="numbered submap"
            elif family=="ItemNames":
                target=dict(battle["loot"])[i]
                reason="loot and inventory" if i<255 else "loot only, FF is empty in inventory"
            elif family in ("ActionNames","EnemyActions","FormationActions"):
                _,target,source,_=moves[p%65536]
                reason="battle move / "+source
            elif family=="FirmNames":
                target=companies.get(i)
                reason="trade name" if i<255 else "blank sentinel"
                require(bool(original.strip())==bool(target),"Firm sentinel")
            elif family=="JournalEntries":
                target=journal[original]
                reason="journal / shared objective"
            elif family=="ArmyOrders":
                target=dict(army["orders"]).get(i)
                reason="army order" if target else "numbered order placeholder"
                require(target or original.startswith("めいれい"),"Missing order")
            elif family=="ArmyFormations":
                target=dict(army["forms"]).get(i)
                require(target or original.startswith("テスト"),"Missing army formation")
                reason="army formation" if target else "numbered test formation"
            else:
                require(family=="BattleModes" and (i<7 or original.startswith("めいれい")),"Unknown strategy")
                reason="commander strategy" if i<7 else "numbered order placeholder"
            yield family,i,p,fields,reason,target


def pools(stock,labels,installed,trade):
    army=labels["army"]
    credits={r[2]:r[-1]for r in labels["menu"]["staff"]}
    require(set(range(69))-credits.keys()==set(range(53,59)),"Extra credit lines")
    actions=defaultdict(list)
    for k,(sentence,_) in labels["trade"]["actions"]:
        actions[125+k%41 if k<82 else 73 if k==84 else 72].append(sentence)
    omitted=set()
    dialogs={r[0]:r[-1]for r in installed["combat"]["directory"]}
    descriptions=installed["menus"]["overview"]["descriptions"]
    spoken=set(installed["combat"]["army_messages"])
    for u in text.extract(stock):
        key,i=u.family,u.slot
        if key in {f[0]for f in text.FIXED} or key.endswith("Index"):
            continue
        target=None
        if key=="Descriptions":
            reason="help / "+descriptions[str(i)]
            if reason.endswith("Unused"):
                require(i in (10,11) and u.fields==dict(tokens=["あき"]),"Unused help")
        elif key=="TradeStrings":
            if i in trade:
                reason="trade text directory"
                target=trade[i]
            elif i in actions:
                reason="trade negotiation templates"
                target=actions[i]
            else:
                omitted.add(i)
                if i<=3:
                    reason="business amount renderer"
                elif i in (13,14,15,25,293):
                    reason="business opening, options or return prompts"
                else:
                    reason="quantity, rank and Japanese particle replaced by whole English sentence"
        elif key=="BattleMessages":
            reason="combat / "+dialogs[i]
        elif key=="StaffStrings":
            target=credits.get(i)
            reason="credit card" if target else "no reference in the 18 original cards"
        elif key=="TacticsHelp":
            target=dict(army["text"])[i] if i<64 else army["ranks"][i-64]
            reason="army tactics" if i<64 else "commander rank"
        elif key=="ArmyMessages":
            row=army["roster"][str(i)]
            reason=row["group"]
            require(row["pc"]==u.start and (i in spoken)==(reason not in ("Numbered placeholder","Control only")),
                    "Army install status")
            if i in spoken:
                target=row["target"]
        else:
            require(key in ("MenuAlphabet","MenuLabelsA","MenuLabelsB","MenuStrings"),"Unknown text family")
            reason="menu page / tile or strip source"
        yield key,i,u.start,u.fields,reason,target
    require(omitted=={0,1,2,3,13,14,15,25,53,55,59,60,61,293},"Unassigned business text")
    for key,p,_,n,_,_,_ in text.POOLS:
        for i in range(n-1):
            a=0x3d0000+p+2*i
            if word(stock,a)==word(stock,a+2):
                yield key,i,a,{},"zero-length directory slot",None


def verify():
    stock=shared()
    cart=(OUT/"english/rs3.sfc").read_bytes()
    rom=sha(cart)
    installed={k:read(AUDIT/"systems"/rom/(k+".json"))
               for k in ("field","scan","menus","combat","assets","graphics","diagnostic")}
    menus=installed["menus"]
    # The archive's overview hashes its original dictionary layout. The
    # installed check also verifies the complete updated Discard tables.
    require(menus.get("installed_sha256",menus["overview"]["sha256"])==rom,"Stale menu reads")
    if "installed_sha256" in menus:
        require(menus["discard_cells"]==cart[0x16a704:0x16a70a].hex(),"Stale Discard cells")
    prior=read(REFERENCE/"work/phase7a2/audit.json")
    owners=read(ROOT/"analysis/ownership.json")
    sheet(stock,cart,owners)
    candidates=scan(owners,installed["scan"],prior)
    labels=read(ROOT/"private/english/resources/labels.json")
    companies,directory=trade_rows(cart,Catalog(stock).font,labels["trade"])
    fixed=list(fixed_rows(stock,labels,installed["menus"],companies))
    variable=list(pools(stock,labels,installed,directory))
    require((len(fixed),len(variable))==(2224,1298),"Changed text population")
    def latin(line):
        return all(ord(c)<128 or c in "é　" for c in line) if isinstance(line,str) else all(latin(item) for item in line)
    rows={}
    kinds=defaultdict(Counter)
    for key,i,p,original,reason,target in fixed+variable:
        ident=f"{key}/{i:04d}"
        require(ident not in rows and (target is None or target and latin(target)),
                "Duplicate slot, empty or non-English label "+ident+" "+repr(target))
        rows[ident]=dict(start=p,source=original,disposition=reason,label=target)
        kinds[key][reason]+=1
    # The report keeps family edges separate from text slots. One message
    # can be assembled from several fields selected by native code.
    families=read(ROOT/"build/resources/accounting.json")["families"]
    require(len(families)==511,"Stock ledger")
    index={}
    for name,value in families.items():
        index[name]=dict(readers=value["readers"],records=value["records"],step=value["step"],
                         classifications=kinds.get(name,{}))
    for key,n in kinds.items():
        if key!="CharacterNames":
            require(sum(n.values())-n["zero-length directory slot"]==index[key]["records"],"Family "+key)
    require(kinds.keys()-index.keys()=={"CharacterNames"},"Missing stock family")
    art=installed["graphics"]
    require({k:v for k,v in art.items()if k!="positions"}==prior["art"],"Unexpected graphics")
    diag=installed["diagnostic"]
    require(not diag["tournament"]["ranks"] and not diag["blackberry0"]["draws"] and
            diag["blackberry1"]["draws"]==diag["original1"]["draws"],"Army diagnostic or Zweig loss")
    require(art["positions"]==sha(cart[0x3efa00:0x3efc00]) and
            stock[0x3fd90b:0x3fdf0b]==cart[0x3fd90b:0x3fdf0b],"Position tiles or PAL warning")
    report=dict(rom=rom,rows=rows,by_family=kinds,stock=index,candidates=candidates,graphics=art,
                summary=dict(fixed=len(fixed),variable=len(variable),keys=len(kinds),
                    direct_labels=sum(bool(r["label"])for r in rows.values()),
                    empty=sum(n["zero-length directory slot"]for n in kinds.values()),
                    business=len(directory),companies=len(companies),markers=len(labels["menu"]["routes"]),
                    towns=len(labels["trade"]["towns"]),army=len(installed["combat"]["army_messages"])))
    (OUT/"residual.json").write_bytes(encoded(report))
    print("PASS Japanese text sources, candidate ownership and directory reads",report["summary"])


if __name__=="__main__":
    verify()

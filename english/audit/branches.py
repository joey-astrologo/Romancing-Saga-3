"""Verify installation candidates from independently tested side builds."""
from pathlib import Path
import json
import sys
from tools import saffron_menu, saffron_actions, parsley_pub
from tools.remaster import check


def export(out):
    evidence={}
    for mod,reader,builder in [(saffron_menu,saffron_menu.base,saffron_menu.apply),
                               (saffron_actions,saffron_actions.parent,saffron_actions.apply),
                               (parsley_pub,parsley_pub.parent,parsley_pub.build)]:
        cart=reader()
        child=builder(cart)
        check(mod.r.sha(child)==mod.SHA,mod.__name__)
        evidence[mod.__name__]=dict(parent=mod.r.sha(cart),sha256=mod.SHA)
    from tools import cinnamon, clove, saffron_trial, sequoia_formations, shop_page
    from tools import elm_preview
    paired=sequoia_formations.repair(cinnamon.images()["test"])
    for key,result,expected in (
            ("cinnamon.corrected",paired,cinnamon.REPAIR),
            ("clove.restored",clove.restored()["test"],clove.RESTORED),
            ("saffron_trial.images",saffron_trial.images("A")["test"],saffron_trial.DIGESTS["A"])):
        check(mod.r.sha(result)==expected,key)
        evidence[key]=dict(sha256=expected)
    # shop_page uses interleaved slice writes, retain complete generated plane pairs.
    page=shop_page.build(shop_page.join.build(elm_preview.builds()[-1]))
    check(mod.r.sha(page)==shop_page.SHA,"Page")
    record_product("shop_page.build",[(0x5ccf00,page[0x5ccf00:0x5ccfc0])])
    evidence["shop_page"]=dict(sha256=shop_page.SHA)
    (out/"branches.json").write_text(json.dumps(evidence,indent=2)+"\n")


if __name__=="__main__":
    export(Path(sys.argv[1]))

"""Overlays for the connected field sets, using their actual exit and spawn tables."""
from html import escape

from PIL import Image

from . import allrooms,ground


def maps(grounds,rooms,story,home):
    second = getattr(story.vm,"second",False)
    third = getattr(story.vm,"third",False)
    fourth = getattr(story.vm,"fourth",False)
    keys = allrooms.ROOMS[:21 if fourth else 16 if third else 11 if second else 6]
    for i,key in enumerate(keys):
        name = f"Floor {i}" if i else "Entrance"
        rgb = rooms[key].reference[0]
        image = f"room-{i}.png"
        Image.fromarray(((rgb<<3)|(rgb>>2)).astype("u1")).save(home/image)
        h,w = rgb.shape[:2]
        marks = []
        for route in getattr(story,"routes",()):
            if route["floor"]!=i:
                continue
            # Include the approach as well as the repeating leg. The field
            # completes vertical movement before starting the horizontal leg.
            x,y = route["spawn"]
            points = [(x,y)]
            for u,v in route["path"]+[route["path"][0]]:
                points.extend([(x,v),(u,v)])
                x = u
            coords = " ".join(f"{u*8+4},{v*8+4}" for u,v in points)
            marks.append(f'<polyline class="patrol" points="{coords}" stroke="#ff846b" fill="none" '
                         f'stroke-width="2" opacity=".85"><title>Group {route["group"]} '
                         f'· Slot {route["slot"]}</title></polyline>')
        def mark(x,y,color,label,r=5,layer="link",dest=None):
            point = (f'<circle class="{layer}" cx="{x*8+4}" cy="{y*8+4}" r="{r}" fill="{color}" '
                     f'stroke="#10111a" stroke-width="1.5"><title>{escape(label)}</title></circle>')
            if second and dest is not None:
                point = f'<a href="#map-{dest}" aria-label="{escape(label)}">{point}</a>'
            marks.append(point)
        for x,y,dest,*_ in rooms[key].exits:
            a = story.actions.get((key,(x,y)))
            if a and a[0]==13:
                event = list(story.vm.labels)[a[1]]
                if event.startswith(("voice","echo","dream","forest")):
                    mark(x,y,"#f9e68b","Fragment "+event.removeprefix("voice").removeprefix("echo").removeprefix("dream").removeprefix("forest"),3,"fragment")
                else:
                    label = dict(warp="Enter",gate="Point 1",wish="Khalid’s memory",
                                 family="Tatyana’s memory",child="Boy’s memory",
                                 seal="Point 2 · Fourth Gate" if third else "Point 2 · End of trial",
                                 thirdSeal="Point 3 · Floor 16" if fourth else "Point 3 · End of trial",
                                 woods="Woodland memory",fourthSeal="Point 4 · Return to entrance")[event]
                    mark(x,y,"#98e7ff",label,dest={"warp":1,"gate":6,"seal":11 if third else 0,"thirdSeal":16 if fourth else 0,"fourthSeal":0}.get(event))
            elif i:
                mark(x,y,"#98e7ff","Hub" if dest==896 else f"Floor {dest-896}",dest=dest-896)
        for (room,cell),target in getattr(story,"aliases",{}).items():
            if room==key:
                event = list(story.vm.labels)[story.actions[key,target][1]]
                mark(*cell,"#f9e68b","Fragment "+event.removeprefix("forest"),3,"fragment")
        if not i:
            mark(32,61,"#98e7ff","World map")
        data = story.actors[key]
        for p in range(0,len(data),9):
            x,y = data[p+1:p+3]
            script = int.from_bytes(data[p+5:p+7],"little")
            if third and i in (15,20) and p==11*9:
                continue  # off-stage companion
            if script>=6400:
                mark(x,y,"#ff846b",f"Group {script-6400}",4,"patrol")
            else:
                mark(x,y,"#e6aeff",{0:"Sphinx",5:"Khalid’s memory",10:"Tatyana’s memory",15:"Boy’s memory",20:"Woodland memory"}[i],7,"story")
        arrivals = {grounds[key].check(ground.STARTS[key])}
        if second:
            for other in keys:
                arrivals.update((u,v) for x,y,d,u,v in rooms[other].exits
                                if d==896+i and other!=key)
            arrivals.update({0:[(32,60)],5:[(41,51)],10:[(46,54),(46,21)],15:[(62,60)] if fourth else [(62,60),(62,21)],20:[(62,50),(62,21)]}.get(i,()))
        for u,v in sorted(arrivals):
            mark(u,v,"#74e2ac",f"Arrival ({u}, {v})",4,"arrival")
        yield f"""<details id="map-{i}"><summary>{name}</summary><svg viewBox="0 0 {w} {h}" aria-label="{name}">
        <image href="{image}" width="{w}" height="{h}"/><g>{''.join(marks)}</g></svg></details>"""

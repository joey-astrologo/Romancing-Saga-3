"""Private 6648 field encounter. Repack the three local C1 composites as 64px pictures."""
from functools import lru_cache
from tools.resources import picture_checks, pictures, tiles
from research import require, checked


@lru_cache(None)
def trio(ids=(27,25,20)):
    image = checked('build/rs3.sfc').read_bytes()
    units = {(v.family,v.slot):v.fields for v in pictures.enemies(image)}
    result = bytearray()
    for i in ids:
        data = picture_checks.compose(image,units,i)
        width,height = data[:2]
        require(width==3 and (height==3 and not units['EnemyComposition',i]['colors']
                             or i==168 and height==4),"Unexpected image")
        source = ['']*(32*height)
        for y in range(4*height):
            for x in range(12):
                start = picture_checks.tile_offset(3,x,y)
                for k,row in enumerate(tiles.pixels(data[start:start+32])):
                    source[y*8+k] += row
        # Nearest source centres. Choose existing indices without averaging
        # transparent pixels into the outlines or changing the native palette.
        samples = [(3*x+1)//2 for x in range(64)]
        small = [''.join(source[y][x] for x in samples) for y in [(height*(2*k+1))//4 for k in range(64)]]
        for y in range(0,64,8):
            for x in range(0,64,8):
                rows = [r[x:x+8] for r in small[y:y+8]]
                result.extend(tiles.vram(tiles.planar(rows,4),4))
    require(len(result)==2048*len(ids),"Compact graphics extent")
    return bytes(result)

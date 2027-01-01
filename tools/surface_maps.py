"""Generate seamless material data from periodic scalar fields. No downloaded imagery."""
from pathlib import Path
import numpy as np
from PIL import Image
from scipy.ndimage import map_coordinates, gaussian_filter
from scipy.spatial import cKDTree

DEST = Path(__file__).resolve().parents[1] / 'art' / 'surfaces'
DEST.mkdir(exist_ok=True)
rng = np.random.default_rng(89)
n = 768
y, x = np.mgrid[0:n,0:n].astype(np.float32)/n


def field(freq, width=None):
    width = width or freq
    grid = rng.normal(size=(freq,width)).astype('f')
    return map_coordinates(grid, (y*freq,x*width), order=3, mode='grid-wrap')


def fbm(freq, octaves, persistence):
    return sum(field(freq << i)*persistence**i for i in range(octaves))


def furrows(count):
    grooves = np.zeros_like(x)
    for i in range(count):
        length = rng.integers(6,120)
        theta = rng.normal(0,.28) if i%3 else rng.uniform(-np.pi,np.pi)
        t = np.arange(length)
        a,b = rng.integers(0,n,2)
        grooves[(a+t*np.sin(theta)).astype(int)%n,(b+t*np.cos(theta)).astype(int)%n] += rng.uniform(.2,1)*np.sin(t/length*np.pi)
    return np.clip(gaussian_filter(grooves,.57,mode='wrap'),0,1)


def cells(count):
    tree = cKDTree(rng.random((count,2)),boxsize=1)
    warp = field(24)*.002
    d,_ = tree.query(np.stack(((x+warp)%1,(y+warp)%1),-1),k=2)
    return (d[:,:,1]-d[:,:,0])*np.sqrt(count)


def save(name, *channels):
    pixels = np.uint8(np.clip(np.stack(channels,axis=-1) if len(channels)>1 else channels[0],0,1)*255+.5)
    Image.fromarray(pixels).save(DEST/(name+'.png'),compress_level=6)


def normal(h):
    dx = np.roll(h,1,1)-np.roll(h,-1,1)
    dy = np.roll(h,-1,0)-np.roll(h,1,0)
    z = 1/np.sqrt(dx*dx+dy*dy+1)
    return .5+.5*dx*z,.5+.5*dy*z,.5+.5*z


def maps():
    cloud = fbm(4,7,.72)
    grit = fbm(64,4,.79)
    dust = field(380)
    scrape = furrows(860)
    pit = np.clip(-grit-2.2,0,1)
    brush = field(576,8)
    # Baked object-space UVs keep the machining grain bound to animated hard surfaces.
    wear = normal(.043*grit+.014*brush-.30*scrape-.08*pit)
    save('alloy_normal',*wear)
    save('alloy_rough',.77+.088*cloud+.054*brush+.15*pit-.45*scrape)
    save('alloy_tone',.95-.23*scrape-.13*pit+.026*cloud+.022*brush)
    creases = np.exp(-cells(5400)*14)
    pores = np.clip(.24*grit+.34*dust-.34,0,1)
    save('hide_normal',*normal(.13*cloud+.046*grit-.36*creases-.12*pores))
    save('hide_tone',.936+.039*cloud-.125*creases-.083*pores)
    # For world shaders pack tangent normal XY, value and microsurface roughness.
    fractures = np.exp(-cells(26)*48)*np.clip(.5+field(8),0,1)
    aggregate = np.clip(-cloud*.33-grit*.23-.45,0,1)
    stone = .64*cloud+.08*grit-.65*fractures-.30*aggregate
    save('mineral',*normal(stone)[:2],.52+.102*cloud+.071*grit-.42*fractures-.18*aggregate,.79+.09*cloud+.09*dust)
    residue = np.clip(.46+cloud*.35+.17*field(16),0,1)
    paint = normal(.075*grit-.47*scrape-.15*pit+.25*residue)
    save('steel',*paint[:2],.63-.24*residue+.052*grit-.36*scrape-.23*pit,.32+.44*residue-.28*scrape+.07*grit)
    wood = field(12,136)+.6*field(7,360)
    grain = np.sin((x+field(6)*.009)*np.pi*148 + wood*.5)
    save('timber',*normal(.12*wood+.09*grain+.06*grit)[:2],.52+.09*wood+.058*grain+.065*cloud,.72+.084*wood)


if __name__ == '__main__':
    maps()

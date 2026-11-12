#!/usr/bin/env python3
import os
import math
import wave
import struct
import random
import zlib
import binascii
from pathlib import Path

# Sinh spritesheet + am thanh goc cua game (chay tu goc repo): python3 -I tools/sinh-tai-nguyen.py
OUT_DIR = Path(__file__).resolve().parent.parent / 'web' / 'assets'
SFX_DIR = OUT_DIR / 'sfx'
OUT_DIR.mkdir(parents=True, exist_ok=True)
SFX_DIR.mkdir(parents=True, exist_ok=True)

def set_pixel(px, x, y, color, w, h):
    if x < 0 or y < 0 or x >= w or y >= h:
        return
    idx = (y * w + x) * 4
    px[idx:idx+4] = bytes(color)

def draw_rect(px, x0, y0, x1, y1, color, w, h):
    x0 = max(0, x0); y0 = max(0, y0)
    x1 = min(w, x1); y1 = min(h, y1)
    for yy in range(y0, y1):
        for xx in range(x0, x1):
            set_pixel(px, xx, yy, color, w, h)

def draw_circle(px, cx, cy, r, color, w, h):
    x0 = int(cx - r); x1 = int(cx + r)
    y0 = int(cy - r); y1 = int(cy + r)
    rr = r * r
    for yy in range(y0, y1+1):
        for xx in range(x0, x1+1):
            dx = xx - cx; dy = yy - cy
            if dx*dx + dy*dy <= rr:
                set_pixel(px, xx, yy, color, w, h)

def draw_triangle(px, p0, p1, p2, color, w, h):
    # bounding box
    minx = max(0, int(min(p0[0], p1[0], p2[0])))
    maxx = min(w-1, int(max(p0[0], p1[0], p2[0])))
    miny = max(0, int(min(p0[1], p1[1], p2[1])))
    maxy = min(h-1, int(max(p0[1], p1[1], p2[1])))
    def area(a,b,c): return (b[0]-a[0])*(c[1]-a[1]) - (b[1]-a[1])*(c[0]-a[0])
    A = area(p0,p1,p2)
    if A == 0: return
    for y in range(miny, maxy+1):
        for x in range(minx, maxx+1):
            p = (x+0.5, y+0.5)
            w0 = area(p1,p2,p)
            w1 = area(p2,p0,p)
            w2 = area(p0,p1,p)
            if (w0>=0 and w1>=0 and w2>=0) or (w0<=0 and w1<=0 and w2<=0):
                set_pixel(px, x, y, color, w, h)

def write_png(path, w, h, pixels):
    # pixels: bytearray length w*h*4 (RGBA)
    def chunk(name, data):
        out = struct.pack('>I', len(data)) + name + data
        crc = binascii.crc32(name + data) & 0xffffffff
        out += struct.pack('>I', crc)
        return out
    import struct
    png_sig = b'\x89PNG\r\n\x1a\n'
    ihdr = struct.pack('>IIBBBBB', w, h, 8, 6, 0, 0, 0)
    # prepare raw image data (no filter)
    raw = bytearray()
    for y in range(h):
        raw.append(0)  # filter byte
        row_start = y * w * 4
        raw.extend(pixels[row_start:row_start + w*4])
    comp = zlib.compress(bytes(raw), level=9)
    with open(path, 'wb') as f:
        f.write(png_sig)
        f.write(chunk(b'IHDR', ihdr))
        f.write(chunk(b'IDAT', comp))
        f.write(chunk(b'IEND', b''))

def make_spritesheet(path):
    w, h = 320, 344
    pixels = bytearray(w*h*4)
    # transparent background then sky fill for top area
    draw_rect(pixels, 0, 0, w, 160, (135,206,235,255), w, h)
    # pipes
    draw_rect(pixels, 0, 184, 52, 304, (46,125,50,255), w, h)
    draw_rect(pixels, 64, 184, 116, 304, (27,94,32,255), w, h)
    # bird frames (simple circles + beak triangle + wing)
    for i in range(3):
        bx = 200 + i*24
        by = 160
        draw_circle(pixels, bx+12, by+12, 12, (255,213,79,255), w, h)
        beak = [(bx+16,by+12),(bx+24,by+9+i),(bx+24,by+15+i)]
        draw_triangle(pixels, beak[0], beak[1], beak[2], (255,138,101,255), w, h)
        if i==0:
            draw_rect(pixels, bx+2, by+10, bx+14, by+16, (255,183,77,255), w, h)
        elif i==1:
            draw_rect(pixels, bx+4, by+6, bx+16, by+10, (255,183,77,255), w, h)
        else:
            draw_rect(pixels, bx, by+8, bx+12, by+14, (255,183,77,255), w, h)
    # ground
    draw_rect(pixels, 0, 304, w, 344, (139,90,43,255), w, h)
    write_png(path, w, h, pixels)

def make_wav(path, freq=440.0, duration=0.2, volume=0.5, kind='sine'):
    framerate = 44100
    nframes = int(duration * framerate)
    amplitude = int(32767 * volume)
    with wave.open(str(path), 'w') as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(framerate)
        for i in range(nframes):
            t = i / framerate
            env = math.exp(-5 * t)
            if kind == 'sine':
                s = math.sin(2*math.pi*freq*t)
            elif kind == 'triangle':
                s = 2*abs(2*((t*freq) % 1)-1)-1
            elif kind == 'square':
                s = 1.0 if math.sin(2*math.pi*freq*t) >= 0 else -1.0
            else:
                s = math.sin(2*math.pi*freq*t)
            val = int(amplitude * env * s)
            wf.writeframes(struct.pack('<h', val))

def make_hit(path, duration=0.45):
    framerate = 44100
    nframes = int(duration * framerate)
    amplitude = int(32767 * 0.5)
    with wave.open(str(path), 'w') as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(framerate)
        for i in range(nframes):
            t = i / framerate
            env = math.exp(-6 * t)
            tone = 0.6 * math.sin(2*math.pi*120*t)
            noise = 0.4 * (random.random()*2 - 1)
            s = tone * env + noise * env * 0.12
            val = int(amplitude * s)
            wf.writeframes(struct.pack('<h', val))

if __name__ == '__main__':
    spritesheet_path = OUT_DIR / 'spritesheet.png'
    print('Generating', spritesheet_path)
    make_spritesheet(spritesheet_path)

    print('Generating SFX in', SFX_DIR)
    make_wav(SFX_DIR / 'flap.wav', freq=600, duration=0.14, volume=0.5, kind='sine')
    make_wav(SFX_DIR / 'score.wav', freq=900, duration=0.22, volume=0.45, kind='triangle')
    make_hit(SFX_DIR / 'hit.wav', duration=0.45)
    print('Done')

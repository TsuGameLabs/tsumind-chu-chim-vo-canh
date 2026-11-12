#!/usr/bin/env python3
import os
import math
import wave
import struct
import random
from pathlib import Path

# Sinh am thanh goc cua game (chay tu goc repo): python3 -I tools/sinh-tai-nguyen.py
# Hinh anh (boi canh Nui Cam, chim sao, vach da, trai thot not) ve thu tuc tren canvas: web/game/canh-nui-cam.js
OUT_DIR = Path(__file__).resolve().parent.parent / 'web' / 'assets'
SFX_DIR = OUT_DIR / 'sfx'
OUT_DIR.mkdir(parents=True, exist_ok=True)
SFX_DIR.mkdir(parents=True, exist_ok=True)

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
    print('Generating SFX in', SFX_DIR)
    make_wav(SFX_DIR / 'flap.wav', freq=600, duration=0.14, volume=0.5, kind='sine')
    make_wav(SFX_DIR / 'score.wav', freq=900, duration=0.22, volume=0.45, kind='triangle')
    make_hit(SFX_DIR / 'hit.wav', duration=0.45)
    print('Done')

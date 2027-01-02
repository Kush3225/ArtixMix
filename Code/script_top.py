# Runs top module. Run from the Code folder.

from models.eq import common as common
import numpy as np
import librosa
import subprocess

SRC = 'song.mp3'
SR = 44100
DURATION = 1     # seconds (top module is slow to simulate)

y, sr = librosa.load(SRC, sr=SR, mono=False, duration=DURATION)
y = np.clip(y, -1.0, 32767 / 32768)     # +1.0 does not fit in Q1.15

# L, R, L, R ...
input_array = np.empty(2 * len(y[0]), dtype=y.dtype)
input_array[0::2] = y[0]
input_array[1::2] = y[1]

common.write_q1_15_file('input_song.txt', input_array)

subprocess.run(['iverilog', '-o', 'top_module', '-s', 'tb_top_module',
                'rtl/*.v', 'rtl/eq/*.v', 'rtl/protocols/*.v', 'sim/tb/tb_top_module.v'], check=True)

subprocess.run(['vvp', 'top_module'], check=True)
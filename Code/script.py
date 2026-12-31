#Date - 20 - 12 - 26
#Runs audio chain

from models.eq import common as common
import numpy as np
import matplotlib.pyplot as plt
import librosa
import soundfile as sf
import subprocess
import os
import shutil

# Resolve project paths independently of the terminal's current directory.
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent
# Project layout: Code/models/eq/<filter> and Code/rtl/eq, Code/sim/tb.
CODE_DIR = BASE_DIR  # Code/models/eq/<filter> -> Code
RTL_DIR = CODE_DIR / 'rtl' 
TB_DIR = CODE_DIR / 'sim' / 'tb'

SRC = r"C:\Users\KUSH\ArtixMix\Code\song.mp3"
SR = 44100
MONO = False
DURATION = 5

y, sr = librosa.load(SRC, sr=SR, mono=MONO, duration= DURATION)

input_file_name = 'input_song.txt'
output_file_name_left = 'output_song_left.txt'
output_file_name_right = 'output_song_right.txt'

N = len(y[0])
input_array    = np.empty(2 * N, dtype=y.dtype)

for i in range(N):
    input_array[2*i]     = y[0][i]   # left
    input_array[2*i + 1] = y[1][i]   # right

common.write_q1_15_file(input_file_name, input_array)

#common.write_q1_15_file(input_file_name, y)

os.chdir(BASE_DIR)
subprocess.run([
        'iverilog', '-o', str(BASE_DIR / 'audio_chain'), '-s', 'tb_audio_chain',
        str(RTL_DIR / '*.v'), str(RTL_DIR /'eq' / '*.v'),   str(TB_DIR / 'tb_audio_chain.v')
    ], check=True, cwd=BASE_DIR)

#Running The Verilog file (EQ)
subprocess.run(
    ['vvp', 'audio_chain'], check = True
)




#Date - 20 - 12 - 26
#Runs audio chain

from models.eq import common as common
import numpy as np
import matplotlib.pyplot as plt
import librosa
import soundfile as sf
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


output_array_left = common.generate_array(output_file_name_left)
output_array_right = common.generate_array(output_file_name_right)
audio = np.column_stack((output_array_left, output_array_right)).astype(np.float64)
sf.write("output.mp3", audio, SR, format="MP3")

fig, axs = plt.subplots(2, 4, figsize=(10, 8))

axs[0][0].plot(y[0])
axs[0][0].set_title("Input Left")

axs[0][1].plot(output_array_left)
axs[0][1].set_title("Output Left")

axs[0][2].plot(y[1])
axs[0][2].set_title("Input Right")

axs[0][3].plot(output_array_right)
axs[0][3].set_title("Output Right")

axs[1][0].semilogx(common.fft(y[0])[:20000])
axs[1][0].set_title("Input Frequencies Left")

axs[1][1].semilogx(common.fft(output_array_left)[:20000])
axs[1][1].set_title("Output Frequencies Left")

axs[1][2].semilogx(common.fft(y[1])[:20000])
axs[1][2].set_title("Input Frequencies Right")

axs[1][3].semilogx(common.fft(output_array_right)[:20000])
axs[1][3].set_title("Output Frequencies Right")

fig.tight_layout()
plt.show()


os.remove('audio_chain')
os.remove('audio_chain.vcd')
os.remove(input_file_name)
os.remove(output_file_name_left)
os.remove(output_file_name_right)
os.remove('output.mp3')
shutil.rmtree(r"C:\Users\KUSH\ArtixMix\Code\models\eq\__pycache__")
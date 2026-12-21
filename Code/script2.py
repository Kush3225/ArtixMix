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
MONO = True
DURATION = 10

y, sr = librosa.load(SRC, sr=SR, mono=MONO, duration= DURATION)

input_file_name = 'input_song.txt'
output_file_name = 'output_song.txt'


output_array = common.generate_array(output_file_name)
#output_array = output_array.reshape(-1, 2)
sf.write("output.mp3", output_array, SR, format= "MP3")

timevector = np.arange(len(y))

q = np.round(y * (1 << 23)).astype(np.int64)
q = np.clip(q, -(1 << 23), (1 << 23) - 1)
q_shifted = q >> 2          # arithmetic shift, same as >>> on signed values in Verilog
y_shifted = q_shifted / (1 << 23)


fig, axs = plt.subplots(2, 2, figsize=(10, 8))

axs[0][0].plot(y)
axs[0][0].set_title("Input")

axs[0][1].plot(output_array)
axs[0][1].set_title("Output")

axs[1][0].semilogx(common.fft(y)[:20000])
axs[1][0].set_title("Input Frequencies")

axs[1][1].semilogx(common.fft(output_array)[:20000])
axs[1][1].set_title("Output Frequencies")

fig.tight_layout()
plt.show()


#os.remove('audio_chain')
#os.remove('audio_chain.vcd')
#os.remove(input_file_name)
#os.remove(output_file_name)
shutil.rmtree(r"C:\Users\KUSH\ArtixMix\Code\models\eq\__pycache__")
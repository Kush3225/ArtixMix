# Plots the top module output. Run after script_top.py

from models.eq import common as common
import numpy as np
import matplotlib.pyplot as plt
import librosa
import soundfile as sf
import os
import shutil

SRC = 'song.mp3'
SR = 44100
DURATION = 1      # same as script_top.py

y, sr = librosa.load(SRC, sr=SR, mono=False, duration=DURATION)

output_array_left = common.generate_array('output_song_left.txt')
output_array_right = common.generate_array('output_song_right.txt')
audio = np.column_stack((output_array_left, output_array_right))
sf.write('output.mp3', audio, SR, format='MP3')

fig, axs = plt.subplots(2, 4, figsize=(10, 8))

signals = [y[0], output_array_left, y[1], output_array_right]
names = ['Input Left', 'Output Left', 'Input Right', 'Output Right']

for i in range(4):
    axs[0][i].plot(signals[i])
    axs[0][i].set_title(names[i])
    axs[1][i].semilogx(common.fft(signals[i])[:len(signals[i]) // 2])
    axs[1][i].set_title(names[i] + ' Freq')

fig.tight_layout()
plt.show()

os.remove('top_module')
os.remove('input_song.txt')
os.remove('output_song_left.txt')
os.remove('output_song_right.txt')
os.remove('output.mp3')
shutil.rmtree(r"C:\Users\KUSH\ArtixMix\Code\models\eq\__pycache__")
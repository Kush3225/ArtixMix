#Date - 12-12-26
#This Is a model of EQ filters to see the sum spectrum, weather its flat or dipped or something else
import numpy as np
import matplotlib.pyplot as plt
import subprocess
import textwrap
import os
import shutil
from pathlib import Path
import sys
'''from lpf import main_lpf
from lpf import testlpf
from lpf import lpf
from bpf import main_bpf
from hpf import main_hpf'''


sys.path.insert(0, str(Path(__file__).resolve().parent / "lpf"))

import main_lpf

BASE_DIR = Path(__file__).resolve().parent
# Project layout: Code/models/eq/<filter> and Code/rtl/eq, Code/sim/tb.
CODE_DIR = BASE_DIR.parents[2]  # Code/models/eq/<filter> -> Code
RTL_DIR = CODE_DIR / 'rtl' / 'eq'
TB_DIR = CODE_DIR / 'sim' / 'tb'


#Sampling Freq
Fs = 44100

#Time Axis
timevector = np.arange(Fs)/Fs

#Freq Axis
Numberofsamples = Fs
fstep = Fs/Numberofsamples
freqvector = np.linspace(0, (Numberofsamples-1)*fstep , Numberofsamples)

subprocess.run([
    'iverilog', '-o', str(BASE_DIR / 'lpf'), '-s', 'tb_lpf',
    str(RTL_DIR / 'lpf.v'), str(TB_DIR / 'tb_lpf.v')
], check=True, cwd=BASE_DIR)
subprocess.run([
    'iverilog', '-o', str(BASE_DIR / 'hpf'), '-s', 'tb_hpf_bpf',
    str(RTL_DIR / 'hpf_bpf.v'), str(TB_DIR / 'tb_hpf_bpf.v')
], check=True, cwd=BASE_DIR)
subprocess.run([
    'iverilog', '-o', str(BASE_DIR / 'lpf'), '-s', 'tb_lpf_bpf',
    str(RTL_DIR / 'lpf_bpf.v'), str(TB_DIR / 'tb_lpf_bpf.v')
], check=True, cwd=BASE_DIR)
subprocess.run([
    'iverilog', '-o', str(BASE_DIR / 'hpf'), '-s', 'tb_hpf',
    str(RTL_DIR / 'hpf.v'), str(TB_DIR / 'tb_hpf.v')
], check=True, cwd=BASE_DIR)

unit_impulse = np.zeros(len(timevector))
unit_impulse[0] = 0.99

impulse_response_lpf = main_lpf.pipeline_lpf(unit_impulse)
impulse_response_bpf = main_bpf.pipeline_bpf(unit_impulse)
impulse_response_hpf = main_hpf.pipline_hpf(unit_impulse)

impulse_fft = np.abs(np.fft.fft(unit_impulse))
eq_out_python = impulse_response_lpf["expected_outputf"] + impulse_response_bpf["expected_outputf"] + impulse_response_hpf["expected_outputf"]
eq_out_verilog = impulse_response_lpf["verilog_outputf"] + impulse_response_bpf["verilog_outputf"] + impulse_response_hpf["verilog_outputf"]
error = eq_out_python - eq_out_verilog

fig, ax = plt.subplots(4, 4, figsize=(20, 12), layout="constrained")

ax[0, 0].semilogx(freqvector[1: int(Fs/2)], impulse_response_lpf["inputf"][1:int(Fs/2)]); ax[0, 0].set_title("Input Frequnecies")
ax[0, 1].semilogx(freqvector[1: int(Fs/2)], impulse_response_lpf["expected_outputf"][1:int(Fs/2)]); ax[0, 1].set_title("Expected Frequency Response")
ax[0, 2].semilogx(freqvector[1: int(Fs/2)], impulse_response_lpf["verilog_outputf"][1:int(Fs/2)]); ax[0, 2].set_title("Verilog Frequency Response")
ax[0, 3].semilogx(freqvector[1: int(Fs/2)], impulse_response_lpf["errorf"][1:int(Fs/2)]); ax[0, 3].set_title("Error in Frequency Response")

ax[1, 0].semilogx(freqvector[1: int(Fs/2)], impulse_response_bpf["inputf"][1:int(Fs/2)]); ax[1, 0].set_title("Input Frequnecies")
ax[1, 1].semilogx(freqvector[1: int(Fs/2)], impulse_response_bpf["expected_outputf"][1:int(Fs/2)]); ax[1, 1].set_title("Expected Frequency Response")
ax[1, 2].semilogx(freqvector[1: int(Fs/2)], impulse_response_bpf["verilog_outputf"][1:int(Fs/2)]); ax[1, 2].set_title("Verilog Frequency Response")
ax[1, 3].semilogx(freqvector[1: int(Fs/2)], impulse_response_bpf["errorf"][1:int(Fs/2)]); ax[1, 3].set_title("Error in Frequency Response")

ax[2, 0].semilogx(freqvector[1: int(Fs/2)], impulse_response_hpf["inputf"][1:int(Fs/2)]); ax[2, 0].set_title("Input Frequnecies")
ax[2, 1].semilogx(freqvector[1: int(Fs/2)], impulse_response_hpf["expected_outputf"][1:int(Fs/2)]); ax[2, 1].set_title("Expected Frequency Response")
ax[2, 2].semilogx(freqvector[1: int(Fs/2)], impulse_response_hpf["verilog_outputf"][1:int(Fs/2)]); ax[2, 2].set_title("Verilog Frequency Response")
ax[2, 3].semilogx(freqvector[1: int(Fs/2)], impulse_response_hpf["errorf"][1:int(Fs/2)]); ax[2, 3].set_title("Error in Frequency Response")

ax[3, 0].semilogx(freqvector[1: int(Fs/2)], impulse_fft["inputf"][1:int(Fs/2)]); ax[3, 0].set_title("Input Frequnecies")
ax[3, 1].semilogx(freqvector[1: int(Fs/2)], eq_out_python["expected_outputf"][1:int(Fs/2)]); ax[3, 1].set_title("Expected Frequency Response")
ax[3, 2].semilogx(freqvector[1: int(Fs/2)], eq_out_verilog["verilog_outputf"][1:int(Fs/2)]); ax[3, 2].set_title("Verilog Frequency Response")
ax[3, 3].semilogx(freqvector[1: int(Fs/2)], error["errorf"][1:int(Fs/2)]); ax[3, 3].set_title("Error in Frequency Response")

for a in ax.flat:
    a.set_title(textwrap.fill(a.get_title(), width=28), fontsize=9)

fig.suptitle("DSP Biquad Low Pass Filter — Complete Analysis", fontsize=14)
plt.show() 
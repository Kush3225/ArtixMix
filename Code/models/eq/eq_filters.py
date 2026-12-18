#Date - 12-12-26
#This Is a model of EQ filters to see the sum spectrum, weather its flat or dipped or something else
import numpy as np
import matplotlib.pyplot as plt
import subprocess
import textwrap
import os
import shutil
from pathlib import Path
import common
import main_lpf
import main_bpf
import main_hpf

BASE_DIR = Path(__file__).resolve().parent
# Project layout: Code/models/eq/<filter> and Code/rtl/eq, Code/sim/tb.
CODE_DIR = BASE_DIR.parents[1]  # Code/models/eq/<filter> -> Code
RTL_DIR = CODE_DIR / 'rtl' / 'eq'
TB_DIR = CODE_DIR / 'sim' / 'tb'

os.chdir(BASE_DIR)

#Sampling Freq
Fs = 44100

#Time Axis
timevector = np.arange(Fs)/Fs

#Freq Axis
Numberofsamples = Fs
fstep = Fs/Numberofsamples
freqvector = np.linspace(0, (Numberofsamples-1)*fstep , Numberofsamples)

subprocess.run([
    'iverilog', '-o', str(BASE_DIR / 'lpf_sim'), '-s', 'tb_lpf',
    str(RTL_DIR / 'lpf.v'), str(TB_DIR / 'tb_lpf.v')
], check=True, cwd=BASE_DIR)
subprocess.run([
    'iverilog', '-o', str(BASE_DIR / 'hpf_bpf_sim'), '-s', 'tb_hpf_bpf',
    str(RTL_DIR / 'hpf_bpf.v'), str(TB_DIR / 'tb_hpf_bpf.v')
], check=True, cwd=BASE_DIR)
subprocess.run([
    'iverilog', '-o', str(BASE_DIR / 'lpf_bpf_sim'), '-s', 'tb_lpf_bpf',
    str(RTL_DIR / 'lpf_bpf.v'), str(TB_DIR / 'tb_lpf_bpf.v')
], check=True, cwd=BASE_DIR)
subprocess.run([
    'iverilog', '-o', str(BASE_DIR / 'hpf_sim'), '-s', 'tb_hpf',
    str(RTL_DIR / 'hpf.v'), str(TB_DIR / 'tb_hpf.v')
], check=True, cwd=BASE_DIR)
subprocess.run([
    'iverilog', '-o', str(BASE_DIR / 'eq_sim'),
    str(RTL_DIR / 'eq_only_filters.v'), str(TB_DIR / 'tb_eq_only_filters.v'), 
    str(RTL_DIR / 'lpf.v'), str(RTL_DIR / 'hpf.v'), str(RTL_DIR / 'lpf_bpf.v'), 
    str(RTL_DIR / 'hpf_bpf.v'), str(RTL_DIR / 'bpf.v') 
], check=True, cwd=BASE_DIR)


def pipeline_eq(signal):

    #Output Signals, using binary coefficients and real coefficients
    
    output_sig_lpf = main_lpf.pipeline_lpf(signal)
    output_sig_bpf = main_bpf.pipeline_bpf(signal)
    output_sig_hpf = main_hpf.pipeline_hpf(signal)

    #Running The Verilog file (EQ)
    subprocess.run(
        ['vvp', 'eq_sim'], check = True
    )

    expected_output = output_sig_lpf["expected_output"] + output_sig_bpf["expected_output"] + output_sig_hpf["expected_output"]   
    verilog_output = common.generate_array('output_eq.txt')
    time_domain_error = expected_output - verilog_output

    inputf = common.fft(signal)
    expected_outputf = common.fft(expected_output)
    verilog_outputf = common.fft(verilog_output)
    errorf = expected_outputf - verilog_outputf


    processed_signal = {
        "inputlpf" : inputf,
        "expected_output_lpf" : output_sig_lpf["expected_output"],
        "verilog_output_lpf" : output_sig_lpf["verilog_output"],
        "error_lpf" : output_sig_lpf["expected_output"] - output_sig_lpf["expected_output"],

        "inputhpf" : inputf,
        "expected_output_hpf" : output_sig_hpf["expected_output"],
        "verilog_output_hpf" : output_sig_hpf["verilog_output"],
        "error_hpf" : output_sig_hpf["expected_output"] - output_sig_hpf["expected_output"],

        "inputbpf" : inputf,
        "expected_output_bpf" : output_sig_bpf["expected_output"],
        "verilog_output_bpf" : output_sig_bpf["verilog_output"],
        "error_bpf" : output_sig_bpf["expected_output"] - output_sig_bpf["expected_output"],

        "inputf" : inputf,
        "expected_outputf" : expected_outputf,
        "verilog_outputf" : verilog_outputf,
        "errorf" : errorf
    }

    return processed_signal


unit_impulse = np.zeros(len(timevector))
unit_impulse[0] = 0.99

impulse_response_lpf = main_lpf.pipeline_lpf(unit_impulse)
impulse_response_bpf = main_bpf.pipeline_bpf(unit_impulse)
impulse_response_hpf = main_hpf.pipeline_hpf(unit_impulse)
impulse_response_eq  = pipeline_eq(unit_impulse)

impulse_fft = np.abs(np.fft.fft(unit_impulse))
eq_out_python = impulse_response_eq["expected_outputf"]
eq_out_verilog = impulse_response_eq["verilog_outputf"]
error = eq_out_python - eq_out_verilog

fig, ax = plt.subplots(4, 4, figsize=(20, 12), layout="constrained")

ax[0, 0].semilogx(freqvector[1: int(Fs/2)], impulse_response_lpf["inputf"][1:int(Fs/2)]); ax[0, 0].set_title("Input Frequnecies")
ax[0, 1].semilogx(freqvector[1: int(Fs/2)], impulse_response_lpf["expected_outputf"][1:int(Fs/2)]); ax[0, 1].set_title("Expected Frequency Response")
ax[0, 2].semilogx(freqvector[1: int(Fs/2)], impulse_response_lpf["verilog_outputf"][1:int(Fs/2)]); ax[0, 2].set_title("Verilog Frequency Response")
ax[0, 3].semilogx(freqvector[1: int(Fs/2)], impulse_response_lpf["errorf"][1:int(Fs/2)]); ax[0, 3].set_title("Error in Frequency Response")

ax[1, 0].semilogx(freqvector[1: int(Fs/2)], impulse_fft[1:int(Fs/2)]); ax[1, 0].set_title("Input Frequnecies")
ax[1, 1].semilogx(freqvector[1: int(Fs/2)], impulse_response_bpf["expected_outputf"][1:int(Fs/2)]); ax[1, 1].set_title("Expected Frequency Response")
ax[1, 2].semilogx(freqvector[1: int(Fs/2)], impulse_response_bpf["verilog_outputf"][1:int(Fs/2)]); ax[1, 2].set_title("Verilog Frequency Response")
ax[1, 3].semilogx(freqvector[1: int(Fs/2)], impulse_response_bpf["errorf"][1:int(Fs/2)]); ax[1, 3].set_title("Error in Frequency Response")

ax[2, 0].semilogx(freqvector[1: int(Fs/2)], impulse_response_hpf["inputf"][1:int(Fs/2)]); ax[2, 0].set_title("Input Frequnecies")
ax[2, 1].semilogx(freqvector[1: int(Fs/2)], impulse_response_hpf["expected_outputf"][1:int(Fs/2)]); ax[2, 1].set_title("Expected Frequency Response")
ax[2, 2].semilogx(freqvector[1: int(Fs/2)], impulse_response_hpf["verilog_outputf"][1:int(Fs/2)]); ax[2, 2].set_title("Verilog Frequency Response")
ax[2, 3].semilogx(freqvector[1: int(Fs/2)], impulse_response_hpf["errorf"][1:int(Fs/2)]); ax[2, 3].set_title("Error in Frequency Response")

ax[3, 0].semilogx(freqvector[1: int(Fs/2)], impulse_fft[1:int(Fs/2)]); ax[3, 0].set_title("Input Frequnecies")
ax[3, 1].semilogx(freqvector[1: int(Fs/2)], eq_out_python[1:int(Fs/2)]); ax[3, 1].set_title("Expected Frequency Response")
ax[3, 2].semilogx(freqvector[1: int(Fs/2)], eq_out_verilog[1:int(Fs/2)]); ax[3, 2].set_title("Verilog Frequency Response")
ax[3, 3].semilogx(freqvector[1: int(Fs/2)], error[1:int(Fs/2)]); ax[3, 3].set_title("Error in Frequency Response")


for a in ax.flat:
    a.set_title(textwrap.fill(a.get_title(), width=28), fontsize=9)

fig.suptitle("DSP Equalizer — Complete Analysis", fontsize=14)
plt.show() 

os.remove('lpf_sim')
os.remove('hpf_sim')
os.remove('lpf_bpf_sim')
os.remove('hpf_bpf_sim')
os.remove('eq_sim')

os.remove('input_lpf.txt')
os.remove('input_hpf.txt')
os.remove('input_lpf_bpf.txt')
os.remove('input_hpf_bpf.txt')

os.remove('output_lpf.txt')
os.remove('output_hpf.txt')
os.remove('output_lpf_bpf.txt')
os.remove('output_hpf_bpf.txt')
os.remove('output_eq.txt')

os.remove('expected_output_lpf.txt')
os.remove('expected_output_hpf.txt')
os.remove('expected_output_lpf_bpf.txt')
os.remove('expected_output_hpf_bpf.txt')

shutil.rmtree('__pycache__')
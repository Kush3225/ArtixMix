import common
import numpy as np
import matplotlib.pyplot as plt
import subprocess
import textwrap
import os
import shutil

# Resolve project paths independently of the terminal's current directory.
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent
# Project layout: Code/models/eq/<filter> and Code/rtl/eq, Code/sim/tb.
CODE_DIR = BASE_DIR.parents[1]  # Code/models/eq/<filter> -> Code
RTL_DIR = CODE_DIR / 'rtl' / 'eq'
TB_DIR = CODE_DIR / 'sim' / 'tb'


#Sampling Freq
Fs = 44100

#Time Axis
#timevector = np.linspace(0, 1/5000, Fs, endpoint= False)
timevector = np.arange(Fs)/Fs

#Freq Axis
Numberofsamples = Fs
fstep = Fs/Numberofsamples
freqvector = np.linspace(0, (Numberofsamples-1)*fstep , Numberofsamples)


def pipeline_hpf(signal):

    FRAC_BITS = 16           #Q2.16
    scale = 2.0 ** FRAC_BITS

    #Fixed Point arthmetic
    bbin = np.array([common.to_signed(0x0AAA9), common.to_signed(0x2AAAE), common.to_signed(0x0AAA9)]) / scale
    abin = np.array([common.to_signed(0x2C7F8), common.to_signed(0x0729B)]) / scale   
    
    #Real i.e. Theoretical Values of filter coefficients
    breal = np.array([0.666638275, -1.33327655, 0.666638275])
    areal = np.array([ -1.21887207, 0.44767761])

    #File Names
    input_file_name = 'input_hpf.txt'
    expected_output_file_name = 'expected_output_hpf.txt'
    #Output Signals, using binary coefficients and real coefficients
    cleansigbin, cleansigreal = common.main(signal, bbin, abin, breal, areal, input_file_name, expected_output_file_name)
    error_before_write = cleansigreal - cleansigbin

    #Running The Verilog file (hpf)
    subprocess.run(
        ['vvp', 'hpf_sim'], check = True
    )


    inputdata = common.generate_array('input_hpf.txt') #Input to Verilog File
    expected_output = common.generate_array('expected_output_hpf.txt') #Output from Python Filter
    verilog_output = common.generate_array('output_hpf.txt') #Output from Verilog File
    time_domain_error = expected_output - verilog_output

    inputf = common.fft(inputdata) #FFT of Input Signal
    expected_outputf = common.fft(expected_output) #FFT of Python's Output
    verilog_outputf = common.fft(verilog_output) #FFT of Verilog's Output
    errorf = expected_outputf - verilog_outputf

    processed_signal = {
        "noisysig" : signal,
        "cleansigbin" : cleansigbin,
        "cleansigreal" : cleansigreal,
        "error_before_write" : error_before_write,

        "inputdata" : inputdata,
        "expected_output" : expected_output,
        "verilog_output" : verilog_output,
        "time_domain_error" : time_domain_error,

        "inputf" : inputf,
        "expected_outputf" : expected_outputf,
        "verilog_outputf" : verilog_outputf,
        "errorf" : errorf
    }

    return processed_signal



def run():
    os.chdir(BASE_DIR)

    subprocess.run([
        'iverilog', '-o', str(BASE_DIR / 'hpf_sim'), '-s', 'tb_hpf',
        str(RTL_DIR / 'hpf.v'), str(TB_DIR / 'tb_hpf.v')
    ], check=True, cwd=BASE_DIR)

    noisysig =  0.5*(np.sin(2*np.pi*5*1000*timevector)) + 0.25
    unit_impulse = np.zeros(len(timevector))
    unit_impulse[0] = 0.99

    clean_noisy = pipeline_hpf(noisysig)
    impulse_response = pipeline_hpf(unit_impulse)



    fig, ax = plt.subplots(3, 4, figsize=(20, 12), layout="constrained")
    ax[0, 0].plot(timevector[0:99], clean_noisy["noisysig"][0:99]); ax[0, 0].set_title("Noisy input")
    ax[0, 1].plot(timevector[0:99], clean_noisy["cleansigbin"][0:99]); ax[0, 1].set_title("Filtered (normalized by DC gain), Bin")
    ax[0, 2].plot(timevector[0:99], clean_noisy["cleansigreal"][0:99]); ax[0, 2].set_title("Filtered (normalized by DC gain), Real")
    ax[0, 3].plot(timevector[0:99], clean_noisy["error_before_write"][0:99]); ax[0, 3].set_title("Error")

    ax[1, 0].plot(timevector[0:99], clean_noisy["inputdata"][0:99]); ax[1, 0].set_title("Input")
    ax[1, 1].plot(timevector[0:99], clean_noisy["expected_output"][0:99]); ax[1, 1].set_title("Expected Output")
    ax[1, 2].plot(timevector[0:99], clean_noisy["verilog_output"][0:99]); ax[1, 2].set_title("Verilog Output")
    ax[1, 3].plot(timevector[0:99], clean_noisy["time_domain_error"][0:99]); ax[1, 3].set_title("Error")

    ax[2, 0].semilogx(freqvector[1: int(Fs/2)], impulse_response["inputf"][1:int(Fs/2)]); ax[2, 0].set_title("Input Frequnecies")
    ax[2, 1].semilogx(freqvector[1: int(Fs/2)], impulse_response["expected_outputf"][1:int(Fs/2)]); ax[2, 1].set_title("Expected Frequency Response")
    ax[2, 2].semilogx(freqvector[1: int(Fs/2)], impulse_response["verilog_outputf"][1:int(Fs/2)]); ax[2, 2].set_title("Verilog Frequency Response")
    ax[2, 3].semilogx(freqvector[1: int(Fs/2)], impulse_response["errorf"][1:int(Fs/2)]); ax[2, 3].set_title("Error in Frequency Response")


    for a in ax.flat:
        a.set_title(textwrap.fill(a.get_title(), width=28), fontsize=9)

    fig.suptitle("DSP Biquad High Pass Filter — Complete Analysis", fontsize=14)
    plt.show() 

    os.remove('hpf_sim')
    os.remove('input_hpf.txt')
    os.remove('expected_output_hpf.txt')
    os.remove('output_hpf.txt')
    shutil.rmtree('__pycache__')


if __name__ == "__main__":
    run()
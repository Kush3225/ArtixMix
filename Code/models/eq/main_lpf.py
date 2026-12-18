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
timevector = np.arange(Fs)/Fs

#Freq Axis
Numberofsamples = Fs
fstep = Fs/Numberofsamples
freqvector = np.linspace(0, (Numberofsamples-1)*fstep , Numberofsamples)


def pipeline_lpf(signal):

    FRAC_BITS = 16           #Q2.16
    scale = 2.0 ** FRAC_BITS

    #Fixed Point arthmetic
    bbin = np.array([common.to_signed(0x00014), common.to_signed(0x00028), common.to_signed(0x00014)]) / scale
    abin = np.array([common.to_signed(0x20CE5), common.to_signed(0x0F36C)]) / scale   
    
    #Real i.e. Theoretical Values of filter coefficients
    breal = np.array([0.000309354, 0.000618708, 0.000309354])
    areal = np.array([-1.9496374, 0.9508749])

    #File Names
    input_file_name = 'input_lpf.txt'
    expected_output_file_name = 'expected_output_lpf.txt'
    #Output Signals, using binary coefficients and real coefficients
    cleansigbin, cleansigreal = common.main(signal, bbin, abin, breal, areal, input_file_name, expected_output_file_name)
    error_before_write = cleansigreal - cleansigbin

    #Running The Verilog file (lpf)
    subprocess.run(
        ['vvp', 'lpf_sim'], check = True
    )


    inputdata = common.generate_array('input_lpf.txt') #Input to Verilog File
    expected_output = common.generate_array('expected_output_lpf.txt') #Output from Python Filter
    verilog_output = common.generate_array('output_lpf.txt') #Output from Verilog File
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

    # Compile the RTL module together with its matching testbench.
    subprocess.run([
        'iverilog', '-o', str(BASE_DIR / 'lpf_sim'), '-s', 'tb_lpf',
        str(RTL_DIR / 'lpf.v'), str(TB_DIR / 'tb_lpf.v')
    ], check=True, cwd=BASE_DIR)

    noisysig =  0.5*(np.sin(2*timevector*np.pi*1) + 0.15*np.random.randn(len(timevector)))
    unit_impulse = np.zeros(len(timevector))
    unit_impulse[0] = 0.99

    clean_noisy = pipeline_lpf(noisysig)
    impulse_response = pipeline_lpf(unit_impulse)


    fig, ax = plt.subplots(3, 4, figsize=(20, 12), layout="constrained")
    ax[0, 0].plot(timevector, clean_noisy["noisysig"]); ax[0, 0].set_title("Noisy input")
    ax[0, 1].plot(timevector, clean_noisy["cleansigbin"]); ax[0, 1].set_title("Filtered (normalized by DC gain), Bin")
    ax[0, 2].plot(timevector, clean_noisy["cleansigreal"]); ax[0, 2].set_title("Filtered (normalized by DC gain), Real")
    ax[0, 3].plot(timevector, clean_noisy["error_before_write"]); ax[0, 3].set_title("Error")



    ax[1, 0].plot(timevector, clean_noisy["inputdata"]); ax[1, 0].set_title("Input")
    ax[1, 1].plot(timevector, clean_noisy["expected_output"]); ax[1, 1].set_title("Expected Output")
    ax[1, 2].plot(timevector, clean_noisy["verilog_output"]); ax[1, 2].set_title("Verilog Output")
    ax[1, 3].plot(timevector, clean_noisy["time_domain_error"]); ax[1, 3].set_title("Error")



    ax[2, 0].semilogx(freqvector[1: int(Fs/2)], impulse_response["inputf"][1:int(Fs/2)]); ax[2, 0].set_title("Input Frequnecies")
    ax[2, 1].semilogx(freqvector[1: int(Fs/2)], impulse_response["expected_outputf"][1:int(Fs/2)]); ax[2, 1].set_title("Expected Frequency Response")
    ax[2, 2].semilogx(freqvector[1: int(Fs/2)], impulse_response["verilog_outputf"][1:int(Fs/2)]); ax[2, 2].set_title("Verilog Frequency Response")
    ax[2, 3].semilogx(freqvector[1: int(Fs/2)], impulse_response["errorf"][1:int(Fs/2)]); ax[2, 3].set_title("Error in Frequency Response")

    for a in ax.flat:
        a.set_title(textwrap.fill(a.get_title(), width=28), fontsize=9)

    fig.suptitle("DSP Biquad Low Pass Filter — Complete Analysis", fontsize=14)
    plt.show() 

    os.remove('lpf_sim')
    os.remove('input_lpf.txt')
    os.remove('expected_output_lpf.txt')
    os.remove('output_lpf.txt')
    shutil.rmtree('__pycache__')


if __name__ == "__main__":
    run()


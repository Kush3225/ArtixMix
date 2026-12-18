import common
import numpy as np
import matplotlib.pyplot as plt
import subprocess

#Sampling Freq
Fs = 44100

def pipeline_hpf_bpf(signal):
    #Filter Coefficients
    
    FRAC_BITS = 16           #Q2.16
    scale = 2.0 ** FRAC_BITS
    
    #Fixed Point arthmetic
    bbin = np.array([common.to_signed(0x0F9A2), common.to_signed(0x20CBC), common.to_signed(0x0F9A2)]) / scale
    abin = np.array([common.to_signed(0x20CE5), common.to_signed(0x0F36C)]) / scale   
    
    #Real i.e. Theoretical Values of filter coefficients
    breal = np.array([0.975127842, -1.950255685, 0.975127842])
    areal = np.array([-1.949636977, 0.950874393])
    
    #File Names
    input_file_name = 'input_hpf_bpf.txt'
    expected_output_file_name = 'expected_output_hpf_bpf.txt'
    #Output Signals, using binary coefficients and real coefficients
    cleansigbin, cleansigreal = common.main(signal, bbin, abin, breal, areal, input_file_name, expected_output_file_name)
    error_before_write = cleansigreal - cleansigbin

    #Running The Verilog file (hpf)
    subprocess.run(
        ['vvp', 'hpf_bpf_sim'], check = True
    )


    inputdata = common.generate_array('input_hpf_bpf.txt') #Input to Verilog File
    expected_output = common.generate_array('expected_output_hpf_bpf.txt') #Output from Python Filter
    verilog_output = common.generate_array('output_hpf_bpf.txt') #Output from Verilog File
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


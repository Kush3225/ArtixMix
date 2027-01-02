#Date - 19 - 12 - 26
#Cleaning up redundant code

import numpy as np
import matplotlib.pyplot as plt


#making the real numbers signed

def to_signed(val, bits=18):
    if val & (1 << (bits - 1)):
        val -= 1 << bits
    return val


#Making the filter
def biquad(x, b, a):
    """y[n] = b0 x[n] + b1 x[n-1] + b2 x[n-2] - a1 y[n-1] - a2 y[n-2]"""
    y = np.zeros_like(x, dtype=float)
    for n in range(len(x)):
        y[n] = b[0] * x[n]
        if n >= 1:
            y[n] += b[1] * x[n-1] - a[0] * y[n-1]
        if n >= 2:
            y[n] += b[2] * x[n-2] - a[1] * y[n-2]
    return y

#_________ Writing The outputs in binary in a file__________

Q_FRAC_BITS = 23
Q_WORD_BITS = 24

def decimal_to_q1_23(x):
    """Float -> 24-bit two's complement Q1.23 string."""
    fixed = int(round(x * (1 << Q_FRAC_BITS)))
    return format(fixed & ((1 << Q_WORD_BITS) - 1), f'0{Q_WORD_BITS}b')

def write_q1_23_file(filename, samples):
    with open(filename, 'w') as f:
        for s in samples:
            f.write(decimal_to_q1_23(s) + '\n')

Q_FRAC_BITS_16 = 15
Q_WORD_BITS_16 = 16

def decimal_to_q1_15(x):
    """Float -> 16-bit two's complement Q1.15 string."""
    fixed = int(round(x * (1 << Q_FRAC_BITS_16)))
    return format(fixed & ((1 << Q_WORD_BITS_16) - 1), f'0{Q_WORD_BITS_16}b')

def write_q1_15_file(filename, samples):
    with open(filename, 'w') as f:
        for s in samples:
            f.write(decimal_to_q1_15(s) + '\n')

def generate_array(filename):

    with open(filename, 'r') as file:
        output = [line.strip() for line in file if line.strip()]

    output = [
        int(x, 2) - (1 << 24) if x[0] == '1' else int(x, 2)
        for x in output
    ]

    output = np.array(output)/2**23

    return output


def fft(signal):

    signalf = np.abs(np.fft.fft(signal))

    return signalf

def main(noisysig, bbin, abin, breal, areal, input_file_name, exepected_output_file_name):

    cleansigbin = biquad(noisysig, bbin, abin)
    cleansigreal = biquad(noisysig, breal, areal)

    #Testing Max and Min Values 
    print("Maximum and minimum input to Filter -> ", max(noisysig), min(noisysig))
    print("Maximum and minimum output of Filter -> ", max(cleansigbin), min(cleansigbin))

    write_q1_23_file(input_file_name, noisysig)
    write_q1_23_file(exepected_output_file_name, cleansigbin)

    return cleansigbin, cleansigreal
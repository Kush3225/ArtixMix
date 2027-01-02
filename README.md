# ArtixMix

A real-time stereo sound equalizer for the Basys 3 (Artix-7) FPGA, written in Verilog, with Python reference models for checking the DSP.

**Status:** simulation only. UART input, ADC controls, the 3-band EQ and I2S output are connected in `top_module`. It has not yet been synthesized or tested on hardware.

> **Note:** the EQ does not sum flat yet. See [Known issues](#known-issues).

## Signal path

```
Laptop -> UART -> attenuator -> volume -> 3-band EQ -> I2S -> PCM5102 DAC -> TDA2025 amp -> speaker
                   (-12 dB)                  ^
                           Knobs -> MCP3208 ADC (SPI)

3-band EQ:  low-pass  (< 250 Hz)
            band-pass (250 Hz - 4 kHz)
            high-pass (> 4 kHz)
```

The DAC, amplifier and speaker are the planned hardware.

Stereo samples arrive interleaved (L, R, L, R ...). The attenuator and volume stages are shared, and each channel has its own EQ.

## Modules

All paths are inside `Code/rtl/`.

| Module | File | What it does |
|---|---|---|
| `top_module` | `top_module.v` | Connects UART, SPI, audio chain and I2S |
| `audio_chain` | `audio_chain.v` | Attenuator, volume and one EQ per channel |
| `atten` | `attenuator.v` | Widens Q1.15 to Q1.23 and applies -12 dB for headroom |
| `vol_control` | `vol_control.v` | Mute, or -6 dB to +6 dB in 1 dB steps |
| `eq_top` | `eq/eq_top.v` | 3-band EQ, each band with its own gain |
| `uart_rx` | `protocols/uart_rx.v` | 16-bit samples, low byte first, 2 Mbaud from a 100 MHz clock |
| `spi_mcp` | `protocols/spi_mcp.v` | Reads the 8 channels of an MCP3208 with a 1 MHz SPI clock |
| `i2s_pcm` | `protocols/i2s_pcm.v` | I2S output, 24-bit, 44.1 kHz, BCK = 48 fs |

`distortion/` and `common/wet_dry.v` hold work on future effects and are not used by `top_module`.

## Controls

| ADC channel | Control |
|---|---|
| 0 | Volume |
| 1 | Low band gain |
| 2 | Mid band gain |
| 3 | High band gain |

The top hex digit of each 12-bit reading sets the gain:

| Digit | Gain |
|---|---|
| `0` | Mute |
| `1`, `2` | -6 dB |
| `3` to `7` | -5 dB to -1 dB |
| `8` | 0 dB |
| `9` to `D` | +1 dB to +5 dB |
| `E`, `F` | +6 dB |

## DSP details

- **Sample rate:** 44.1 kHz
- **Audio format:** Q1.23 signed fixed point inside the chain
- **Filters:** biquad sections, transposed direct form II
- **Coefficients:** 18-bit Q2.16
- **Band-pass:** a 250 Hz high-pass followed by a 4 kHz low-pass
- **Band alignment:** the low and high bands are delayed by one extra sample to line up with the two-stage band-pass

## Repository layout

```
Code/
  rtl/            Verilog sources
  sim/tb/         Testbenches
  models/         Python reference models and plots
  script_top.py   Runs a song through top_module
  script_top2.py  Plots the top_module output
  script.py       Runs a song through audio_chain only
  script2.py      Plots the audio_chain output
Gain Sheet.xlsx   Coefficient and gain calculations
```

## Requirements

- [Icarus Verilog](https://steveicarus.github.io/iverilog/) (`iverilog`, `vvp`)
- Python 3 with `numpy`, `matplotlib`, `librosa`, `soundfile`

```bash
pip install numpy matplotlib librosa soundfile
```

## Running

Run all commands from `Code/`.

### Full design

```bash
python script_top.py     # simulate the song through top_module
python script_top2.py    # plot the result
```

The testbench sends samples over UART, models the MCP3208, decodes the I2S pin and compares both channels with a reference built from the same DSP modules. It checks the integration, not the filter maths.

- Change the clip length with `DURATION` in **both** scripts. Simulation is slow, so start with 0.1 s.
- Change the knob settings with `pot[0]` to `pot[3]` in `sim/tb/tb_top_module.v`.
- `script_top2.py` deletes the generated files, including `output.mp3`, after you close the plots.

### Audio chain only

```bash
python script.py
python script2.py
```

`script.py`, `script2.py`, `script_top2.py` and `sim/tb/tb_audio_chain.v` contain absolute Windows paths. Change them to match your clone.

The scripts pass `*.v` wildcards straight to `iverilog`, which works on Windows. On Linux, expand them with `glob` first.

### Protocol testbenches

These are self-checking.

```bash
iverilog -o uart_sim -s tb_uart_rx rtl/protocols/uart_rx.v sim/tb/tb_uart_rx.v
vvp uart_sim

iverilog -o spi_sim -s tb_spi_mcp rtl/protocols/spi_mcp.v sim/tb/tb_spi_mcp.v
vvp spi_sim

iverilog -o i2s_sim -s tb_i2s_pcm rtl/protocols/i2s_pcm.v sim/tb/tb_i2s_pcm.v
vvp i2s_sim
```

### EQ filters against the Python models

```bash
cd models/eq
python main_lpf.py    # also: main_bpf.py, main_hpf.py, eq_filters.py
```

## Known issues

- **EQ does not sum flat:** with all bands at 0 dB, the response dips by about 25 dB near 250 Hz and 4 kHz. Subtracting the band-pass in `eq_top.v` gives roughly 0 to +3 dB instead, which is better but still not flat. Linkwitz-Riley crossovers are the planned fix.
- **No saturation:** overflow wraps around instead of clipping.
- **No flow control:** there is no FIFO, so UART arrival sets the sample rate. The testbench paces itself from `lrclk`, which a real laptop cannot do.
- **Clock domains:** audio data passes from `clk` to `pclk` without synchronization, and `rst` is not synchronized to `pclk`.
- **I2S clock:** `pclk` (16.9344 MHz) is a top-level input. It still needs to be generated from the board clock.
- **UART:** a lost byte or sample can leave bytes or channels swapped until reset. The sender must leave at least one idle bit between bytes.
- **Hardware files:** there is no constraints (`.xdc`) file yet, and timing has not been checked.

## Roadmap

- [x] Connect UART input, ADC controls, EQ and I2S output in simulation
- [ ] Add a FIFO and flow control
- [ ] Synchronize the clock domains
- [ ] Add saturation
- [ ] Make the EQ bands sum flat
- [ ] Generate the I2S clock with Vivado's Clocking Wizard
- [ ] Synthesize and test on the Basys 3
- [ ] Future effects: distortion, tremolo, chorus
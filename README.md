# ArtixMix

A real-time sound equalizer on the Basys 3 (Artix-7) FPGA, written in Verilog, with Python reference models for checking the DSP.

**Status:** work in progress, simulation only. The attenuator, volume and 3-band EQ path is connected end to end. The UART, SPI and I2S modules have self-checking testbenches and are not yet connected to it.

> **Note:** the EQ does not sum flat yet. See [Known issues](#known-issues).

## Signal chain

```
16-bit audio -> -12 dB attenuator -> volume -> 3-band EQ -> 24-bit out
                (widens to 24-bit)              |- low-pass   (< 250 Hz)
                                                |- band-pass  (250 Hz - 4 kHz)
                                                '- high-pass  (> 4 kHz)
```

Planned hardware path:

```
Laptop -> UART -> FPGA chain -> I2S -> PCM5102 DAC -> TDA2025 amplifier -> speaker
                      ^
Knobs -> MCP3208 ADC -' (SPI)
```

## Modules

| Module | File (in `Code/rtl/`) | What it does | In `audio_chain` |
|---|---|---|---|
| `audio_chain` | `audio_chain.v` | Top of the current datapath | Top |
| `atten` | `attenuator.v` | Widens Q1.15 input to Q1.23 and applies -12 dB for headroom | Yes |
| `vol_control` | `vol_control.v` | Mute, or -6 dB to +6 dB in 1 dB steps | Yes |
| `eq_top` | `eq/eq_top.v` | 3-band EQ with per-band mute, or -6 dB to +6 dB in 1 dB steps | Yes |
| `uart_rx` | `protocols/uart_rx.v` | Receives 16-bit samples from a PC, low byte first, at 2 Mbaud from a 100 MHz clock | No |
| `spi_mcp` | `protocols/spi_mcp.v` | Reads the 8 channels of an MCP3208 12-bit ADC for the knobs, with a 1 MHz SPI clock from a 100 MHz clock | No |
| `i2s_pcm` | `protocols/i2s_pcm.v` | I2S serial output, 24-bit, 44.1 kHz, BCK = 48 fs; latches its input and raises `sample_req` once per channel word | No |

`Code/rtl/distortion/` and `Code/rtl/common/wet_dry.v` hold work on future effects and are not part of the equalizer.

## DSP details

- **Sample rate:** 44.1 kHz
- **Audio format:** Q1.23 signed fixed point inside the chain
- **Filters:** second-order (biquad) sections, transposed direct form II
- **Filter coefficients:** 18-bit Q2.16
- **Band-pass:** a 250 Hz high-pass followed by a 4 kHz low-pass
- **Band alignment:** the low and high bands are delayed by one sample to line up with the two-stage band-pass
- **Knob mapping:** the top 4 bits of each 12-bit ADC value select the gain step

## Repository layout

```
Code/
  rtl/          Verilog sources (eq, distortion, protocols, common)
  sim/tb/       Testbenches
  models/       Python reference models and plots
  script.py     Converts song.mp3 to samples and runs the audio chain
  script2.py    Converts the output to output.mp3 and plots it
Gain Sheet.xlsx Coefficient and gain calculations
```

## Requirements

- [Icarus Verilog](https://steveicarus.github.io/iverilog/) (`iverilog`, `vvp`)
- Python 3 with `numpy`, `matplotlib`, `librosa`, `soundfile`

```bash
pip install numpy matplotlib librosa soundfile
```

## Running

**Protocol testbenches** (self-checking, from `Code/`):

```bash
iverilog -o uart_sim -s tb_uart_rx rtl/protocols/uart_rx.v sim/tb/tb_uart_rx.v
vvp uart_sim

iverilog -o spi_sim -s tb_spi_mcp rtl/protocols/spi_mcp.v sim/tb/tb_spi_mcp.v
vvp spi_sim

iverilog -o i2s_sim -s tb_i2s_pcm rtl/protocols/i2s_pcm.v sim/tb/tb_i2s_pcm.v
vvp i2s_sim
```

**Compare the EQ filters with the Python models:**

```bash
cd Code/models/eq
python main_lpf.py    # also: main_bpf.py, main_hpf.py, eq_filters.py
```

**Process a song through the full chain:**

`script.py`, `script2.py` and `sim/tb/tb_audio_chain.v` contain absolute Windows paths. Change them to match your clone, then:

```bash
cd Code
python script.py     # processes the first 10 s of the song, in mono
python script2.py    # writes output.mp3 and shows plots
```

## Known issues

- **EQ does not sum flat:** with all controls at 0 dB, simulation shows dips of about 24 dB near 250 Hz and 4 kHz. Subtracting the band-pass output instead of adding it in `eq_top.v` changes the response to between 0 and +3 dB, which reduces the problem but is still not flat. Linkwitz-Riley crossovers are the planned fix.
- **No saturation:** the -12 dB attenuator leaves headroom for the volume and EQ boost, but any overflow wraps around instead of clipping.
- **Clocking:** `i2s_pcm` needs 16.9344 MHz, which will be generated with Vivado's Clocking Wizard. This is not set up yet.
- **UART:** no framing-error check yet, and the sender must leave at least one idle bit between bytes.

## Roadmap

- [ ] Make the EQ bands sum flat
- [ ] Add saturation
- [ ] Integrate UART input, ADC controls and I2S output
- [ ] Generate the 16.9344 MHz I2S clock with Vivado's Clocking Wizard
- [ ] Synthesize and test on the Basys 3
- [ ] Future effects: distortion (bit crush / downsample with wet-dry mix), tremolo, chorus
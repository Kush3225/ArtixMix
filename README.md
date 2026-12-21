# ArtixMix

A real-time sound equalizer on the Basys 3 (Artix-7) FPGA, written in Verilog, with Python reference models for checking the DSP.

**Status:** work in progress, simulation only. The volume and 3-band EQ path is connected end to end. The UART, SPI and I2S modules exist separately and are not yet integrated.

> **Note:** distortion and the other effects are on the future roadmap and are not part of the current equalizer.

## Signal chain

```
16-bit audio -> widen to 24-bit -> volume -> 3-band EQ -> 24-bit out
                                               |- low-pass   (< 250 Hz)
                                               |- band-pass  (250 Hz - 4 kHz)
                                               '- high-pass  (> 4 kHz)
```

## Modules

| Module | File (in `Code/rtl/`) | What it does | Integrated |
|---|---|---|---|
| `audio_chain` | `audio_chain.v` | Top of the current datapath | Top |
| `atten` | `attenuator.v` | Widens Q1.15 input to Q1.23 (unity gain) | Yes |
| `vol_control` | `vol_control.v` | Mute, or -6 dB to +6 dB in 1 dB steps | Yes |
| `eq_top` | `eq/eq_top.v` | 3-band EQ with per-band mute / ±6 dB | Yes |
| `uart_rx` | `protocols/uart_rx.v` | Receives 16-bit samples from a PC, low byte first | No |
| `spi_mcp` | `protocols/spi_mcp.v` | Reads 8 channels of 12-bit ADC data (MCP3208-style) for the knobs | No |
| `i2s_pcm` | `protocols/i2s_pcm.v` | I2S-style serial output, 24-bit, 44.1 kHz (16.9344 MHz clock) | No |

## DSP details

- **Sample rate:** 44.1 kHz
- **Audio format:** Q1.23 signed fixed point inside the chain
- **Filters:** second-order (biquad) sections, transposed direct form II
- **Filter coefficients:** 18-bit Q2.16
- **Band-pass:** a 250 Hz high-pass followed by a 4 kHz low-pass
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

**Check a single module** (from `Code/`):

```bash
iverilog -o uart_sim -s tb_uart rtl/protocols/uart_rx.v sim/tb/tb_uart.v
vvp uart_sim
```

**Compare the EQ filters with the Python models:**

```bash
cd Code/models/eq
python main_lpf.py    # also: main_bpf.py, main_hpf.py, eq_filters.py
```

**Process a song through the full chain:**

The paths in `script.py`, `script2.py` and `sim/tb/tb_audio_chain.v` are currently absolute Windows paths. Change them to match your clone, then:

```bash
cd Code
python script.py     # processes the first 10 s of the song, in mono
python script2.py    # writes output.mp3 and shows plots
```

## Known issues

- **EQ notches:** with all controls at 0 dB, simulation shows dips of about 24 dB near 250 Hz and 4 kHz. Subtracting the band-pass output instead of adding it in `eq_top.v` changes the response to between 0 and +3 dB.
- **No saturation:** boosted signals can overflow and wrap around.
- **Clocking:** `i2s_pcm` needs 16.9344 MHz, which will be generated with Vivado's Clocking Wizard. This is not set up yet.
- **UART:** no framing-error check yet.

## Roadmap

- [ ] Fix the EQ band summing and add saturation
- [ ] Integrate UART input, ADC controls and I2S output
- [ ] Generate the 16.9344 MHz I2S clock with Vivado's Clocking Wizard
- [ ] Synthesize and test on the Basys 3
- [ ] Future effects: distortion (bit crush / downsample with wet-dry mix), tremolo, chorus

# MATLAB Implementation of a LUT-Based All-Digital RF Transmitter

A MATLAB software implementation and study of the architecture described
in:

> Samuel Santos Pereira et al., "Scalable Resource Optimized LUT-Based
> All-Digital Transmitter," *IEEE Transactions on Circuits and Systems
> I: Regular Papers*, vol. 70, no. 8, August 2023.

## 1. Project objective

The project studies and implements the paper's look-up-table (LUT) based
all-digital transmitter (ADT). Instead of executing the complete
delta-sigma modulation (DSM) process for every RF sample in real time,
the design precomputes one-bit RF sequences for quantized I/Q input
combinations and stores them in a LUT. At run time, the quantized I/Q
values select the corresponding sequence.

The current work is a **MATLAB behavioural/software implementation**. It
is not yet an FPGA implementation or a complete reproduction of the
paper's laboratory measurements.

## 2. Architecture implemented

1.  Generate complex 16-QAM baseband I/Q symbols.
2.  Quantize I and Q to N available amplitude levels.
3.  For each quantized I/Q pair, generate an M-sample carrier waveform:
    -   `CW_I(n) = cos(2*pi*(fc/fs)*n)`
    -   `CW_Q(n) = sin(2*pi*(fc/fs)*n)`
    -   `SRF(n) = Iq*CW_I(n) + Qq*CW_Q(n)`
4.  Repeat the SRF waveform three times, run the second-order bandpass
    DSM, and retain the final M samples to reduce start-up transient
    influence.
5.  Store the resulting one-bit sequence in `LUT(I_index,Q_index,:)`.
6.  For each baseband symbol, read the corresponding M-sample LUT entry
    and concatenate the entries into the RF bitstream.
7.  Perform a simplified coherent I/Q recovery and calculate diagnostic
    EVM.

### Second-order bandpass DSM model

The implemented error-feedback model is:

-   `k = -2*cos(2*pi*fc/fs)`
-   `v[n] = x[n] - k*e[n-1] - e[n-2]`
-   `y[n] = +1` when `v[n] >= 0`, otherwise `-1`
-   `e[n] = v[n] - y[n]`

The corresponding NTF is `NTF(z) = 1 + k*z^-1 + z^-2`. The two stored
error states represent the two delays.

## 3. Current MATLAB implementation

### Main files

  -----------------------------------------------------------------------
  File                                Purpose
  ----------------------------------- -----------------------------------
  `gen_dsm.m`                         Generates the one-bit output of the
                                      second-order bandpass DSM.

  `gen_lut.m`                         Builds the N-by-N-by-M LUT using
                                      the DSM output sequences.

  `main_transmitter.m`                Generates 16-QAM symbols, quantizes
                                      I/Q, reads the LUT, recovers I/Q,
                                      calculates EVM, and plots results.

  `check_transmitter.m`               Checks constellation power, one-bit
                                      output range/balance, and numerical
                                      validity.

  `check_spectrum.m`                  Measures PSD at and around the
                                      selected positive and negative
                                      carrier frequencies.

  `check_iq_recovery.m`               Prints recovered I/Q values and
                                      correlation against original I/Q.

  `test_lut_symmetry.m`               Tests full-LUT inversion symmetry
                                      (previously tested at N=8).

  `test_half_lut.m`                   Tests reconstruction of the full
                                      LUT from a stored half (previously
                                      tested at N=8).

  `test_half_lut_readout.m`           Checks direct/inverted half-LUT
                                      readout (previously tested at N=8).

  `plot_lut_entry.m`                  Visualizes an individual LUT
                                      sequence.

  `PROJECT_PROGRESS.m`                Project notes/progress record;
                                      documentation, not a simulation
                                      script.
  -----------------------------------------------------------------------

The MATLAB files should be kept together in one project folder and that
folder should be added to the MATLAB path. There have been two
`main_transmitter.m` copies in MATLAB Drive; keep the project-folder
version as the authoritative copy and avoid editing the shadowed
duplicate.

## 4. Current simulation configuration and results

Current main-transmitter settings:

  Parameter                                    Current MATLAB run
  ------------------------------------ --------------------------
  RF sampling frequency, `fs`                        15.72864 GHz
  Test carrier, `fc`                                      2.4 GHz
  Samples per LUT word, `M`                                    64
  I/Q quantization levels, `N`                                128
  Number of 16-QAM symbols                                    256
  Baseband rate calculated by `fs/M`                   245.76 MHz
  LUT entries, `N*N`                                       16,384
  Samples in each LUT entry                                    64
  Total one-bit LUT capacity             1,048,576 bits = 128 KiB
  RF output samples                                        16,384
  DSM coefficient, `k`                                  -1.149107

### Measured MATLAB diagnostic results

  Metric                                                      Result
  --------------------------------------------------- --------------
  EVM against original 16-QAM symbols                         5.292%
  EVM against quantized I/Q symbols                           5.179%
  I correlation                                               0.9991
  Q correlation                                               0.9988
  Recovered symbol power                                    0.569407
  Original symbol power                                     0.578125
  Quantized symbol power                                    0.579799
  +1 output samples                                            8,203
  -1 output samples                                            8,181
  +1 output proportion                                        50.07%
  PSD at +2.4 GHz                                       -95.47 dB/Hz
  PSD at -2.4 GHz                                       -95.47 dB/Hz
  Maximum PSD in inspected ±200 MHz carrier windows     -85.44 dB/Hz
  NaN / Inf in RF output                                       0 / 0

The recovered I/Q correlations indicate that the recovered components
track the input symbols closely. The one-bit output is bounded by -1 and
+1, and no NaN/Inf values were detected.

**EVM qualification:** the current EVM is produced by a simplified
MATLAB least-squares I/Q recovery model. It is a useful internal
diagnostic, but it is not yet the same measurement chain or a directly
comparable reproduction of the paper's measured EVM. Do not claim that
the paper's EVM results have been reproduced.

**Spectrum qualification:** the reported PSD values are measurements
from the current finite-length MATLAB sequence and its current
window/FFT setup. They are not a full RF spectrum-mask or
adjacent-channel compliance test.

## 5. Comparison with the paper

  ---------------------------------------------------------------------------------
  Item                    IEEE paper              Current MATLAB work
  ----------------------- ----------------------- ---------------------------------
  Architecture            LUT-based ADT using     Behavioural LUT-based ADT model
                          bandpass DSM            

  DSM                     Second-order bandpass   Second-order bandpass
                                                  error-feedback model

  Hardware platform       Xilinx ZCU102 / XCZU9EG MATLAB software simulation only
                          FPGA                    

  RF sample rate          15.72864 Gsps           15.72864 GHz model setting

  Parallel word length    M=64                    M=64

  Baseband sampling rate  245.76 MHz (`fs/M`)     245.76 MHz (`fs/M`)

  Main quantization       N=64, 128, 256          N=128 currently run at full
  comparison                                      transmitter level

  Carrier range           0.1 to 7.62 GHz         2.4 GHz selected test point

  Modulations             16-QAM and 256-QAM      16-QAM currently implemented

  Signal rates used in    8.192, 24.576, 122.88   256 symbols in current diagnostic
  paper's tests           Msps                    run; waveform timing/receiver
                                                  model is simplified

  Maximum demonstrated    Up to 150 MHz           Not yet measured as a
  bandwidth                                       standards-compliant occupied
                                                  bandwidth

  Half-LUT                Hardware optimization,  Symmetry/reconstruction/readout
                          approximately halves    previously tested at N=8; needs
                          LUT resources           revalidation at N=128

  FPGA resources          Full LUT: 29 BRAM, 100  No FPGA resource report yet
                          LUTs; Half-LUT: 15      
                          BRAM, 46 LUTs; 0 DSPs   
                          in reported comparison  
  ---------------------------------------------------------------------------------

**Important rate distinction:** the paper's `f_bb = 245.76 MHz` is the
rate at which 64-bit LUT words are supplied to the MGT/serializer. The
paper separately reports modulated signal sample rates of 8.192, 24.576
and 122.88 Msps for its measurement cases. The current MATLAB script
labels `fs/M` as a "Baseband symbol rate"; for rigorous paper comparison
this should be renamed to "LUT word / baseband sample rate" unless the
symbol timing model is updated.

The selected 2.4 GHz carrier is a project test point within the paper's
reported carrier-agility range; it is not the paper's only carrier
frequency.

## 6. Half-LUT work completed so far

The symmetry tests previously demonstrated, for the N=8 test case, that
the lower half can be reconstructed from the upper half using mirrored
I/Q addressing and output-bit inversion. The full and half-LUT readout
test produced identical output sequences for the test cases.

This is a **proof-of-concept validation at N=8**, not yet a demonstrated
N=128 half-LUT hardware implementation. The next step is to repeat the
symmetry and reconstruction tests with N=128 and verify the memory
reduction in the actual LUT representation.

## 7. Remaining work / roadmap

### Phase A --- strengthen MATLAB validation

-   Re-run the Half-LUT symmetry and readout tests at N=128.
-   Add a controlled `N = 64, 128, 256` comparison using identical test
    vectors and receiver settings.
-   Record LUT bit capacity, MATLAB memory use, EVM, I/Q correlation,
    and PSD for each N.
-   Correct/clarify the baseband-rate and symbol-rate definitions in the
    simulation.
-   Improve the receiver/EVM measurement chain so results can be
    compared fairly with the paper.
-   Reproduce carrier sweeps across selected points in the paper's
    0.1--7.62 GHz range.

### Phase B --- modulation and bandwidth tests

-   Add 256-QAM generation and recovery.
-   Test paper-relevant modulation/sample-rate cases, including 8.192,
    24.576 and 122.88 Msps.
-   Measure occupied bandwidth and EVM with a consistent measurement
    method.
-   Compare the results with the paper's figures and stated performance
    observations.

### Phase C --- hardware-oriented implementation

-   Convert the one-bit LUT representation into a compact synthesizable
    memory format.
-   Implement address generation, Half-LUT address/output inversion, and
    serialization logic in RTL.
-   Simulate the RTL and verify it against the MATLAB reference model.
-   Synthesize and report BRAM, LUT, FF, DSP, timing and clock-rate
    requirements.
-   Target an FPGA platform and validate the serial RF bitstream with
    suitable measurement equipment, if hardware access is available.

## 8. Suggested GitHub repository structure

``` text
RF_All_Digital_Transmitter/
├── README.md
├── matlab/
│   ├── gen_dsm.m
│   ├── gen_lut.m
│   ├── main_transmitter.m
│   ├── check_transmitter.m
│   ├── check_spectrum.m
│   ├── check_iq_recovery.m
│   ├── test_lut_symmetry.m
│   ├── test_half_lut.m
│   ├── test_half_lut_readout.m
│   └── plot_lut_entry.m
├── results/
│   ├── current_run_summary.txt
│   └── figures/
└── presentation/
    └── project_progress.pptx
```

Only add files that actually exist in your MATLAB project. Add
screenshots/plots from MATLAB to `results/figures/` when available.

## 9. How to run

1.  Open MATLAB and set the Current Folder to the project directory.
2.  Add the project folder to the MATLAB path.
3.  Run `main_transmitter`.
4.  Run `check_transmitter`, `check_spectrum`, and `check_iq_recovery`
    after the main script has populated the workspace.
5.  Run the Half-LUT test scripts separately when validating the
    symmetry implementation.

## 10. Reference

S. S. Pereira, L. F. Almeida, R. F. Cordeiro, A. S. R. Oliveira, P. P.
Monteiro, and N. B. Carvalho, "Scalable Resource Optimized LUT-Based
All-Digital Transmitter," *IEEE Transactions on Circuits and Systems I:
Regular Papers*, vol. 70, no. 8, pp. 3212--3222, Aug. 2023.

------------------------------------------------------------------------

**Project status:** MATLAB behavioural implementation in progress. The
current N=128 / M=64 / 2.4 GHz / 16-QAM run is successful. Paper-level
comparison, N sweep, 256-QAM, robust EVM/measurement matching, and FPGA
implementation remain future work.

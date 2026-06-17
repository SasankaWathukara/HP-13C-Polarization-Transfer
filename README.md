# <sup>13</sup>C-to-<sup>1</sup>H Polarization Transfer Kinetic Model

This repository contains the minimal working MATLAB code and datasets accompanying the manuscript:  
**"Simultaneous dual-nuclei detection uncovers polarization leakage in hyperpolarized [1-<sup>13</sup>C]pyruvate via <sup>13</sup>C-to-<sup>1</sup>H magnetization transfer"**

## Overview
This code performs a two-pool kinetic model fit to quantify the magnetization transfer rate (k) from hyperpolarized <sup>13</sup>C nuclei to the solvent <sup>1</sup>H reservoir. By leveraging simultaneous time-resolved <sup>13</sup>C/<sup>1</sup>H MR spectroscopy, this pipeline isolates the exchange-mediated polarization leakage from the intrinsic spin-lattice relaxation (T<sub>1</sub>).

## Repository Structure

```text
├── Sample_data/
│   ├── H2O_pH_1.63.mat
│   ├── H2O_pH_7.03.mat
│   ├── D2O_pH_4.38.mat
│   └── D2O_pH_7.68.mat
├── fit_polarization_transfer.m   # Core algorithmic function (Non-linear LS fit)
├── Kinetic_Model.m               # Main executable script
└── README.md
```
## Requirements
- MATLAB (Tested on R2024a)
- Optimization Toolbox (Required for lsqcurvefit in the kinetic modeling)

## Usage Instructions
1. Open the `Kinetic_Model.m` script in MATLAB.
2. In the "LOAD EXTRACTED DATA" section, the script is set to load `H2O_pH_1.63.mat` by default. To analyze a different dataset, change the filename to match another file in the `Sample_data/` folder.
3. Run the script.

## Expected Output
Upon successful execution, the script will output the calculated kinetics directly to the MATLAB Command Window:
- Polarization Transfer Rate (k) in s<sup>-1</sup>
- Water Apparent T<sub>1</sub> in seconds

It will also generate a plot overlaying the measured proton data points with the fitted two-pool kinetic model curve.
______________________________________________________________________________

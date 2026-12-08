# EstimationDSP | Spectral Analysis

**Non-parametric power spectral density estimation for stochastic signals.**

A MATLAB / GNU Octave project comparing three classical spectral estimators against the analytical spectrum of a resonant autoregressive process. Developed in the Stochastic Modelling and Analysis module at IMT Atlantique.

## Overview

The experiment generates Gaussian white noise and filters it through a stable AR(2) system. The theoretical PSD provides a controlled reference for measuring spectral resolution, bias and variance.

$$H(z)=\frac{1}{1+1.4z^{-1}+0.981z^{-2}}$$

$$S_y(\nu)=\sigma_b^2|H(e^{j2\pi\nu})|^2$$

The conjugate poles have magnitude approximately 0.99045, producing two narrow resonances near **±0.375 cycles/sample**.

![Two-sided spectral estimates](assets/ar2_spectra.svg)

*Numerical illustration generated independently using the same estimator definitions (JavaScript simulation, seed 42). The MATLAB/Octave script exports its own figures when run.*

## Spectral estimators

| Method | Implementation | Main trade-off |
| --- | --- | --- |
| Correlogram | Biased autocorrelation, Hann lag window, FFT | Lower variance, broader peaks |
| Periodogram | Squared FFT magnitude divided by N | High frequency resolution, high variance |
| Smoothed periodogram | Circular convolution with a five-point kernel | Reduced fluctuations, resolution loss |

The lag window retains delays from -16 to +16. The smoothing kernel is [0.1, 0.2, 0.4, 0.2, 0.1]. All spectra are two-sided; dB conversion is used only for visualization.

## Statistical experiment

1,000 independent AR(2) realizations are generated for each sample size (128, 256, 512 and 1024). An initial 1,500-sample transient is discarded. Bias and sample variance are evaluated at the frequency bin nearest the theoretical resonance (0.375 cycles/sample for all four sizes).

The experiment illustrates the bias-variance trade-off: a fixed lag window reduces variance as N grows but retains smoothing bias; the raw periodogram is asymptotically unbiased but not consistent. A fixed five-bin smoothing kernel reduces variance without making the estimator consistent.

### Example Monte Carlo results

Independent numerical reproduction (1,000 trials per size). Bias is normalized by the analytical PSD at 0.375; variance by its square. These are not outputs from an Octave execution.

| N | Correlogram bias | Raw bias | Smoothed bias | Correlogram variance | Raw variance | Smoothed variance |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 128 | -0.931 | -0.587 | -0.809 | 0.002 | 0.159 | 0.026 |
| 256 | -0.925 | -0.338 | -0.655 | 0.002 | 0.453 | 0.076 |
| 512 | -0.928 | -0.174 | -0.487 | 0.001 | 0.678 | 0.126 |
| 1024 | -0.927 | -0.123 | -0.292 | 0.001 | 0.803 | 0.178 |

## Run locally

Requires GNU Octave or MATLAB with basic numerical and plotting functions. No external data or signal-processing toolbox is needed.

```bash
git clone https://github.com/VictorMineto/EstimationDSP.git
cd EstimationDSP
octave TP1.m
```

Alternatively, open TP1.m in the Octave or MATLAB editor and run it. The script creates the results directory with PNG figures and a CSV containing sample size, three biases and three variances (in table order above).

## Repository layout

| File | Purpose |
| --- | --- |
| TP1.m | End-to-end experiment and plots |
| Initbruit.m / Initsignal.m | Gaussian noise and AR filtering |
| Gain_Filtre.m | Analytical PSD on the FFT grid |
| Correlo.m | Lag-window spectral estimator |
| Periodo.m / Periodolisse.m | Raw and smoothed periodograms |
| BiaisVar.m | Monte Carlo statistics |

## Reproducibility

The main script uses a fixed random seed. Nonpositive correlogram values are omitted from logarithmic plots but retained for statistical calculations. The project covers questions 2–4 (Monte Carlo study) of the original practical; the three-sinusoid extension is not included.

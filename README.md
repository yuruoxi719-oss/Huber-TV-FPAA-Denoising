# Constrained Huber-TV denoising and FPAA realization

Research data and MATLAB code for *Constrained Huber-TV Image Denoising via an Accelerated Primal–Dual Projection Neurodynamic Approach: FPAA Realization and Validation*.

Ruoxi Yu, Heran Chen, You Zhao, Xing He, Hong Liu, Yanqi Yuan, and Hongsong Wen

The study examines how an accelerated primal–dual projection approach can be implemented on field programmable analog arrays (FPAAs). The hardware measurements characterize a scalar optimization circuit and its autonomous TIME generator. The image experiments use MATLAB to study a constrained Huber total variation objective. They compare denoising accuracy and integration work under fixed and exponential time scaling.

## Reproduce the reported metrics

Use **MATLAB R2025a** with **Image Processing Toolbox**. Extract the release, open the directory containing `verify_dataset.m` in MATLAB and run

```matlab
verify_dataset
```

The function reads the saved trajectories, fits the TIME waveforms and recomputes the image metrics. It checks the results against the supplied tables. It does not integrate differential equations, iterate the reference solvers or generate noise. No FPAA board or circuit design software is needed to read the records.

For independent checks, run any of the following commands from the same directory.

```matlab
addpath('benchmarks')
check_benchmarks
addpath('hardware')
check_hardware
addpath('images')
check_images
```

The first two checks use only the files in this release. For the image checks, MATLAB must be able to find the original MathWorks examples `cameraman.tif`, `coins.png` and `fabric.png` from the R2025a Image Processing Toolbox. These third party images are excluded from the release. To specify their directory explicitly, run

```matlab
verify_dataset(fullfile(matlabroot,'toolbox','images','imdata'))
```

[Image sources](images/sources.csv) lists the SHA-256 digests, original dimensions and inclusive crop coordinates, starting at 1. If a digest differs, use the matching source file. The CSV summaries and residual traces can be read without the example images.

## Data guide

| Paper | Files | Contents |
| --- | --- | --- |
| Figures 4–6 and 11 | [benchmarks](benchmarks/) | Scalar and two dimensional trajectories, solver comparisons and vector fields |
| Figures 7–8 and Table 2 | [simulation](hardware/simulation/), [measurements](hardware/measurements/), [state statistics](hardware/statistics/table2_states.csv) | Circuit simulation, separate oscilloscope captures and final window statistics |
| Figures 9–10 and Tables 3–5 | [TIME fits](hardware/statistics/time_fits.csv), [comparison](hardware/statistics/table4_comparison.csv) | Three simulated gains and three physical measurements at gain 0.8 |
| Figures 12–13 and Tables 6–7 | [metrics](images/metrics.csv), [endpoints](images/endpoints.mat), [sources](images/sources.csv) | Noisy observations, FISTA and projected gradient (PG) reference metrics, solution errors and image quality |
| Figures 12 and 14 and Table 8 | [runs](images/runs.csv), [traces](images/traces/), [attainment](images/attainment.csv) | Solver tolerances, residual samples, sustained accuracy and complete interval evaluation counts |

### Low dimensional benchmarks

The scalar files give `ode45` trajectories from all zero and all one initial states in the order `[x,z,lambda,y]`. The equilibrium is `[0,0,0,-1]`. The comparison files contain both solver solutions on a grid of 0.001 over [0,10]. The primary relative and absolute tolerances are 1e-8 and 1e-10. The two dimensional files use `[x1,x2,z1,z2,lambda,y]` with zero initialization and equilibrium `[-2,1,-2,1,0,-3]`. The differences are `ode45` minus `ode15s` on a grid of 0.001 over [0,6] at tolerances 1e-6 and 1e-9. Model time is dimensionless. D2 is the Euclidean discrepancy between the two solutions.

### Circuit data

The simulation files are AnadigmDesigner2 exports with time in seconds and voltages in volts. Channels 1 to 4 in `scalar.csv` correspond to z, y, lambda and x. The TIME simulations use channel 1.

The four physical state records were acquired **separately**, without a common reset or acquisition time reference. Each oscilloscope file gives the sample increment in seconds in column 5 of row 2. Rows 3 onward contain the sample index and channel voltages. The signal is CH1 minus CH2. Each state record contains 1,400 samples. Use the final 140 for the mean, sample standard deviation and peak to peak amplitude.

[The hardware check](hardware/check_hardware.m) detects the TIME origin at the first centered five point median above 0.75 V. It fits an exponential to raw voltages above 1 V and at most 2 V after that origin, including time zero. The plateau voltage is the median of the final 10% of raw samples. At onset the detection median lies within 0.1 V of this level and at least 99% of the remaining medians, including that sample, lie in the same band. Times marked `us` are microseconds and rates marked `s_inv` are inverse seconds.

### Numerical image experiments

[Configuration](images/config.json) and [core functions](images/core/) specify the objective, gradient, projections, state equations and reference updates. The 64 × 64 crops use a common saved Gaussian noise array with standard deviation parameter 25/255. Fabric is converted to grayscale before scaling by 1/255. The separate 8 × 8 synthetic input and noise are included. Each noise array already includes its scale.

The MAT file stores solution errors relative to the clean input, small rounding corrections where needed, and the final inequality multipliers. [The loader](images/load_image_case.m) reconstructs the unmodified endpoints from the local reference images and these errors. To inspect the Cameraman solution, run

```matlab
addpath('images')
[clean,b,U0,x,lambda,cfg] = load_image_case('cameraman');
restored = reshape(x.cameraman_exp,size(clean));
imshow([clean,reshape(b,size(clean)),restored],[0 1])
```

The observation `b` is unclipped. The initial x and z are clipped to [0,1], with zero dual states. PSNR and SSIM use a peak and dynamic range of 1. Reported gains are relative to the noisy observation. The FISTA solution defines the optimization reference. The PG estimate provides an independent comparison.

The [reference history directory](images/references/) contains a separate CSV for each of the two methods on Cameraman, Coins and Fabric. Each history starts at iteration zero with the clipped observation. Both methods use a step size of 1/17. The columns give the iteration index, objective value, normalized projected gradient residual (`ropt`) and maximum box violation (`feas`). The last row corresponds to the same image and method in [metrics.csv](images/metrics.csv). To inspect a history without the original image, run

```matlab
T = readtable(fullfile('images','references','cameraman_FISTA.csv'));
T([1 end],:)
```

Six primary integrations use `ode15s` at relative and absolute tolerances 1e-7 and 1e-9. A separate Cameraman comparison uses 1e-8 and 1e-10. Each trace has 2,001 samples over [0,20]. The common thresholds on `ropt` and `feas` are 1e-4 and 1e-6. The strict joint thresholds on `ropt`, `feas` and `relative_reference_error` are 1e-6, 1e-6 and 1e-5. The start of the final uninterrupted qualifying segment is `t_s`. NA indicates no such segment or an inapplicable count. RHS evaluations cover the full interval.

## Citation and integrity

Please cite the version used in your work. [CITATION.cff](CITATION.cff) records the seven creators in manuscript order. [SHA256SUMS](SHA256SUMS) lists the checksums of all research files and verification scripts.

## Licensing

[CC BY 4.0](LICENSES/CC-BY-4.0.txt) covers the research data and documentation. The [MIT License](LICENSES/MIT.txt) covers the MATLAB code. See [license terms by file type](LICENSE.md) for details.

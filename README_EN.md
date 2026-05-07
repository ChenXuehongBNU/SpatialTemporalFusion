# SpatialTemporalFusion

An ENVI/IDL toolkit for spatiotemporal image fusion, including four commonly used fusion algorithms:

- STARFM
- ESTARFM
- FSDAF
- Fit-FC

This repository was organized from the `blending-code1-2.zip` package you provided. The original usage notes are from the Chen Lab page:
[Spatiotemporal Fusion Tool Collection](https://www.chen-lab.club/?page_id=18952&post_type=products)

## Repository Contents

This repository currently includes the following IDL source files:

- `spatiotemporalblending.pro`: main GUI and workflow controller
- `starfm_fileinput.pro`: STARFM implementation
- `estarfm_fast.pro`: ESTARFM implementation
- `fsdaf_fileinput.pro`: FSDAF implementation
- `fitfc_fileinput.pro`: Fit-FC implementation
- `Cutimages.pro`: preprocessing for cropping, reprojection, and resampling
- `getdata.pro`: helper routine for reading images

## Overview

According to the original documentation, this toolkit is developed in IDL and integrates the following methods:

- STARFM (Gao et al., 2006)
- ESTARFM (Zhu et al., 2010)
- FSDAF (Zhu et al., 2016)
- Fit-FC (Wang et al., 2018)

Main updates in version 1.2 include:

- a built-in image cropping and preprocessing module
- automatic reprojection, resampling, and cropping
- corrected geographic metadata in output images

## Requirements

- ENVI + IDL Classic
- remote sensing images that can be read correctly by ENVI

The original page suggests running the compiled `spatiotemporalfusion1.2.sav` file from the ENVI Classic `save_add` directory. This repository provides the `.pro` source code instead, so it is better suited for direct compilation and execution in an IDL/ENVI environment.

## How to Run

Based on the original instructions and the source code, the typical workflow is:

1. Put the `.pro` files in a directory accessible to ENVI/IDL.
2. Open ENVI + IDL.
3. Compile the required `.pro` files in the IDL console, or make sure they are available in the current IDL path.
4. Run the main program in the IDL console:

```idl
spatiotemporalblending
```

5. In the GUI:
   - import the coarse-resolution image time series first
   - select one coarse-resolution image from the left list
   - add the matching fine-resolution image for that date to form a pair
   - choose a fusion method
   - fill in the parameters
   - select an output directory
   - click `Run`
6. When the IDL console prints `finished!`, the workflow is complete.

## Input Data Requirements

### Pairing Requirements

- STARFM, FSDAF, and Fit-FC require 1 coarse/fine reference pair, plus at least 1 coarse-resolution image at the prediction date.
- ESTARFM requires 2 coarse/fine reference pairs, plus at least 1 coarse-resolution image at the prediction date.

### Spatial Requirements

According to the original notes:

- the coarse-resolution image should spatially cover the fine-resolution image
- if geographic projection information is available, the program will try to automatically crop, reproject, and resample the inputs
- if projection information is missing, users must ensure that the row/column ratio between coarse and fine images is a strict integer factor

### Format Suggestions

- use formats that ENVI can read reliably
- if TIFF input is unstable, convert it to ENVI standard format first
- avoid non-ASCII paths when possible

## Parameter Suggestions

The original documentation gives the following empirical settings as a starting point:

- `Number of Classes`: usually 5-7; STARFM may use a larger value such as 25
- `Number of Similar Pixels`: usually `R * 1.5`, rounded up, where `R` is the coarse-to-fine resolution ratio
- `Window size (half width)`: usually `(R * 1.5) / 2`, rounded up
- `Min value / Max value`: set according to the data range, for example `0-1` or `0-255`

Example:

- if the coarse-to-fine resolution ratio is 8, then:
  - `Number of Similar Pixels` can start from 12
  - `Window size (half width)` can start from 6

## Common Issues

### 1. `Add Fine Image` does nothing

You must first select one coarse-resolution image from the left list, then click `Add Fine Image`.

### 2. Console message: `No coarse images require downscale`

This usually means there is no coarse-resolution image provided for prediction. Check whether:

- at least one coarse-resolution image for prediction has been added in addition to the reference pair(s)
- for ESTARFM, two reference pairs have been provided and the total number of coarse-resolution images is at least three

### 3. Error: `Result dimensions must be integer factor of original dimensions`

This usually means the row/column ratio between the coarse and fine images is not a strict integer factor. For Landsat-MODIS use cases, a common approach is to resample MODIS to resolutions such as 240 m, 480 m, 960 m, or 990 m first, then verify that the image dimensions also satisfy the integer-ratio requirement.

### 4. No output or unexpected output

Check the following first:

- whether the input files open correctly in ENVI
- whether the data type, number of bands, and storage layout are valid
- whether the file paths contain non-ASCII characters
- whether the console shows any read or preprocessing errors

## References

1. Gao, F., Masek, J., Schwaller, M., Hall, F. On the blending of the Landsat and MODIS surface reflectance: Predicting daily Landsat surface reflectance. IEEE Transactions on Geoscience and Remote Sensing, 2006, 44: 2207-2218.
2. Zhu, X., Chen, J., Gao, F., Chen, X., Masek, J. G. An enhanced spatial and temporal adaptive reflectance fusion model for complex heterogeneous regions. Remote Sensing of Environment, 2010, 114: 2610-2623.
3. Zhu, X., Helmer, E. H., Gao, F., et al. A flexible spatiotemporal method for fusing satellite images with different resolutions. Remote Sensing of Environment, 2016, 172: 165-177.
4. Wang, Q., Atkinson, P. M. Spatio-temporal fusion for daily Sentinel-2 images. Remote Sensing of Environment, 2018, 204: 31-42.
5. Zhou, J., Chen, J., Chen, X., Zhu, X., Qiu, Y., Song, H., Rao, Y., Zhang, C., Cao, X., Cui, X. Sensitivity of six typical spatiotemporal fusion methods to different influential factors: A comparative study for a normalized difference vegetation index time series reconstruction. Remote Sensing of Environment, 2021, 252: 112130.

## Note

This repository is a cleaned and documented backup of the existing ENVI/IDL source code, intended to make the code easier to preserve, share, and document on GitHub. For algorithmic details and original usage guidance, please refer to the original source code and the original project page.

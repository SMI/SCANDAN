# Synthetic Data

## Synthetic clinical data

## Synthetic DICOM files

First create the anonymised DICOM files using CTP. Then replace the real identifiers with synthetic ones, but use an algorithm so that consistency is preserved.

```
./synth_dicom.py [-C] -i input_dir -o output_dir
# Only use -C if you need to turn off compression for some reason
```

An example test script which calls that is `synth_dicom.sh`

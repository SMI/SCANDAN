# Synthetic Data

Creation of synthetic data for researchers to test their software.

For operation inside the NSH see `/mnt/smi-fs01-nfs/analyses/synthetic_data`

## Synthetic clinical data

Use the tool from https://github.com/BehaviouralInsights/BIT-ADRUK-synthetic-data-tool

```
git clone https://github.com/BehaviouralInsights/BIT-ADRUK-synthetic-data-tool
cd BIT-ADRUK-synthetic-data-tool
pip install nbconvert
jupyter-nbconvert --to python BIT_+_ADR_UK_synth_data.ipynb
head -10000 RGO.csv > RGO_10000.csv
python3 BIT_+_ADR_UK_synth_data.py RGO_10000.csv
```

Notes:
* You may need to change `file_path = ""` into `file_path = sys.argv[1]`
* You may need to change `np.nan` into `np.NaN`

To use custom UID values:
```
456a457,466
>     elif(x.name.endswith('dicomuid')):
>         new_col = ['1.2.345.%d.%d' % (random.randint(10000,99999),random.randint(10000,99999)) for i in range(nrow)]
>         new_col = pd.Series(new_col)
>         return new_col
>     # 6. random dicom SR filename
>     elif(x.name.endswith('dicomSRanonfilename')):
>         new_col = ['SR.1.2.345.%d.%d-an.dcm' % (random.randint(10000,99999),random.randint(10000,99999)) for i in range(nrow)]
>         new_col = pd.Series(new_col)
>         return new_col
>     # 7. If no type applies, return error message
557,558c567,578
< 
< # original_data = original_data.rename({"column_to_be_renamed1":"new_column_name1","column_to_be_renamed2":"new_column_name2"}, axis='columns') 
---
> custom_column_names = {} # e.g. {"col1_type1":"col1_newtype1",etc}
> for colname in new_column_names:
>     if colname.startswith('StudyInstanceUID_'):
>         custom_column_names.update( { colname: 'StudyInstanceUID_dicomuid' } )
>     if colname.startswith('SeriesInstanceUID_'):
>         custom_column_names.update( { colname: 'StudyInstanceUID_dicomuid' } )
>     if colname.startswith('SOPInstanceUID_'):
>         custom_column_names.update( { colname: 'StudyInstanceUID_dicomuid' } )
>     if colname.startswith('Filename_'):
>         custom_column_names.update( { colname: 'StudyInstanceUID_dicomSRanonfilename' } )
> if custom_column_names:
>     original_data = original_data.rename(custom_column_names, axis='columns') 

```

Other changes:
```
140,145d143
< # Specify a limit on number of rows to read from CSV files
< max_csv_rows = 100000
< # Date columns in the format YYYYMMDD might be mistaken for integers.
< # If they are within this range they will be converted to dates:
< EARLIEST_YYYYMMDD = 19200101
< LATEST_YYYYMMDD = 20260101
163c161
<         return pd.read_csv(x, nrows=max_csv_rows) 
---
>         return pd.read_csv(x) 
194c192
<         pd.to_datetime(x, format='mixed', dayfirst=True)
---
>         pd.to_datetime(x)
241,242d240
<         if (x.min() > EARLIEST_YYYYMMDD) and (x.max() < LATEST_YYYYMMDD) and (check_if_datetime(x)):
<             return "datetime"
276c276
< def generate_datetime(min_time, max_time, to_floor = None):
---
> def generate_datetime(min_time, max_time):
280,281d279
<     if to_floor:
<         return random_date.floor(to_floor)
356,357c355,356
<         if is_integer:
<             new_col = new_col.round(decimals=0)
---
>         #if (is_integer == True):
>         #    new_col = new_col.astype(int)
370c369
<             new_col = new_col.astype(pd.Int64Dtype(), errors='ignore')
---
>             new_col = pd.to_numeric(new_col, errors='coerce', downcast='signed' )
377,378c376,377
<         x = pd.to_datetime(x.apply(str), errors = 'coerce')
<         #b) check whether it's date, time or datetime, and has nanoseconds
---
>         x = pd.to_datetime(x, errors = 'coerce')
>         #b) check whether it's date, time or datetime
380,382d378
<         no_ns = x.astype('datetime64[s]')
<         just_seconds = just_time.equals(no_ns.dt.time)
<         to_floor = 's' if just_seconds else None
396c392
<         new_col = [generate_datetime(min_time = t1, max_time = t2, to_floor=to_floor) for i in range(nrow_non_NA)]
---
>         new_col = [generate_datetime(min_time = t1, max_time = t2) for i in range(nrow_non_NA)]
576,579c577,578
< # Replace nulls/NaNs with string (now done in to_csv)
< #original_data.replace(np.nan, null_string, inplace = True)
< for column in original_data.columns:
<     original_data[column] = original_data[column].astype(object).replace(np.nan, null_string)
---
> # Replace nulls/NaNs with string
> original_data.replace(np.nan, null_string, inplace = True)
589c588
< original_data.to_csv(data_location + '.csv', index = False, na_rep = null_string)
---
> original_data.to_csv(data_location + '.csv', index = False)
```


### SMR01

The CSV file should look like:
```
"eupi","record_id","sex","age","date_of_birth","ethnicity_code","marital_status","admission_date","admission_type","admission_reason","admission_transfer_from","admission_transfer_from_loc","location","main_condition","other_condition_1","other_condition_2","other_condition_3","other_condition_4","other_condition_5","speciality","significant_facility","management_of_patient","patient_category","ready_for_discharge_date","discharge_date","discharge_type","discharge_transfer_to","discharge_transfer_to_location","length_of_stay","main_operation","date_of_main_operation","other_operation_1","date_of_other_operation_1","other_operation_2","date_of_other_operation_2","other_operation_3","date_of_other_operation_3","inpatient_daycase_identifier","cis_marker","gp_practice_code","hbres_2014","hbtreat_2014","postcode","episode_marker","simd2020_sc_decile","simd2016_sc_decile","simd2012_sc_decile","simd2009_sc_decile","simd2006_sc_decile","simd2004_sc_decile","ur8_2003_2004","ur8_2005_2006","ur8_2007_2008","ur8_2009_2010","ur8_2011_2012","ur8_2013_2014","ur8_2016"
```

### SMR06

The CSV file should look like:
```
"eupi","record_id","sex","ethnicity_code","date_of_birth","age_incidence","age_death","date_of_death","cause_1","cause_2","cause_3","cause_4","death_certificate_initiated","death_certificate_only","date_of_reg","incidence_date","side","icd10s_cancer_site","icdo2_icdo2","type_icdo","morph_morphology","type_icdo3","grade_classification","grade_cell_type","mvb_diag","hist_ver","method_1st_detection","stage_clinical_t","stage_clinical_n","stage_clinical_m","stage_pathologic_t","stage_pathologic_n","stage_pathologic_m","clinical_extent_of_disease","stage_colorectal","stage_figo_after_surgery","stage_figo_before_surgery","tumour_size","nodes_examined","no_of_nodes_examined","positive_nodes","no_positive_nodes","surgery","date_1st_surgery","ref_to_rad","treated_with_rad","rad_to_primary","rad_to_mets","rad_other","date_1st_rad","chemo","date_1st_chemo","horm_therapy","date_1st_horm","other_therapy","date_1st_other_therapy","vital_status","embarkation_date","her2","progesterone_receptor_status","erstatus","grade_cell_type_minor","gleason_major","grade_cell_type_tertiary","transformation_date","transformation_icd10","transformation_icdo3","case_refno","treatment_protocols","therapy_objectives","melanoma_skin_breslow_size","melanoma_skin_clarks_level","death_out_of_scotland","microinvasive","hbres_2014","hbdiag_2014","hbsurg_2014","hbrad_2014","hbchemo_2014","hbhorm_2014","hboth_2014","hbgp_2014","postcode","hosp_gp_diag","simd2020_sc_decile","simd2016_sc_decile","simd2012_sc_decile","simd2009_sc_decile","simd2006_sc_decile","simd2004_sc_decile","ur8_2003_2004","ur8_2005_2006","ur8_2007_2008","ur8_2009_2010","ur8_2011_2012","ur8_2013_2014","ur8_2016","type_other_therapy"
```

### Deaths

The CSV file should look like this:
```
"eupi","record_id","sex","age","date_of_birth","ethnicity_code","marital_status","date_of_death","institution","post_mortem_indicator","underlying_cause_of_death","cause_of_death_code_0","cause_of_death_code_1","cause_of_death_code_2","cause_of_death_code_3","cause_of_death_code_4","cause_of_death_code_5","cause_of_death_code_6","cause_of_death_code_7","cause_of_death_code_8","cause_of_death_code_9","hbres_2014","hbloc_2014","postcode","simd2020_sc_decile","simd2016_sc_decile","simd2012_sc_decile","simd2009_sc_decile","simd2006_sc_decile","simd2004_sc_decile","ur8_2003_2004","ur8_2005_2006","ur8_2007_2008","ur8_2009_2010","ur8_2011_2012","ur8_2013_2014","ur8_2016"
```

### RGO

The CSV file should look like this:
```
id,StudyInstanceUID,Report,SeriesInstanceUID,Filename,Scantype,study,nocontent,html,justclinhist,otherbodypart,move-art,T1,T2,FLAIR,DWI,SWI,GRE,STIR,SWAN,Routine,Ischaemic_stroke_deep_recent,Ischaemic_stroke_deep_old,Ischaemic_stroke_cortical_recent,Ischaemic_stroke_cortical_old,Ischaemic_stroke_underspecified,Haemorrhagic_stroke_deep_recent,Haemorrhagic_stroke_deep_old,Haemorrhagic_stroke_lobar_recent,Haemorrhagic_stroke_lobar_old,Haemorrhagic_stroke_underspecified,Stroke_underspecified,Tumour_meningioma,Tumour_metastasis,Tumour_glioma,Tumour_other,Small_vessel_disease,Atrophy,Subdural_haematoma,Subarachnoid_haemorrhage_aneurysmal,Subarachnoid_haemorrhage_other,Microbleed_deep,Microbleed_lobar,Microbleed_underspecified,Haemorrhagic_transformation
```



## Synthetic DICOM files

First create the anonymised DICOM files using CTP. Then replace the real identifiers with synthetic ones, but use an algorithm so that consistency is preserved.

```
./synth_dicom.py [-C] -i input_dir -o output_dir
# Only use -C if you need to turn off compression for some reason
```

An example test script which calls that is `synth_dicom.sh`

If you want to create a new DICOM dataset from images which exist outside the
NSH then you need to know which DICOM tags would be present in NSH images,
and that is controlled by a script that is used by CTPAnonymiser.

You can see which DICOM tags are allowed and which are rejected in the script:
https://git.ecdf.ed.ac.uk/SMI/deploy/-/blob/main/templates/nsh/envs/prod/ctp.config.xml.j2
(was https://github.com/SMI/service-playbooks/blob/main/roles/home_dir/templates/ctp-whitelist.xml)

You can simulate CTP a bit easier using the Python script:
https://git.ecdf.ed.ac.uk/SMI/service/-/blob/main/programmes/swarm/scripts/ctp-in-python/ctp.py

The expected directory hierarchy is `Study/Series/SOP-an.dcm`. The actual archive
stores `YYYY/MM/DD/Accession/Study/Series/SOP`. The S3 service stores symlinks
`bucket/Study/Series -> Project/Extraction/Study/Series`

You can recreate a directory hierarchy using the script
https://git.ecdf.ed.ac.uk/SMI/service/-/tree/main/programmes/swarm/scripts/fastMRI

You can create a fake S3 service using
https://git.ecdf.ed.ac.uk/SMI/service/-/tree/main/programmes/swarm/scripts/s3


### Example DICOM tags

Here are two examples of images after they have been anonymised by CTP:

An old extraction retained the following tags (Note there are some Private tags!):
```
{
  "SpecificCharacterSet": [ "ISO_IR 192" ],
  "ImageType": [ "ORIGINAL", "PRIMARY", "AXIAL", "CT_SOM5 SPI" ],
  "SOPClassUID": [ "1.2.840.10008.5.1.4.1.1.2" ],
  "StudyInstanceUID": [ "X101102275343983052062321144825162413886" ],
  "SeriesInstanceUID": [ "X186157357827254511683079438002006990752" ],
  "SOPInstanceUID": [ "X305479545995955296785756505432250705971" ],
  "StudyTime": {  },
  "ContentTime": {  },
  "Modality": [ "CT" ],
  "ModalitiesInStudy": [ "CT", "SR" ],
  "Manufacturer": {  },
  "ReferringPhysicianName": {  },
  "00090010": [ "SIEMENS CT VA1 DUMMY" ],
  "PatientSex": {  },
  "PatientIdentityRemoved": [ "YES" ],
  "BodyPartExamined": [ "HEAD" ],
  "SliceThickness": [ 1 ],
  "KVP": [ 100 ],
  "DataCollectionDiameter": [ 500 ],
  "ReconstructionDiameter": [ 230 ],
  "DistanceSourceToDetector": [ 1085.6 ],
  "DistanceSourceToPatient": [ 595 ],
  "GantryDetectorTilt": [ 0 ],
  "TableHeight": [ 252.5 ],
  "RotationDirection": [ "CW" ],
  "ExposureTime": [ 1000 ],
  "XRayTubeCurrent": [ 261 ],
  "Exposure": [ 474 ],
  "FilterType": [ "FLAT" ],
  "GeneratorPower": [ 22 ],
  "FocalSpots": [ 1.2 ],
  "PatientPosition": [ "HFS" ],
  "SingleCollimationWidth": [ 0.6 ],
  "TotalCollimationWidth": [ 38.4 ],
  "TableSpeed": [ 21.1 ],
  "TableFeedPerRotation": [ 21.1 ],
  "SpiralPitchFactor": [ 0.55 ],
  "DataCollectionCenterPatient": [ 0.224609375, -252.275390625, -75.6 ],
  "ReconstructionTargetCenterPatient": [ 0.224609375, -265.275390625, -75.6 ],
  "ExposureModulationType": [ "Z_EC" ],
  "EstimatedDoseSaving": [ 14.711 ],
  "CTDIvol": [ 41.381682108056864 ],
  "CTDIPhantomTypeCodeSequence": [
      {
        "CodeValue": [ "113690" ],
        "CodingSchemeDesignator": [ "DCM" ],
        "CodeMeaning": [ "IEC Head Dosimetry Phantom" ]
      }
    ],
  "CalciumScoringMassFactorDevice": [ 0.67900002, 0.713999987, 0.745999992 ],
  "00190010": [ "SIEMENS CT VA0  COAD" ],
  "SeriesNumber": [ 3 ],
  "AcquisitionNumber": [ 2 ],
  "InstanceNumber": [ 123 ],
  "ImagePositionPatient": [ -114.775390625, -380.275390625, -75.6 ],
  "ImageOrientationPatient": [ 1, 0, 0, 0, 1, 0 ],
  "SliceLocation": [ -75.6 ],
  "NumberOfStudyRelatedInstances": [ 469 ],
  "00210010": [ "SIEMENS MED" ],
  "SamplesPerPixel": [ 1 ],
  "PhotometricInterpretation": [ "MONOCHROME2" ],
  "Rows": [ 512 ],
  "Columns": [ 512 ],
  "PixelSpacing": [ 0.44921875, 0.44921875 ],
  "BitsAllocated": [ 16 ],
  "BitsStored": [ 12 ],
  "HighBit": [ 11 ],
  "PixelRepresentation": [ 0 ],
  "SmallestImagePixelValue": [ 8 ],
  "LargestImagePixelValue": [ 2765 ],
  "WindowCenter": [ 35, 500 ],
  "WindowWidth": [ 80, 2000 ],
  "RescaleIntercept": [ -1024 ],
  "RescaleSlope": [ 1 ],
  "00290010": [ "SIEMENS CSA HEADER" ],
  "00290011": [ "SIEMENS MEDCOM HEADER" ],
  "07A10010": [ "ELSCINT1" ],
  "07A30010": [ "ELSCINT1" ],
  "07A50010": [ "ELSCINT1" ],
  "PixelData": { "InlineBinary": "AAAA" }
}
```
A more recent extraction retained the following tags (Note there are some private tags!):
```
{
  "SpecificCharacterSet": [ "ISO_IR 192" ],
  "ImageType": [ "ORIGINAL", "PRIMARY", "AXIAL" ],
  "SOPClassUID": [ "1.2.840.10008.5.1.4.1.1.2" ],
  "StudyInstanceUID": [ "X1.3.46.670589.33.1.63666485337392754500001.5039605700272109465" ],
  "SeriesInstanceUID": [ "X1.3.46.670589.33.1.63666485482804071500002.5381757677992897448" ],
  "SOPInstanceUID": [ "X1.3.46.670589.33.1.63666485534883050300001.5636463653924402188" ],
  "StudyTime": {  },
  "ContentTime": [ "145105" ],
  "Modality": [ "CT" ],
  "ModalitiesInStudy": [ "CT", "SR" ],
  "ReferringPhysicianName": {  },
  "PatientSex": {  },
  "PatientIdentityRemoved": [ "YES" ],
  "BodyPartExamined": {  },
  "ScanOptions": [ "HELIX" ],
  "SliceThickness": [ 1.4 ],
  "KVP": [ 120 ],
  "SpacingBetweenSlices": [ -1 ],
  "DataCollectionDiameter": [ 500 ],
  "ReconstructionDiameter": [ 230 ],
  "DistanceSourceToDetector": [ 1040 ],
  "DistanceSourceToPatient": [ 570 ],
  "GantryDetectorTilt": [ 0 ],
  "TableHeight": [ 103.1 ],
  "ExposureTime": [ 1880 ],
  "XRayTubeCurrent": [ 133 ],
  "Exposure": [ 250 ],
  "FilterType": [ "D" ],
  "ConvolutionKernel": [ "D" ],
  "PatientPosition": [ "FFS" ],
  "AcquisitionType": [ "SPIRAL" ],
  "RevolutionTime": [ 0.5 ],
  "SingleCollimationWidth": [ 0.625 ],
  "TotalCollimationWidth": [ 40 ],
  "TableSpeed": [ 21.300000000000001 ],
  "TableFeedPerRotation": [ 17.0240000000000009 ],
  "SpiralPitchFactor": [ 0.26600000000000001 ],
  "ExposureModulationType": [ "NONE" ],
  "EstimatedDoseSaving": {  },
  "CTDIvol": [ 32.299999999999997 ],
  "SeriesNumber": [ 202 ],
  "AcquisitionNumber": [ 1 ],
  "InstanceNumber": [ 84 ],
  "ImagePositionPatient": [ -115, 51.85, 49.9 ],
  "ImageOrientationPatient": [ 1, 0, 0, 0, 1, 0 ],
  "SliceLocation": [ -49.9 ],
  "NumberOfStudyRelatedInstances": [ 353 ],
  "SamplesPerPixel": [ 1 ],
  "PhotometricInterpretation": [ "MONOCHROME2" ],
  "Rows": [ 512 ],
  "Columns": [ 512 ],
  "PixelSpacing": [ 0.44921875, 0.44921875 ],
  "BitsAllocated": [ 16 ],
  "BitsStored": [ 12 ],
  "HighBit": [ 11 ],
  "PixelRepresentation": [ 0 ],
  "WindowCenter": [ 300, 300 ],
  "WindowWidth": [ 2500, 2500 ],
  "RescaleIntercept": [ -1024 ],
  "RescaleSlope": [ 1 ],
  "00E10010": [ "ELSCINT1" ],
  "01F10010": [ "ELSCINT1" ],
  "01F70010": [ "ELSCINT1" ],
  "07A10010": [ "ELSCINT1" ],
  "07A30010": [ "ELSCINT1" ],
  "07A50010": [ "ELSCINT1" ],
  "PixelData": { "InlineBinary": "DAAt" }
}
```


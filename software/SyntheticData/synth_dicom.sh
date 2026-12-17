#!/bin/bash
# Prove that the synth_dicom.py script successfully hashes the Study/Series/SOP ids
# and zeros the pixel data.
# Note that the input should already have been through CTP to remove the PII tags.

ct="/mnt/beegfs/extract/v12/PACS/projects/1516-IMG3/extractions/scenario_30_SeriesInstanceUID/1.2.124.113532.10.8.53.190.20150804.115722.35665170/1.3.12.2.1107.5.1.4.64880.30000015080408091328300008111/CT.1.3.12.2.1107.5.1.4.64880.30000015080408091328300008234-an.dcm"

mkdir -p dcm_pii dcm_anon
rm -f dcm_pii/*.json dcm_anon/*.json

cp $ct dcm_pii/ct-an.dcm

source ~/venv/bin/activate
# Have to turn off compression because dcm2json cannot unpack it
./synth_dicom.py -C -i dcm_pii -o dcm_anon

dcm2json dcm_pii/ct-an.dcm  | jq . > dcm_pii/ct-an.json
dcm2json dcm_anon/ct-an.dcm | jq . > dcm_anon/ct-an.json
diff dcm_pii/ct-an.json dcm_anon/ct-an.json | less

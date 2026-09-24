%% 0. Common setup



addpath(genpath('/user/toolbox/HMM-MAR-version0.3.1')); 


RAW_DIR   = '/user/cc700/meg/pipeline/rawdata';
SMRI_DIR  = '/user/cc700/mri/pipeline/release/anat';
OUT_DIR   = '/user/output';

PARC_FILE = '/user/bt/fmri_d100_parcellation_42_regions.nii.gz';
MASK_FILE = '/user/MNI152_T1_8mm_brain.nii.gz';

fsample_raw = 1000;   
fsample     = 250;   

FREQ_WIDEBAND = [1 30];
FREQ_SPECTRA  = [1 45];

% Build subject list
d = dir(fullfile(RAW_DIR,'sub-*'));
subs = {d.name}';

nSub = numel(subs);

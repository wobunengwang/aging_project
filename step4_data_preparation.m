%% 4. Prepare data for HMM-MAR

hmmdir = '';
addpath(genpath(hmmdir));

matrix_dir = fullfile(OUT_DIR,'hmm_data');
if ~exist(matrix_dir,'dir'); mkdir(matrix_dir); end

mat_files = cell(nSub,1);
T_all     = cell(nSub,1);

for si = 1:nSub
    subj = subs{si};
    parc_file = fullfile(parc_dir,[subj '_parc_42_orth.mat']);
    if ~exist(parc_file,'file')
        warning('No parcellation for %s', subj);
        continue;
    end
    load(parc_file,'parcel_ts_orth');

    X = parcel_ts_orth';   % HMM-MAR expects (time x channels)

    mat_files{si} = fullfile(matrix_dir, sprintf('subject_%03d.mat', si));
    save(mat_files{si}, 'X');
    T_all{si} = size(X,1);
end

% 4.1 Resolve sign ambiguity 
options_signflip = [];
options_signflip.maxlag = 7; 
options_signflip.verbose = 1;

flips = findflip(mat_files, T_all, options_signflip);
flipdata(mat_files, T_all, flips);

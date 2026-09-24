%% 2. Source Reconstruction

src_dir = fullfile(OUT_DIR, 'source');
if ~exist(src_dir,'dir'); mkdir(src_dir); end


template = load(fullfile(ft_homedir,'template','sourcemodel','standard_sourcemodel3d8mm'));
template_grid = template.sourcemodel;

for si = 1:nSub
    subj = subs{si};
    fprintf('Source reconstruction %s\n', subj);

    preproc_file = fullfile(preproc_dir, [subj '_meg_clean.mat']);
    t1_file      = fullfile(SMRI_DIR, subj, 'anat', sprintf('%s_T1w.nii.gz', subj));

    if ~exist(preproc_file,'file') || ~exist(t1_file,'file')
        warning('Missing data for %s', subj);
        continue;
    end

    load(preproc_file, 'data_clean');

    % 2.1 Read MRI
    mri = ft_read_mri(t1_file);

    % 2.2 Segment MRI
    cfg = [];
    segmented = ft_volumesegment(cfg, mri);

    % 2.3 Head model (single-shell)
    cfg = [];
    cfg.method = 'singleshell';
    headmodel = ft_prepare_headmodel(cfg, segmented);

    % 2.4 Warp template source grid to individual anatomy
    cfg = [];
    cfg.warpmni   = 'yes';
    cfg.template  = template_grid;
    cfg.nonlinear = 'yes';
    cfg.mri       = mri;
    cfg.unit      = 'mm';
    sourcemodel = ft_prepare_sourcemodel(cfg);

    % 2.5 Data covariance 1–80 Hz
    cfg = [];
    cfg.covariance       = 'yes';
    cfg.covariancewindow = 'all';
    cfg.channel          = 'MEG';
    timelock = ft_timelockanalysis(cfg, data_clean);

    % 2.6 LCMV beamformer (scalar)
    cfg = [];
    cfg.method            = 'lcmv';
    cfg.grid              = sourcemodel;
    cfg.headmodel         = headmodel;
    cfg.lcmv.keepfilter   = 'yes';
    cfg.lcmv.fixedori     = 'yes';
    cfg.lcmv.lambda       = '5%';  % diagonal loading
    cfg.lcmv.projectnoise = 'yes';
    source_filt = ft_sourceanalysis(cfg, timelock);

    % 2.7 Project continuous data to sources using common filters
    cfg = [];
    cfg.method          = 'lcmv';
    cfg.grid            = sourcemodel;
    cfg.headmodel       = headmodel;
    cfg.rawtrial        = 'yes';
    cfg.channel         = 'MEG';
    cfg.lcmv.fixedori   = 'yes';
    cfg.grid.filter     = source_filt.avg.filter;
    source_ts = ft_sourceanalysis(cfg, data_clean);

    save(fullfile(src_dir,[subj '_source_lcmv.mat']), ...
        'source_ts','sourcemodel','headmodel','-v7.3');
end

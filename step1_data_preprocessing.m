%% 1. Preprocessing

preproc_dir = fullfile(OUT_DIR, 'preproc');
if ~exist(preproc_dir,'dir'); mkdir(preproc_dir); end

for si = 1:nSub
    subj = subs{si};
    fprintf('Preprocessing %s\n', subj);

    fif_file = fullfile(RAW_DIR, subj, ...
        sprintf('mf2pt2_%s_ses-rest_task-rest_meg.fif', subj));
    if ~exist(fif_file,'file')
        warning('Missing: %s', fif_file); 
        continue;
    end

    % 1.1 Load raw
    cfg = [];
    cfg.dataset = fif_file;
    cfg.channel = 'MEG';
    data_raw = ft_preprocessing(cfg);


    cfg = [];
    cfg.toilim = [30 Inf];
    data_raw = ft_redefinetrial(cfg, data_raw);

    % 1.2 Band-pass 1–48 Hz
    cfg = [];
    cfg.bpfilter   = 'yes';
    cfg.bpfreq     = [1 48];
    cfg.bpfilttype = 'but';
    cfg.bpfiltord  = 5;
    data_bp = ft_preprocessing(cfg, data_raw);

    % 1.3 Resample to 250 Hz
    cfg = [];
    cfg.resamplefs = fsample;
    cfg.detrend    = 'no';
    data_rs = ft_resampledata(cfg, data_bp);

    % 1.4 ICA (64 components)
    cfg = [];
    cfg.method      = 'runica';
    cfg.numcomponent= 64;
    comp = ft_componentanalysis(cfg, data_rs);
    eog_chans = ft_channelselection({'EOG*'}, data_rs.label);
    ecg_chans = ft_channelselection({'ECG*'}, data_rs.label);

    bad_comp = [];

    if ~isempty(eog_chans)
        cfg = [];
        cfg.channel = eog_chans;
        eog_data = ft_selectdata(cfg, data_rs);
        eog_ts = mean(eog_data.trial{1}, 1)';

        for c = 1:size(comp.trial{1},1)
            r = corr(comp.trial{1}(c,:)', eog_ts);
            if abs(r) > 0.3   
                bad_comp(end+1) = c;
            end
        end
    end

    if ~isempty(ecg_chans)
        cfg = [];
        cfg.channel = ecg_chans;
        ecg_data = ft_selectdata(cfg, data_rs);
        ecg_ts = mean(ecg_data.trial{1}, 1)';

        for c = 1:size(comp.trial{1},1)
            r = corr(comp.trial{1}(c,:)', ecg_ts);
            if abs(r) > 0.3
                bad_comp(end+1) = c;
            end
        end
    end

    bad_comp = unique(bad_comp);
    fprintf('%s: removing %d ICA components\n', subj, numel(bad_comp));

    % 1.6 Remove components and back-project
    cfg = [];
    cfg.component = bad_comp;
    data_clean = ft_rejectcomponent(cfg, comp, data_rs);

  
    save(fullfile(preproc_dir, [subj '_meg_clean.mat']), 'data_clean','bad_comp','-v7.3');
end

%% 6. Final HMM fit
outputfile = fullfile(OUT_DIR,'hmm_final.mat');

embeddedlag = 7;
K_final     = 12;
Hz          = fsample;
ndim        = 42;

options = struct();
options.order        = 0;
options.zeromean     = 1;
options.covtype      = 'full';
options.embeddedlags = -embeddedlag:embeddedlag;  % -7..+7
options.pca          = ndim*2;
options.K            = K_final;
options.Fs           = Hz;
options.verbose      = 1;
options.onpower      = 0;
options.standardise  = 1;
options.inittype     = 'HMM-MAR';
options.cyc          = 100;
options.initcyc      = 10;
options.initrep      = 3;

options.BIGNinitbatch          = 5;
options.BIGNbatch              = 5;
options.BIGtol                 = 1e-7;
options.BIGcyc                 = 500;
options.BIGundertol_tostop     = 5;
options.BIGdelay               = 5;
options.BIGforgetrate          = 0.7;
options.BIGbase_weights        = 0.9;

[hmm, Gamma, ~, vpath] = hmmmar(mat_files, T_all, options);

save(outputfile,'hmm','Gamma','vpath','T_all','options','-v7.3');

% Variance explained by PCA
explained_var = explainedvar_PCA(mat_files, T_all, options);
figure; plot(explained_var,'LineWidth',2); xlabel('PC'); ylabel('Explained var');

% Dynamic metrics: FO, LifeTime, IntervalTime
LifeTimes = getStateLifeTimes(vpath, T_all, options, 5);
Intervals = getStateIntervalTimes(vpath, T_all, options, 5);
FO        = getFractionalOccupancy(Gamma, T_all, options);
save(outputfile,'LifeTimes','Intervals','FO','-append');

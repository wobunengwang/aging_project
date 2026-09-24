%% 5. HMM grid search 

K_list = 1:16;
L_list = 11:2:19;  % 11,13,15,17,19

n_runs_per_config = 10;
Hz     = fsample;
ndim   = 42;

results = [];  %s

for L = L_list
    embeddedlags = -(L-1)/2 : (L-1)/2;  

    for K = K_list
        fprintf('Grid search: L=%d, K=%d\n',L,K);

        for run = 1:n_runs_per_config
            options = struct();
            options.order        = 0;
            options.zeromean     = 1;
            options.covtype      = 'full';
            options.embeddedlags = embeddedlags;
            options.pca          = ndim*2;   % PCA within HMM
            options.K            = K;
            options.Fs           = Hz;
            options.verbose      = 0;
            options.onpower      = 0;
            options.standardise  = 1;
            options.inittype     = 'HMM-MAR';
            options.cyc          = 50;
            options.initcyc      = 10;
            options.initrep      = 3;

            try
                [hmm, ~] = hmmmar(mat_files, T_all, options);
                fe = hmm.Fe; 

            catch ME
                warning('HMM failed for L=%d, K=%d run=%d: %s',L,K,run,ME.message);
                fe = NaN;
            end

            r.L           = L;
            r.K           = K;
            r.run         = run;
            r.embeddedlags= embeddedlags;
            r.options     = options;
            r.free_energy = fe;
            results       = [results; r]; %#ok<AGROW>
        end
    end
end

save(fullfile(OUT_DIR,'hmm_gridsearch_results.mat'),'results');

% pick best config (minimum free energy)
fe_all = [results.free_energy];
[~,idx_best] = min(fe_all);
best = results(idx_best);
fprintf('Best config: L=%d (lags [%d %d]), K=%d, FE=%.3f\n', ...
    best.L, best.embeddedlags(1), best.embeddedlags(end), best.K, best.free_energy);

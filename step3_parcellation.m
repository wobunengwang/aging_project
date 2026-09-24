%% 3. Parcellation (42 parcels) and symmetric orthogonalisation

parc_dir = fullfile(OUT_DIR,'parc_ts');
if ~exist(parc_dir,'dir'); mkdir(parc_dir); end

parc_mri = ft_read_mri(PARC_FILE);
n_parcels = 42;


template_pos = template_grid.pos;


parc_labels = zeros(size(template_pos,1),1);
for v = 1:size(template_pos,1)
    % map from MNI (mm) to voxel indices
    vox = ft_warp_apply(inv(parc_mri.transform), template_pos(v,:), 'homogeneous');
    vox = round(vox);
    if any(vox < 1) || vox(1)>size(parc_mri.anatomy,1) || ...
            vox(2)>size(parc_mri.anatomy,2) || vox(3)>size(parc_mri.anatomy,3)
        continue;
    end
    val = parc_mri.anatomy(vox(1),vox(2),vox(3));
    if val >= 1 && val <= n_parcels
        parc_labels(v) = val;
    end
end


symmetric_orth = @(X) symmetric_orthogonalise(X);

for si = 1:nSub
    subj = subs{si};
    src_file = fullfile(src_dir,[subj '_source_lcmv.mat']);
    if ~exist(src_file,'file'); continue; end

    fprintf('Parcellating %s\n', subj);
    load(src_file,'source_ts','sourcemodel');


    nVox = numel(source_ts.avg.mom);
    T    = numel(source_ts.time);
    Xvox = nan(nVox,T);
    for v = 1:nVox
        if ~isempty(source_ts.avg.mom{v})
            Xvox(v,:) = source_ts.avg.mom{v}(1,:); % scalar orientation
        end
    end

    % Map each voxel to parcel label
    
    parcel_ts = nan(n_parcels,T);
    for p = 1:n_parcels
        idx = find(parc_labels == p);
        idx = idx(idx<=nVox);   % ensure within range
        if isempty(idx)
            continue;
        end
        Xp = Xvox(idx,:);    % 

        % First principal component
        Xp = bsxfun(@minus, Xp, mean(Xp,2));
        C = (Xp*Xp') / (T-1);
        [eigvecs,~] = eigs(C,1);
        pc = eigvecs' * Xp;
        parcel_ts(p,:) = pc;
    end

    % Symmetric orthogonalisation across parcels
    parcel_ts_orth = symmetric_orth(parcel_ts')'; % function below

    save(fullfile(parc_dir,[subj '_parc_42_orth.mat']), ...
        'parcel_ts_orth','-v7.3');
end

%%
function X_orth = symmetric_orthogonalise(X)


    C = cov(X,1);
    [V,D] = eig(C);
    d = diag(D);
    d_inv_sqrt = diag(1./sqrt(d + eps));
    W = V * d_inv_sqrt * V';
    X_orth = (W * X')';
end

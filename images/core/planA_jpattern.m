function pattern = planA_jpattern(cfg)
% Isotropic Huber couples center/right/down within each pixel gradient.
% S'*S includes the right/down cross-neighbor absent from a five-point stencil.
n = cfg.n;
idx = reshape(1:n, cfg.image_size);
owners_h = idx(:,1:end-1);
neighbors_h = idx(:,2:end);
owners_v = idx(1:end-1,:);
neighbors_v = idx(2:end,:);
I = speye(n);
S = I + sparse([owners_h(:); owners_v(:)], ...
    [neighbors_h(:); neighbors_v(:)], ...
    ones(numel(owners_h)+numel(owners_v),1), n, n);
H = spones(S'*S);
Z = sparse(n,n);
pattern = spones([I I Z Z; H I Z I; Z Z I I; Z I I I]);
end

function dU = time_rhs(t, U, b, cfg)
% Four state image dynamics for constant or exponential TIME.
n = cfg.n;
x = U(1:n);
z = U(n+1:2*n);
lambda = U(2*n+1:3*n);
y = U(3*n+1:4*n);
[~, grad_h] = planA_objective(x, b, cfg);
switch cfg.theta_mode
    case 'constant'
        theta = 1;
    case 'exponential'
        theta = exp(cfg.delta*t);
    otherwise
        error('TimeScaling:Mode','Unknown TIME mode.');
end
p = max(z,0);
r = max(y,0);
dx = cfg.alpha*(p-x);
dz = -cfg.alpha*theta*(grad_h+r+z-p)-dx;
dlambda = cfg.alpha*(r-lambda);
dy = cfg.alpha*theta*(p-ones(n,1)+r-y)-dlambda;
dU = [dx; dz; dlambda; dy];
end

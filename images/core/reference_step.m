function [next_x,extrapolated,momentum] = reference_step(name,x,extrapolated,momentum,b,cfg)
%REFERENCE_STEP One projected update for either reference method.
% Initialize each method independently with x=clip(b,0,1), extrapolated=x,
% and momentum=1. The data checks use saved endpoints and do not iterate.
if strcmp(name,'FISTA')
    [~,gy] = planA_objective(extrapolated,b,cfg);
    next_x = min(max(extrapolated-gy/cfg.L,0),1);
    next_momentum = (1+sqrt(1+4*momentum^2))/2;
    extrapolated = next_x+((momentum-1)/next_momentum)*(next_x-x);
    momentum = next_momentum;
elseif strcmp(name,'PG')
    [~,gradient] = planA_objective(x,b,cfg);
    next_x = min(max(x-gradient/cfg.L,0),1);
    extrapolated = next_x;
else
    error('Choose PG or FISTA.');
end
end

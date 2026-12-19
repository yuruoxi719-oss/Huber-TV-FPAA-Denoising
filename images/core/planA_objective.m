function [h, g] = planA_objective(x, b, cfg)
% Summed isotropic piecewise Huber-TV, not Charbonnier or a pixel mean.
x = x(:);
b = b(:);
[gx, gy] = planA_D(x, cfg.image_size);
q = hypot(gx, gy);
inside = q <= cfg.epsilon;
phi = q - cfg.epsilon/2;
phi(inside) = q(inside).^2/(2*cfg.epsilon);
residual = x-b;
h = 0.5*sum(residual.^2) + cfg.gamma*sum(phi);
if nargout > 1
    denominator = max(cfg.epsilon, q);
    g = residual + cfg.gamma*planA_DT(gx./denominator, gy./denominator, cfg.image_size);
end
end

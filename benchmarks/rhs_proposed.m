function dXdt = rhs_proposed(t, X, alpha, delta)
% Scalar benchmark. State order: x, z, lambda, y.
% h(x)=0.005*x^2, A=B=1, and projection onto [-1,1].

x = X(1);
z = X(2);
lambda = X(3);
y = X(4);

theta_t = exp(delta * t);

P_Omega_z = min(max(z, -1), 1);
positive_part_y = max(y, 0);

% dx = alpha * (P_Omega(z) - x)
dx = alpha * (P_Omega_z - x);

% dz = -alpha * theta(t) * (0.01*x + positive_part(y) + z - P_Omega(z)) - dx
%     [z-subsystem]
dz = -alpha * theta_t * (0.01 * x + positive_part_y + z - P_Omega_z) - dx;

% dlambda = alpha * (positive_part(y) - lambda)
%     [lambda-subsystem]
dlambda = alpha * (positive_part_y - lambda);

% dy = alpha * theta(t) * (P_Omega(z) - 1 + positive_part(y) - y) - dlambda
%     [y-subsystem]
dy = alpha * theta_t * (P_Omega_z - 1 + positive_part_y - y) - dlambda;

% Assemble the derivative vector in the required state ordering.
dXdt = [dx; dz; dlambda; dy];
end

function dSdt = rhs_benchmark_2(t, S, alpha, delta)
% Two dimensional benchmark. State order: x1, x2, z1, z2, lambda, y.

x1 = S(1);
x2 = S(2);
z1 = S(3);
z2 = S(4);
lambda = S(5);
y = S(6);

theta = exp(delta * t);
p1 = min(2, max(-2, z1));
p2 = min(2, max(-2, z2));
y_plus = max(y, 0);

dx1 = alpha * (p1 - x1);
dx2 = alpha * (p2 - x2);

dz1 = -alpha * theta * (0.1 * (x1 + 2) + y_plus + z1 - p1) - dx1;
dz2 = -alpha * theta * (0.01 * (x2 - 1) + y_plus + z2 - p2) - dx2;

dlambda = alpha * (y_plus - lambda);
dy = alpha * theta * (p1 + p2 - 2 + y_plus - y) - dlambda;

dSdt = [dx1; dx2; dz1; dz2; dlambda; dy];
end

function d = planA_DT(vx, vy, image_size)
% Exact adjoint of planA_D; unused boundary fluxes make no contribution.
VX = reshape(vx, image_size);
VY = reshape(vy, image_size);
Q = zeros(image_size, 'like', VX);
Q(:,1:end-1) = Q(:,1:end-1) - VX(:,1:end-1);
Q(:,2:end) = Q(:,2:end) + VX(:,1:end-1);
Q(1:end-1,:) = Q(1:end-1,:) - VY(1:end-1,:);
Q(2:end,:) = Q(2:end,:) + VY(1:end-1,:);
d = Q(:);
end

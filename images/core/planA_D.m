function [gx, gy] = planA_D(x, image_size)
% Horizontal/vertical forward differences, zero last column/row; X(:) order.
X = reshape(x, image_size);
GX = zeros(image_size, 'like', X);
GY = zeros(image_size, 'like', X);
GX(:,1:end-1) = X(:,2:end) - X(:,1:end-1);
GY(1:end-1,:) = X(2:end,:) - X(1:end-1,:);
gx = GX(:);
gy = GY(:);
end

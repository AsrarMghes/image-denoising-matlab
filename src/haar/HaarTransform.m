function C = HaarTransform(I)

I = double(I);

[rows, cols] = size(I);

% Check image dimensions
assert(mod(rows,2) == 0 && mod(cols,2) == 0, ...
    'Image dimensions must be even.');

% Step 1: Transform rows
R = zeros(rows, cols);

R(:, 1:cols/2) = ...
    (I(:,1:2:end) + I(:,2:2:end)) / sqrt(2);

R(:, cols/2+1:end) = ...
    (I(:,1:2:end) - I(:,2:2:end)) / sqrt(2);

% Step 2: Transform columns
C = zeros(rows, cols);

C(1:rows/2, :) = ...
    (R(1:2:end,:) + R(2:2:end,:)) / sqrt(2);

C(rows/2+1:end, :) = ...
    (R(1:2:end,:) - R(2:2:end,:)) / sqrt(2);

end
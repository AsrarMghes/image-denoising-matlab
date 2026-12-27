function I = InverseHaarTransform(C)

[rows, cols] = size(C);

% Step 1: Inverse transform columns
R = zeros(rows, cols);

A = C(1:rows/2, :);
D = C(rows/2+1:end, :);

R(1:2:end, :) = (A + D) / sqrt(2);
R(2:2:end, :) = (A - D) / sqrt(2);

% Step 2: Inverse transform rows
I = zeros(rows, cols);

A = R(:, 1:cols/2);
D = R(:, cols/2+1:end);

I(:, 1:2:end) = (A + D) / sqrt(2);
I(:, 2:2:end) = (A - D) / sqrt(2);

end
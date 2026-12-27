function J = GaussianFilter(I, sigma)

I = im2double(I);

% Kernel size
p = ceil(3 * sigma);
N = 2*p + 1;

% Create Gaussian kernel manually
H = zeros(N, N);

for x = -p:p
    for y = -p:p

        H(x+p+1, y+p+1) = ...
            exp(-(x^2+y^2)/(2*sigma^2)) ...
            / (2*pi*sigma^2);

    end
end

% Normalize kernel
H = H / sum(H(:));

[rows, cols] = size(I);

% Symmetric padding
P = padarray(I, [p p], 'symmetric');

J = zeros(rows, cols);

% Apply Gaussian filter manually
for r = 1:rows
    for c = 1:cols

        window = P(r:r+N-1, c:c+N-1);

        J(r,c) = sum(sum(window .* H));

    end
end
end
function J = HaarDenoising(I, levels, T, method)

I = im2double(I);

% Multi-level Haar decomposition
C = MultiLevelHaar(I, levels);

[rows, cols] = size(C);

% Identify detail coefficients
mask = true(rows, cols);

% Preserve the deepest LL subband
mask(1:rows/2^levels, ...
    1:cols/2^levels) = false;

D = C(mask);

% Thresholding
switch lower(method)

    case 'hard'

        D(abs(D) < T) = 0;

    case 'soft'

        D = sign(D) .* max(abs(D) - T, 0);

    otherwise

        error('Invalid thresholding method.');

end

% Update detail coefficients
C(mask) = D;

% Reconstruct the image
J = InverseMultiLevelHaar(C, levels);

% Clip pixel values to [0,1]
J = min(max(J, 0), 1);

end
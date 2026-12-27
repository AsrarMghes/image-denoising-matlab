function [T, sigmaHat] = UniversalThreshold(I)

% First-level Haar decomposition
C = HaarTransform(I);

[rows, cols] = size(C);

% Extract HH1 coefficients
HH1 = C(rows/2+1:end, cols/2+1:end);

% Estimate noise standard deviation
sigmaHat = median(abs(HH1(:))) / 0.6745;

% Number of image pixels
N = numel(I);

% Universal threshold
T = sigmaHat * sqrt(2 * log(N));

end
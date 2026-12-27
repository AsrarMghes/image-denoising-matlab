% Calculate PSNR and SSIM to evaluate image denoising quality
function [p, s] = CalculateMetrics(original, filtered)

% Convert both images to double precision
% In this project, pixel values are in the range [0,1]
original = im2double(original);
filtered = im2double(filtered);

% Calculate PSNR based on pixel differences
% A higher PSNR indicates a smaller reconstruction error
p = psnr(filtered, original);

% Calculate SSIM based on luminance, contrast, and structure
% An SSIM value closer to 1 indicates greater similarity
s = ssim(filtered, original);

end
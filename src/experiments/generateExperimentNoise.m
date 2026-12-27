function noise = generateExperimentNoise(originalImages, cfg)
%GENERATEEXPERIMENTNOISE Draw all Gaussian samples before impulses per image.
% Each noise family contains a cell grid indexed by image and strength.
numImages = numel(originalImages);
gaussianLevels = cfg.gaussianLevels;
spLevels = cfg.spLevels;
rng(cfg.seed);
% Allocate noisy image storage
gaussianImages = cell(numImages, numel(gaussianLevels));
spImages = cell(numImages, numel(spLevels));
for i = 1:numImages
    I = originalImages{i};
    % Gaussian Noise
    for j = 1:numel(gaussianLevels)
        sigma = gaussianLevels(j);
        % Convert sigma to normalized variance
        G = imnoise(I, 'gaussian', 0, ...
                    (sigma/255)^2);
        gaussianImages{i,j} = G;
    end
    % Salt & Pepper Noise
    for j = 1:numel(spLevels)
        d = spLevels(j);
        S = imnoise(I, 'salt & pepper', d);
        spImages{i,j} = S;
    end
end
noise = {gaussianImages, spImages};
end

function [hardSets, softSets] = runHaarDenoising(noise, cfg)
%RUNHAARDENOISING Estimate thresholds once per sample, shared across depths.
images = cfg.images;
numImages = numel(images);
gaussianLevels = cfg.gaussianLevels;
spLevels = cfg.spLevels;
gaussianImages = noise{1};
spImages = noise{2};
numLevels = numel(gaussianLevels);
% Allocate threshold storage
thresholdGaussian = zeros(numImages, numLevels);
thresholdSP = zeros(numImages, numLevels);

% Allocate noise estimate storage
sigmaHatGaussian = zeros(numImages, numLevels);
sigmaHatSP = zeros(numImages, numLevels);

for i = 1:numImages

    for j = 1:numLevels

        % Gaussian Noise
        [thresholdGaussian(i,j), sigmaHatGaussian(i,j)] = ...
            UniversalThreshold(gaussianImages{i,j});

        % Salt & Pepper Noise
        [thresholdSP(i,j), sigmaHatSP(i,j)] = ...
            UniversalThreshold(spImages{i,j});

    end
end

%% Display Threshold Results

fprintf('\nUniversal Threshold Results\n');

for i = 1:numImages

    fprintf('\nImage: %s\n', images{i});

    for j = 1:numLevels

        fprintf('Gaussian %d: SigmaHat = %.6f, T = %.6f\n', ...
            gaussianLevels(j), ...
            sigmaHatGaussian(i,j), ...
            thresholdGaussian(i,j));

        fprintf('S&P %g%%: SigmaHat = %.6f, T = %.6f\n', ...
            spLevels(j)*100, ...
            sigmaHatSP(i,j), ...
            thresholdSP(i,j));

    end
end

thresholds = {thresholdGaussian, thresholdSP};
hardSets = repmat({cell(numImages, numLevels, numel(cfg.haarLevels))}, 1, 2);
softSets = hardSets;
for i = 1:numImages
    for j = 1:numLevels
        for k = 1:numel(cfg.haarLevels)
            depth = cfg.haarLevels(k);
            for n = 1:numel(noise)
                sample = noise{n}{i,j};
                threshold = thresholds{n}(i,j);
                hardSets{n}{i,j,k} = HaarDenoising(sample, depth, threshold, 'hard');
                softSets{n}{i,j,k} = HaarDenoising(sample, depth, threshold, 'soft');
            end
        end
    end
end
disp('Haar Denoising completed successfully.');
end

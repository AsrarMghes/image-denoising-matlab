function verifyExperiment(originalImages, noise, classical, cfg)
%VERIFYEXPERIMENT Check symmetric median filtering and Haar round trips.
images = cfg.images;
numImages = numel(images);
gaussianImages = noise{1};
spImages = noise{2};
median3Gaussian = classical{1}{4};
median3SP = classical{2}{4};
%% Verify Median Filter

maxError = 0;

for i = 1:numImages
    for j = 1:numel(cfg.gaussianLevels)

        % Compute MATLAB reference results
        refG = medfilt2(gaussianImages{i,j}, ...
            cfg.windows([1 1]), 'symmetric');

        refS = medfilt2(spImages{i,j}, ...
            cfg.windows([1 1]), 'symmetric');

        % Compare custom and reference outputs
        errorG = max(abs(median3Gaussian{i,j}(:) ...
            - refG(:)));

        errorS = max(abs(median3SP{i,j}(:) ...
            - refS(:)));

        maxError = max([maxError, errorG, errorS]);

    end
end

fprintf('\nMedian Filter Verification\n');
fprintf('Maximum Error: %.12f\n', maxError);

% Check numerical agreement
assert(maxError < 1e-12, ...
    'Median Filter verification failed.');

disp('Median Filter verification passed.');

%% Haar Transform and Reconstruction

maxError = 0;

for i = 1:numImages

    I = originalImages{i};

    % Haar decomposition
    C = HaarTransform(I);

    % Image reconstruction
    reconstructed = InverseHaarTransform(C);

    % Calculate reconstruction error
    err = max(abs(I(:) - reconstructed(:)));

    maxError = max(maxError, err);

    fprintf('%s - Reconstruction Error: %.15e\n', ...
        images{i}, err);

end

fprintf('\nMaximum Haar Error: %.15e\n', maxError);

assert(maxError < 1e-10, ...
    'Haar reconstruction failed.');

disp('Haar reconstruction passed.');
%% Multi-Level Haar Transform

% Test two and three decomposition levels
haarLevels = cfg.haarLevels;

fprintf('\nMulti-Level Haar Verification\n');

for L = haarLevels

    maxError = 0;

    for i = 1:numImages

        I = originalImages{i};

        % Decomposition
        C = MultiLevelHaar(I, L);

        % Reconstruction
        reconstructed = InverseMultiLevelHaar(C, L);

        % Reconstruction error
        err = max(abs(I(:) - reconstructed(:)));

        maxError = max(maxError, err);

        fprintf('%s - Level %d - Error: %.15e\n', ...
            images{i}, L, err);

    end

    fprintf('Level %d Maximum Error: %.15e\n', ...
        L, maxError);

    assert(maxError < 1e-10, ...
        'Multi-Level Haar reconstruction failed.');

    fprintf('Level %d reconstruction passed.\n\n', L);

end
end

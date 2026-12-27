function resultsTable = evaluateExperiment(originalImages, classical, hardSets, softSets, cfg)
%EVALUATEEXPERIMENT Interleave Gaussian and impulse rows for each method.
numImages = numel(originalImages);
numLevels = numel(cfg.gaussianLevels);
numMethods = numel(cfg.methods);
results = cell(numImages * numLevels * 2 * numMethods, 6);
row = 1;
for i = 1:numImages
    for j = 1:numLevels
        strengths = [cfg.gaussianLevels(j), cfg.spLevels(j)*100];
        samples = cell(2, numMethods);
        for n = 1:2
            for m = 1:numel(classical{n})
                samples{n,m} = classical{n}{m}{i,j};
            end
            % Hard L2/L3 precede soft L2/L3 in the published table.
            samples(n,6:9) = [reshape(hardSets{n}(i,j,:), 1, []), ...
                              reshape(softSets{n}(i,j,:), 1, [])];
        end
        for m = 1:numMethods
            for n = 1:2
                [p, similarity] = CalculateMetrics(originalImages{i}, samples{n,m});
                results(row,:) = {cfg.images{i}, cfg.noiseLabels{n}, ...
                    strengths(n), cfg.methods{m}, p, similarity};
                row = row + 1;
            end
        end
    end
end

% Convert results to a named table
resultsTable = cell2table(results, ...
    'VariableNames', {
    'Image', ...
    'NoiseType', ...
    'NoiseLevel', ...
    'Method', ...
    'PSNR', ...
    'SSIM'
});

% Verify expected result count
assert(height(resultsTable) == 270, 'Unexpected result count.');
disp(resultsTable);
end

function summary = analyzeExperiment(resultsTable, byLevel)
%ANALYZEEXPERIMENT Average both metrics overall or within each noise level.
groups = {'NoiseType', 'Method'};
if byLevel
    groups = {'NoiseType', 'NoiseLevel', 'Method'};
end
summary = groupsummary(resultsTable, groups, 'mean', {'PSNR', 'SSIM'});
end

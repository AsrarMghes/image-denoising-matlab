function cfg = experimentConfig()
%EXPERIMENTCONFIG Define the fixed experiment and its reporting order.
cfg.images = {'cameraman.tif', 'moon.tif', ...
          'liftingbody.png', 'rice.png', 'peppers.png'};
cfg.seed = 1;
cfg.gaussianLevels = [10 20 30];  % Standard deviations on the 8-bit scale
cfg.spLevels = [0.02 0.05 0.10];  % Impulse probabilities
cfg.windows = [3 5];
cfg.filterSigma = 1;
cfg.haarLevels = [2 3];
cfg.noiseLabels = {'Gaussian', 'Salt & Pepper'};
cfg.methods = {
    'Mean 3x3'
    'Mean 5x5'
    'Gaussian'
    'Median 3x3'
    'Median 5x5'
    'Haar Hard L2'
    'Haar Hard L3'
    'Haar Soft L2'
    'Haar Soft L3'
};
cfg.resultsDir = 'results';
end

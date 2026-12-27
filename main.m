% Run the fixed five-image denoising experiment and export its reports.
clear;
clc;
close all;

projectDir = fileparts(mfilename('fullpath'));
cd(projectDir);
addpath(genpath(fullfile(projectDir, 'src')));

cfg = experimentConfig();
originalImages = loadExperimentImages(cfg);
noise = generateExperimentNoise(originalImages, cfg);

classical = runClassicalFilters(noise, cfg);
verifyExperiment(originalImages, noise, classical, cfg);
[hardSets, softSets] = runHaarDenoising(noise, cfg);

resultsTable = evaluateExperiment(originalImages, classical, hardSets, softSets, cfg);
exportExperiment(originalImages, noise, classical, hardSets, softSets, resultsTable, cfg);

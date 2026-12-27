function exportExperiment(originalImages, noiseSets, classicalSets, hardSets, softSets, resultsTable, cfg)
%EXPORTEXPERIMENT Write reports and create figures in the original sequence.
images = cfg.images;
numImages = numel(images);
methods = cfg.methods;
noiseLabels = cfg.noiseLabels;
levelLabels = {arrayfun(@(x) sprintf('Sigma %g', x), cfg.gaussianLevels, 'UniformOutput', false), ...
               arrayfun(@(x) sprintf('%g%%', x*100), cfg.spLevels, 'UniformOutput', false)};
if ~exist(cfg.resultsDir, 'dir')
    mkdir(cfg.resultsDir);
end

% Export detailed metrics
writetable(resultsTable, ...
    fullfile(cfg.resultsDir, 'DenoisingResults.csv'));

fprintf('\nTotal Results: %d\n', ...
    height(resultsTable));

disp('PSNR and SSIM calculation completed.');

AverageResults = analyzeExperiment(resultsTable, false);
fprintf('\nAverage Results\n');
disp(AverageResults);

% Separate noise types
GaussianResults = AverageResults( ...
    strcmp(AverageResults.NoiseType, 'Gaussian'), :);

SPResults = AverageResults( ...
    strcmp(AverageResults.NoiseType, 'Salt & Pepper'), :);
% Set gallery export folder
outputDir = fullfile(cfg.resultsDir,'AllImages');
if ~exist(outputDir,'dir'), mkdir(outputDir); end
% Create Haar verification gallery
[~, tabs] = galleryWindow('Original Images and Haar Verification');
for i = 1:numImages
    I = originalImages{i};
    % Reconstruct image at level 3
    R = InverseMultiLevelHaar(MultiLevelHaar(I,cfg.haarLevels(end)),cfg.haarLevels(end));
    A = {I, MultiLevelHaar(I,1), MultiLevelHaar(I,2), ...
         MultiLevelHaar(I,3), R, abs(I-R)};
    labels = {'Original','Haar L1','Haar L2','Haar L3','Reconstruction L3','Absolute Error'};
    galleryTab(tabs,images{i},A,labels,2,3, ...
        fullfile(outputDir,sprintf('HaarVerification_%d.png',i)),[2 3 4],false);
end
for n = 1:2
    noisySet = noiseSets{n}; F = classicalSets{n};
    H = hardSets{n}; S = softSets{n};
    [~, noiseTabs] = galleryWindow([noiseLabels{n} ' Noise']);
    [~, classicalTabs] = galleryWindow(['Classical Filters - ' noiseLabels{n}]);
    [~, haarTabs] = galleryWindow(['Haar Denoising - ' noiseLabels{n}]);
    for i = 1:numImages
        galleryTab(noiseTabs,images{i},noisySet(i,:),levelLabels{n},1,3, ...
            fullfile(outputDir,sprintf('Noise_%d_Image_%d.png',n,i)),[],false);
        % Allocate comparison tiles
        A = cell(1,18); labels = cell(1,18);
        B = cell(1,15); titles = cell(1,15);
        for j = 1:3
            % Arrange classical results by noise level
            k = (j-1)*6;
            A{k+1} = noisySet{i,j}; labels{k+1} = levelLabels{n}{j};
            for m = 1:5
                V = F{m}; A{k+m+1} = V{i,j}; labels{k+m+1} = methods{m};
            end
            % Arrange Haar results by noise level
            k = (j-1)*5;
            B(k+(1:5)) = {noisySet{i,j},H{i,j,1},H{i,j,2},S{i,j,1},S{i,j,2}};
            titles(k+(1:5)) = {levelLabels{n}{j},'Hard L2','Hard L3','Soft L2','Soft L3'};
        end
        galleryTab(classicalTabs,images{i},A,labels,3,6, ...
            fullfile(outputDir,sprintf('Classical_%d_Image_%d.png',n,i)),[],false);
        galleryTab(haarTabs,images{i},B,titles,3,5, ...
            fullfile(outputDir,sprintf('Haar_%d_Image_%d.png',n,i)),[],false);
    end
end

% Best methods overall, separately for each metric.
fprintf('\nBest Methods by Noise Type\n');
for n = 1:2
    T = AverageResults(strcmp(AverageResults.NoiseType,noiseLabels{n}),:);
    [p,ip] = max(T.mean_PSNR); [v,is] = max(T.mean_SSIM);
    fprintf('%s: PSNR %s = %.4f dB; SSIM %s = %.4f\n',noiseLabels{n},T.Method{ip},p,T.Method{is},v);
end

plotAverageComparison(GaussianResults, SPResults);
% Export detailed metrics
writetable(resultsTable, ...
    fullfile(cfg.resultsDir, 'AllResults.csv'));

writetable(AverageResults, ...
    fullfile(cfg.resultsDir, 'AverageResults.csv'));

saveas(gcf, fullfile(cfg.resultsDir, 'Comparison.png'));

fprintf('\nResults Analysis completed successfully.\n');

LevelResults = analyzeExperiment(resultsTable, true);
disp('Results by Noise Level');
disp(LevelResults);

% Separate noise types
G = LevelResults(strcmp(LevelResults.NoiseType, ...
    'Gaussian'), :);

S = LevelResults(strcmp(LevelResults.NoiseType, ...
    'Salt & Pepper'), :);
noiseTables = {G, S};
plotLevelComparison(noiseTables, noiseLabels);
%% Find Best Method for Each Noise Level

fprintf('\nBest Methods by Noise Level\n');

for n = 1:2

    currentTable = noiseTables{n};
    levels = unique(currentTable.NoiseLevel);

    for j = 1:length(levels)

        T = currentTable( ...
            currentTable.NoiseLevel == levels(j), :);

        % Find highest average metrics
        [bestPSNR, p] = max(T.mean_PSNR);
        [bestSSIM, s] = max(T.mean_SSIM);

        fprintf('\n%s - Level %g\n', ...
            noiseLabels{n}, levels(j));

        fprintf('Best PSNR: %s = %.4f dB\n', ...
            T.Method{p}, bestPSNR);

        fprintf('Best SSIM: %s = %.4f\n', ...
            T.Method{s}, bestSSIM);

    end
end

%% Save Results

% Export noise-level results
writetable(LevelResults, ...
    fullfile(cfg.resultsDir, 'NoiseLevelResults.csv'));

saveas(gcf, fullfile(cfg.resultsDir, 'NoiseLevelComparison.png'));

disp('Noise Level Analysis completed successfully.');
%% Blocky Artifacts - all images
[~, tabs] = galleryWindow('Haar Blocky Artifacts');
for i = 1:numImages
    % Select strongest Gaussian noise
    j = numel(cfg.gaussianLevels);
    I = originalImages{i};
    A = {I,noiseSets{1}{i,j},hardSets{1}{i,j,1}, ...
        hardSets{1}{i,j,2},softSets{1}{i,j,1},softSets{1}{i,j,2}};
    labels = {'Original','Gaussian Noise - 30','Hard L2','Hard L3','Soft L2','Soft L3'};
    % Select crop dimensions
    [h,w] = size(I);
    rows = max(1,round(h/4)):min(h,round(h/4)+95);
    cols = max(1,round(w/4)):min(w,round(w/4)+95);
    % Add cropped views
    for k = 1:6
        A{k+6} = A{k}(rows,cols);
        labels{k+6} = ['Zoom - ' labels{k}];
    end
    galleryTab(tabs,images{i},A,labels,2,6, ...
        fullfile(outputDir,sprintf('BlockyArtifacts_%d.png',i)),[],true);
end
fprintf('\nOpen figures: %d\n',numel(findall(groot,'Type','figure')));
disp('Project completed successfully.');
end

function plotAverageComparison(GaussianResults, SPResults)
% Compare all methods across both metrics and noise families.
figure('Name', 'Denoising Methods Comparison', ...
    'NumberTitle', 'off');

% Gaussian Noise - PSNR
subplot(2,2,1);

bar(categorical(GaussianResults.Method), ...
    GaussianResults.mean_PSNR);

title('Gaussian Noise - PSNR');
ylabel('PSNR (dB)');
xtickangle(45);
grid on;

% Gaussian Noise - SSIM
subplot(2,2,2);

bar(categorical(GaussianResults.Method), ...
    GaussianResults.mean_SSIM);

title('Gaussian Noise - SSIM');
ylabel('SSIM');
ylim([0 1]);
xtickangle(45);
grid on;

% Salt & Pepper Noise - PSNR
subplot(2,2,3);

bar(categorical(SPResults.Method), ...
    SPResults.mean_PSNR);

title('Salt & Pepper - PSNR');
ylabel('PSNR (dB)');
xtickangle(45);
grid on;

% Salt & Pepper Noise - SSIM
subplot(2,2,4);

bar(categorical(SPResults.Method), ...
    SPResults.mean_SSIM);

title('Salt & Pepper - SSIM');
ylabel('SSIM');
ylim([0 1]);
xtickangle(45);
grid on;

sgtitle('Comparison of Denoising Methods');
end

function plotLevelComparison(noiseTables, noiseNames)
% Plot each method in ascending order of noise strength.
figure('Name', 'Comparison by Noise Level', ...
       'NumberTitle', 'off');
metrics = {'mean_PSNR', 'mean_SSIM'};
metricNames = {'PSNR (dB)', 'SSIM'};

for n = 1:2

    currentTable = noiseTables{n};

    levels = unique(currentTable.NoiseLevel);
    methodNames = unique(currentTable.Method);
    % Assign a color to each method
    plotColors = hsv(numel(methodNames));

    for m = 1:2

        subplot(2,2,(n-1)*2+m);
        hold on;

        for k = 1:length(methodNames)

            idx = strcmp(currentTable.Method, ...
                methodNames{k});

            data = currentTable(idx,:);
            % Sort by noise strength
            data = sortrows(data, 'NoiseLevel');

            plot(data.NoiseLevel, ...
                data.(metrics{m}), ...
                '-o', 'LineWidth', 1.5, 'Color', plotColors(k,:), ...
                'DisplayName', methodNames{k});

        end

        title([noiseNames{n}, ' - ', metricNames{m}]);
        xlabel('Noise Level');
        ylabel(metricNames{m});

        xticks(levels);
        grid on;
        legend('Location', 'best', 'FontSize', 7);

        hold off;

    end
end

sgtitle('Denoising Performance by Noise Level');
end

%% Local display helpers
% Create a figure with image tabs
function [f,tabs] = galleryWindow(name)
    f = figure('Name',name,'NumberTitle','off','Units','normalized', ...
        'Position',[0.04 0.08 0.92 0.82]);
    tabs = uitabgroup('Parent',f);
end

% Create and export an image gallery tab
function galleryTab(tabs,name,A,labels,nr,nc,path,scaled,zoom)
    t = uitab(tabs,'Title',name);
    layout = tiledlayout(t,nr,nc,'TileSpacing','compact','Padding','compact');
    title(layout,name,'Interpreter','none');
    for k = 1:numel(A)
        ax = nexttile(layout);
        % Scale Haar coefficients for display
        if ismember(k,scaled)
            imshow(A{k},[],'Parent',ax);
        else
            imshow(A{k},[0 1],'Parent',ax);
        end
        % Use nearest-neighbor display for zoomed crops
        if zoom && k > 6
            obj = findobj(ax,'Type','image');
            if isprop(obj,'Interpolation'), obj.Interpolation = 'nearest'; end
        end
        title(ax,labels{k},'Interpreter','none');
    end
    % Temporarily select tab for export
    old = tabs.SelectedTab;
    tabs.SelectedTab = t;
    drawnow;
    exportgraphics(layout,path,'Resolution',150);
    tabs.SelectedTab = old;
end

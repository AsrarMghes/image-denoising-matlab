function originalImages = loadExperimentImages(cfg)
%LOADEXPERIMENTIMAGES Prepare normalized grayscale inputs for all Haar depths.
images = cfg.images;
block = 2^max(cfg.haarLevels);
numImages = length(images);

% Allocate original image storage
originalImages = cell(1, numImages);

for i = 1:numImages

    % Read image
    I = imread(fullfile('images', images{i}));

    % Convert RGB to grayscale
    if size(I, 3) == 3
        I = rgb2gray(I);
    end

    % Convert to double [0,1]
    I = im2double(I);

    % Crop dimensions to multiples of the largest Haar block size
    [rows, cols] = size(I);

    rows = floor(rows / block) * block;
    cols = floor(cols / block) * block;

    I = I(1:rows, 1:cols);

    % Store original image
    originalImages{i} = I;

    fprintf('%s: %d x %d\n', ...
        images{i}, rows, cols);

end
end

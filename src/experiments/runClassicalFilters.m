function classical = runClassicalFilters(noise, cfg)
%RUNCLASSICALFILTERS Return per-family grids in the first five method slots.
% Complete each filter family before advancing to the next one.
gridSize = size(noise{1});
grids = repmat({cell(gridSize)}, numel(noise), 5);
for stage = 1:3
    for i = 1:gridSize(1)
        for j = 1:gridSize(2)
            for n = 1:numel(noise)
                input = noise{n}{i,j};
                switch stage
                    case 1
                        grids{n,1}{i,j} = MeanFilter(input, cfg.windows(1));
                        grids{n,2}{i,j} = MeanFilter(input, cfg.windows(2));
                    case 2
                        grids{n,3}{i,j} = GaussianFilter(input, cfg.filterSigma);
                    case 3
                        grids{n,4}{i,j} = MedianFilter(input, cfg.windows(1));
                        grids{n,5}{i,j} = MedianFilter(input, cfg.windows(2));
                end
            end
        end
    end
end
classical = {grids(1,:), grids(2,:)};
end

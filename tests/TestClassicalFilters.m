classdef TestClassicalFilters < matlab.unittest.TestCase
    methods (TestClassSetup)
        function addSourcePath(testCase)
            root = fileparts(fileparts(mfilename('fullpath')));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src', 'filters')));
        end
    end

    properties (Constant, Access = private)
        % Asymmetric input exposes padding errors at edges and corners.
        Image = reshape(mod((1:99).^2, 101), 9, 11) / 100
        Tol = 1e-12
    end

    properties (TestParameter)
        width = {3, 5}
    end

    methods (Test)
        function meanMatchesReference(tc, width)
            kernel = ones(width) / width^2;
            expected = imfilter(tc.Image, kernel, 'symmetric', 'same');
            tc.verifyEqual(MeanFilter(tc.Image, width), expected, 'AbsTol', tc.Tol);
        end

        function medianMatchesReference(tc, width)
            expected = medfilt2(tc.Image, [width width], 'symmetric');
            tc.verifyEqual(MedianFilter(tc.Image, width), expected);
        end

        function gaussianMatchesReference(tc)
            sigma = 1.2;
            side = 2 * ceil(3 * sigma) + 1;
            kernel = fspecial('gaussian', [side side], sigma);
            expected = imfilter(tc.Image, kernel, 'symmetric', 'same');
            tc.verifyEqual(GaussianFilter(tc.Image, sigma), expected, 'AbsTol', tc.Tol);
        end

        function preservesConstantAndSize(tc)
            x = 0.37 * ones(7, 13);
            outputs = {MeanFilter(x, 3), MeanFilter(x, 5), GaussianFilter(x, 1), ...
                       MedianFilter(x, 3), MedianFilter(x, 5)};
            for k = 1:numel(outputs)
                tc.verifySize(outputs{k}, size(x));
                tc.verifyEqual(outputs{k}, x, 'AbsTol', tc.Tol);
            end
        end
    end
end

classdef TestThresholding < matlab.unittest.TestCase
    methods (TestClassSetup)
        function addSourcePath(testCase)
            root = fileparts(fileparts(mfilename('fullpath')));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src', 'haar')));
        end
    end

    properties (TestParameter)
        method = {'hard', 'soft'}
    end

    methods (Test)
        function knownHardThreshold(tc)
            % LL = 1, horizontal pair difference = -0.4, other details = 0.2 and 0.
            x = [0.4 0.8; 0.2 0.6];
            y = HaarDenoising(x, 1, 0.25, 'hard');
            tc.verifyEqual(y, [0.3 0.7; 0.3 0.7], 'AbsTol', 1e-12);
        end

        function knownSoftThreshold(tc)
            % The surviving negative coefficient shrinks to -0.15.
            x = [0.4 0.8; 0.2 0.6];
            y = HaarDenoising(x, 1, 0.25, 'soft');
            tc.verifyEqual(y, [0.425 0.575; 0.425 0.575], 'AbsTol', 1e-12);
        end

        function zeroThreshold(tc, method)
            x = reshape(mod((1:128).^2, 131), 8, 16) / 130;
            y = HaarDenoising(x, 3, 0, method);
            tc.verifyLessThan(max(abs(x(:) - y(:))), 1e-10);
        end

        function deepestApproximation(tc, method)
            % Removing every detail leaves the mean of each 4-by-4 block.
            x = reshape((1:64) / 64, 8, 8);
            y = HaarDenoising(x, 2, 100, method);
            before = MultiLevelHaar(x, 2);
            after = MultiLevelHaar(y, 2);
            tc.verifyEqual(after(1:2,1:2), before(1:2,1:2), 'AbsTol', 1e-12);
            means = [14.5 46.5; 18.5 50.5] / 64;
            tc.verifyEqual(y, kron(means, ones(4)), 'AbsTol', 1e-12);
        end

        function knownUniversalThreshold(tc)
            % Each checkerboard block gives HH1 = 1. Use all 16 pixels in log(N).
            x = repmat(eye(2), 2, 2);
            [threshold, sigma] = UniversalThreshold(x);
            tc.verifyEqual(sigma, 1 / 0.6745, 'AbsTol', 1e-12);
            tc.verifyEqual(threshold, sqrt(2 * log(16)) / 0.6745, 'AbsTol', 1e-12);
        end

        function boundedOutput(tc, method)
            % Hard thresholding gives overshoot and undershoot before clipping.
            block = [1 0.8; 0.7 0];
            y = HaarDenoising([block, 1-block], 1, 0.3, method);
            tc.verifyGreaterThanOrEqual(y, 0);
            tc.verifyLessThanOrEqual(y, 1);
        end
    end
end

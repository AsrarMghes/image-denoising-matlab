classdef TestMetrics < matlab.unittest.TestCase
    methods (TestClassSetup)
        function addSourcePath(testCase)
            root = fileparts(fileparts(mfilename('fullpath')));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src', 'metrics')));
        end
    end

    methods (Test)
        function identicalImages(tc)
            x = uint8(reshape(mod(0:1023, 256), 32, 32));
            [p, s] = CalculateMetrics(x, x);
            tc.verifyEqual(p, Inf);
            tc.verifyEqual(s, 1, 'AbsTol', 1e-12);
        end

        function increasingDistortion(tc)
            % Uniform offsets have MSE equal to the squared offset.
            x = reshape(linspace(0.1, 0.6, 1024), 32, 32);
            [p1, s1] = CalculateMetrics(x, x + 0.1);
            [p2, s2] = CalculateMetrics(x, x + 0.2);
            tc.verifyEqual(p1, 20, 'AbsTol', 1e-10);
            tc.verifyEqual(p2, 20 * log10(5), 'AbsTol', 1e-10);
            tc.verifyLessThan(p2, p1);
            tc.verifyLessThan(s1, 1);
            tc.verifyLessThan(s2, s1);
            tc.verifyGreaterThan(s2, 0);
        end
    end
end

classdef TestHaarTransform < matlab.unittest.TestCase
    methods (TestClassSetup)
        function addSourcePath(testCase)
            root = fileparts(fileparts(mfilename('fullpath')));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src', 'haar')));
        end
    end

    properties (Constant, Access = private)
        Image = reshape(mod(37 * (0:383), 257), 16, 24) / 256
    end

    properties (TestParameter)
        depth = {2, 3}
    end

    methods (Test)
        function knownCoefficients(tc)
            % All four subbands have distinct values, including nonzero HH.
            x = [1 2; 3 8];
            expected = [7 -3; -4 2];
            tc.verifyEqual(HaarTransform(x), expected, 'AbsTol', 1e-12);
            tc.verifyEqual(InverseHaarTransform(expected), x, 'AbsTol', 1e-12);
        end

        function singleLevelRoundTrip(tc)
            y = InverseHaarTransform(HaarTransform(tc.Image));
            tc.verifyLessThan(max(abs(y(:) - tc.Image(:))), 1e-10);
        end

        function multilevelRoundTrip(tc, depth)
            c = MultiLevelHaar(tc.Image, depth);
            y = InverseMultiLevelHaar(c, depth);
            tc.verifyLessThan(max(abs(y(:) - tc.Image(:))), 1e-10);
        end

        function energyPreserved(tc)
            x = tc.Image;
            for level = 1:3
                c = MultiLevelHaar(x, level);
                tc.verifyEqual(sum(c(:).^2), sum(x(:).^2), 'RelTol', 1e-12);
            end
        end
    end
end

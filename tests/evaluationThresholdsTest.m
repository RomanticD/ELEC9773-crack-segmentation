classdef evaluationThresholdsTest < matlab.unittest.TestCase
    %evaluationThresholdsTest Tests adaptive threshold candidate generation.

    methods (TestClassSetup)
        function addSourceToPath(testCase)
            projectRoot = fileparts(fileparts(mfilename("fullpath")));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(projectRoot, "src"), IncludingSubfolders=true));
        end
    end

    methods (Test)
        function testIncludesFixedPreferredAndScoreAdaptiveCandidates(testCase)
            score = reshape(linspace(0.06, 0.15, 100), 10, 10);

            thresholds = crack.evaluationThresholds(score, 0.6);

            testCase.verifyTrue(ismember(0.20, thresholds));
            testCase.verifyTrue(ismember(0.60, thresholds));
            testCase.verifyTrue(any(thresholds > 0.12 & thresholds < 0.15));
            testCase.verifyEqual(thresholds, unique(thresholds, "sorted"));
        end

        function testDifferentScoreDistributionsProduceDifferentCandidates(testCase)
            low = reshape(linspace(0.04, 0.16, 100), 10, 10);
            high = reshape(linspace(0.50, 0.90, 100), 10, 10);

            lowThresholds = crack.evaluationThresholds(low);
            highThresholds = crack.evaluationThresholds(high);

            testCase.verifyNotEqual(lowThresholds, highThresholds);
            testCase.verifyTrue(any(lowThresholds > 0.12 & lowThresholds < 0.16));
            testCase.verifyTrue(any(highThresholds > 0.80 & highThresholds < 0.90));
        end
    end
end

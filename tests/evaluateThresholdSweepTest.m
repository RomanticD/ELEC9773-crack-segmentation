classdef evaluateThresholdSweepTest < matlab.unittest.TestCase
    %evaluateThresholdSweepTest Tests probability-threshold diagnostics.

    methods (TestClassSetup)
        function addSourceToPath(testCase)
            projectRoot = fileparts(fileparts(mfilename("fullpath")));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(projectRoot, "src"), IncludingSubfolders=true));
        end
    end

    methods (Test)
        function testChoosesHighestF1Threshold(testCase)
            score = [0.10 0.25 0.45; 0.15 0.55 0.90];
            truth = logical([0 0 1; 0 1 1]);

            results = crack.evaluateThresholdSweep(score, truth, [0.20 0.40 0.60]);

            testCase.verifyEqual(height(results), 3);
            testCase.verifyEqual(results.Threshold(results.IsBest), 0.40, AbsTol=1e-12);
            testCase.verifyEqual(results.F1(results.IsBest), 1, AbsTol=1e-12);
        end

        function testReportsZeroPrecisionForEmptyPrediction(testCase)
            score = zeros(2);
            truth = logical([1 0; 0 0]);

            results = crack.evaluateThresholdSweep(score, truth, [0.20 0.60]);

            testCase.verifyEqual(results.Precision, [0; 0]);
            testCase.verifyEqual(results.Recall, [0; 0]);
            testCase.verifyEqual(results.F1, [0; 0]);
            testCase.verifyEqual(results.PredictedPixels, [0; 0]);
            testCase.verifyTrue(results.IsBest(1));
        end


        function testAdaptiveSweepReachesLowScoreRange(testCase)
            score = [0.06 0.08 0.12 0.13; 0.07 0.10 0.14 0.15];
            truth = logical([0 0 0 1; 0 0 1 1]);

            results = crack.evaluateThresholdSweep(score, truth);

            testCase.verifyTrue(any(results.Threshold < 0.20));
            testCase.verifyGreaterThan(results.F1(results.IsBest), 0);
            testCase.verifyEqual(results.Threshold(results.IsBest), 0.125, AbsTol=1e-12);
        end

        function testSweepMetricsIncludeConfiguredPostprocessing(testCase)
            score = zeros(5);
            score(1, 1) = 0.9;
            score(3:4, 3:4) = 0.9;
            truth = false(5);
            truth(3:4, 3:4) = true;

            results = crack.evaluateThresholdSweep(score, truth, 0.5, 2);

            testCase.verifyEqual(results.Precision, 1);
            testCase.verifyEqual(results.Recall, 1);
            testCase.verifyEqual(results.F1, 1);
            testCase.verifyEqual(results.PredictedPixels, 4);
        end
    end
end

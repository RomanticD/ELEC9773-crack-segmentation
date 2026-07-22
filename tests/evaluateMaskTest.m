classdef evaluateMaskTest < matlab.unittest.TestCase
    %evaluateMaskTest Tests binary segmentation metric calculations.

    methods (TestClassSetup)
        function addSourceToPath(testCase)
            projectRoot = fileparts(fileparts(mfilename("fullpath")));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(projectRoot, "src"), IncludingSubfolders=true));
        end
    end

    methods (Test)
        function testPerfectMaskHasUnitScores(testCase)
            truth = logical([1 0; 0 1]);
            metrics = crack.evaluateMask(truth, truth);

            testCase.verifyEqual(metrics.Precision, 1);
            testCase.verifyEqual(metrics.Recall, 1);
            testCase.verifyEqual(metrics.F1, 1);
            testCase.verifyEqual(metrics.IoU, 1);
        end

        function testPartialMaskCountsErrors(testCase)
            truth = logical([1 0; 0 1]);
            predicted = logical([1 1; 0 0]);
            metrics = crack.evaluateMask(predicted, truth);

            testCase.verifyEqual(metrics.TP, 1);
            testCase.verifyEqual(metrics.FP, 1);
            testCase.verifyEqual(metrics.FN, 1);
            testCase.verifyEqual(metrics.TN, 1);
            testCase.verifyEqual(metrics.F1, 0.5, AbsTol=1e-12);
            testCase.verifyEqual(metrics.IoU, 1/3, AbsTol=1e-12);
        end

        function testEmptyPredictionUsesZeroReportingConvention(testCase)
            truth = logical([1 0; 0 0]);
            metrics = crack.evaluateMask(false(2), truth);

            testCase.verifyEqual(metrics.Precision, 0);
            testCase.verifyEqual(metrics.Recall, 0);
            testCase.verifyEqual(metrics.F1, 0);
            testCase.verifyEqual(metrics.IoU, 0);
            testCase.verifyFalse(any(isnan([metrics.Precision, metrics.Recall, ...
                metrics.F1, metrics.IoU])));
        end
    end
end

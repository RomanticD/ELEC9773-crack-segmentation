classdef segmentClassicalTest < matlab.unittest.TestCase
    %segmentClassicalTest Smoke tests the classical segmentation pipeline.

    methods (TestClassSetup)
        function addSourceToPath(testCase)
            projectRoot = fileparts(fileparts(mfilename("fullpath")));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(projectRoot, "src"), IncludingSubfolders=true));
        end
    end

    methods (Test)
        function testSyntheticDarkLineProducesMask(testCase)
            cfg = crack.defaultConfig(fileparts(fileparts(mfilename("fullpath"))));
            I = 0.65 .* ones(128, 128, 3);
            I(60:64, 15:115, :) = 0.05;

            result = crack.segmentClassical(I, cfg);

            testCase.verifySize(result.Mask, [128 128]);
            testCase.verifySize(result.WorkingMask, [480 640]);
            testCase.verifyGreaterThan(nnz(result.Mask), 0);
            testCase.verifyFalse(result.UsedFallback);
            testCase.verifyTrue(result.ScaleDetails.Enabled);
            testCase.verifyTrue(result.ScaleDetails.Resized);
            testCase.verifyEqual(result.ScaleDetails.OriginalSize, [128 128]);
            testCase.verifyEqual(result.ScaleDetails.WorkingSize, [480 640]);
        end

        function testPortraitInputPreservesWorkingOrientation(testCase)
            cfg = crack.defaultConfig(fileparts(fileparts(mfilename("fullpath"))));
            I = 0.65 .* ones(160, 96, 3);
            I(20:140, 46:50, :) = 0.05;

            result = crack.segmentClassical(I, cfg);

            testCase.verifyEqual(result.ScaleDetails.WorkingSize, [640 480]);
            testCase.verifyTrue(result.ScaleDetails.OrientationAdjusted);
            testCase.verifySize(result.Mask, [160 96]);
        end
    end
end

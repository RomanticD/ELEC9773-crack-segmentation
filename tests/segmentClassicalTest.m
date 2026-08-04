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

        function testOptionalAspectRatioPreservation(testCase)
            cfg = crack.defaultConfig(fileparts(fileparts(mfilename("fullpath"))));
            cfg.Classical.PreserveAspectRatio = true;
            I = 0.65 .* ones(128, 128, 3);
            I(62:66, 20:108, :) = 0.05;

            result = crack.segmentClassical(I, cfg);

            testCase.verifyEqual(result.ScaleDetails.RequestedWorkingSize, [480 640]);
            testCase.verifyEqual(result.ScaleDetails.WorkingSize, [480 480]);
            testCase.verifyEqual(result.ScaleDetails.ScaleFactor, [3.75 3.75], ...
                AbsTol=1e-12);
            testCase.verifySize(result.Mask, [128 128]);
        end

        function testMajorAxisFilterRejectsShortWideTexture(testCase)
            cfg = crack.defaultConfig(fileparts(fileparts(mfilename("fullpath"))));
            cfg.Classical.Method = "otsu";
            cfg.Classical.ScaleNormalization = false;
            cfg.Classical.MinArea = 1;
            cfg.Classical.MinMajorAxisLength = 60;
            cfg.Classical.CloseRadius = 0;
            cfg.Preprocess.GaussianSigma = 0.5;
            cfg.Preprocess.EnhancementBlend = 0;
            I = ones(128, 128, 3);
            I(22:25, 12:112, :) = 0;
            I(75:94, 75:94, :) = 0;

            result = crack.segmentClassical(I, cfg);

            testCase.verifyGreaterThan(nnz(result.Mask(18:29, 8:116)), 0);
            testCase.verifyEqual(nnz(result.Mask(70:99, 70:99)), 0);
        end
    end
end

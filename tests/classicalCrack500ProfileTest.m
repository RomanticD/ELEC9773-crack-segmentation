classdef classicalCrack500ProfileTest < matlab.unittest.TestCase
    %classicalCrack500ProfileTest Regression test for the reported UI sample.

    methods (TestClassSetup)
        function addSourceToPath(testCase)
            projectRoot = fileparts(fileparts(mfilename("fullpath")));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(projectRoot, "src"), IncludingSubfolders=true));
        end
    end

    methods (Test)
        function testFirstTrainingCropSuppressesAggregateTexture(testCase)
            projectRoot = fileparts(fileparts(mfilename("fullpath")));
            datasetRoot = fullfile(projectRoot, "datasets", ...
                "pavement crack datasets", "CRACK500");
            testCase.assumeTrue(isfolder(datasetRoot), ...
                "CRACK500 data is distributed separately.");
            samples = crack.loadDataset("CRACK500", projectRoot, "crops");
            sample = samples(samples.Id == "20160222_081011_1281_721", :);
            cfg = crack.defaultConfig(projectRoot);
            cfg = crack.applyClassicalProfile(cfg, "CRACK500", "crops");
            image = imread(sample.ImagePath(1));
            truth = crack.readMask(sample.MaskPath(1));

            result = crack.segmentClassical(image, cfg);
            metrics = crack.evaluateMask(result.Mask, truth);

            testCase.verifyGreaterThan(metrics.F1, 0.74);
            testCase.verifyGreaterThan(metrics.IoU, 0.59);
            testCase.verifyLessThan(metrics.PredictedCrackFraction, 0.09);
        end
    end
end

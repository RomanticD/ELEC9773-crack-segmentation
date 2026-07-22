classdef preprocessUnetBatchTest < matlab.unittest.TestCase
    %preprocessUnetBatchTest Tests U-Net preprocessing and augmentation.

    methods (TestClassSetup)
        function addSourceToPath(testCase)
            projectRoot = fileparts(fileparts(mfilename("fullpath")));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(projectRoot, "src"), IncludingSubfolders=true));
        end
    end

    methods (Test)
        function testAugmentedPairPreservesCrackLabels(testCase)
            originalRng = rng;
            testCase.addTeardown(@() rng(originalRng));
            rng(7, "twister");

            I = repmat(linspace(0, 1, 80), 3, 1);
            I = reshape(I, 10, 8, 3);
            crackMask = false(10, 8);
            crackMask(3:7, 4) = true;
            labels = categorical(uint8(crackMask), [0 1], {'background', 'crack'});
            data = {single(I), labels};

            augmentation = struct();
            augmentation.Enabled = true;
            augmentation.HorizontalFlipProbability = 1;
            augmentation.VerticalFlipProbability = 1;
            augmentation.Rotate90Probability = 1;
            augmentation.BrightnessJitter = 0;
            augmentation.ContrastJitter = 0;
            augmentation.GammaRange = [1 1];
            augmentation.NoiseProbability = 0;
            augmentation.GaussianNoiseVariance = 0;

            dataOut = crack.preprocessUnetBatch( ...
                data, [16 16 3], ["background", "crack"], augmentation);

            testCase.verifySize(dataOut{1}, [16 16 3]);
            testCase.verifySize(dataOut{2}, [16 16]);
            testCase.verifyClass(dataOut{1}, "single");
            testCase.verifyGreaterThan(nnz(dataOut{2} == "crack"), 0);
        end
    end
end

classdef segmentDeepLearningTest < matlab.unittest.TestCase
    %segmentDeepLearningTest Tests model-path inference metadata wiring.

    methods (TestClassSetup)
        function addSourceToPath(testCase)
            projectRoot = fileparts(fileparts(mfilename("fullpath")));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(projectRoot, "src"), IncludingSubfolders=true));
        end
    end

    methods (Test)
        function testModelPathAppliesSavedThresholdAndInputSize(testCase)
            modelPath = string(tempname) + ".mat";
            testCase.addTeardown(@() deleteIfPresent(modelPath));

            inputSize = [8 8 3];
            classNames = ["background", "crack"];
            bestThreshold = 0.77;
            inferenceMode = "resize";
            net = testNetwork(inputSize);
            save(modelPath, "net", "inputSize", "classNames", ...
                "bestThreshold", "inferenceMode");

            cfg = crack.defaultConfig();
            cfg.DeepLearning.CrackThreshold = 0.05;
            cfg.DeepLearning.ExecutionEnvironment = "cpu";
            I = uint8(randi([0 255], 11, 13, 3));

            result = crack.segmentDeepLearning(I, modelPath, cfg);

            testCase.verifyEqual(result.Threshold, bestThreshold, AbsTol=1e-12);
            testCase.verifySize(result.ModelInput, inputSize);
            testCase.verifySize(result.CrackScore, [11 13]);
            testCase.verifyEqual(result.Mask, result.CrackScore >= bestThreshold);
        end
    end
end

function net = testNetwork(inputSize)
layers = [
    imageInputLayer(inputSize, Normalization="none", Name="input")
    convolution2dLayer(1, 2, Name="scores")
    softmaxLayer(Name="softmax")];
net = dlnetwork(layers);
end

function deleteIfPresent(path)
if isfile(path)
    delete(path);
end
end

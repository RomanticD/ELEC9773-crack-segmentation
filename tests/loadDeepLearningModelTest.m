classdef loadDeepLearningModelTest < matlab.unittest.TestCase
    %loadDeepLearningModelTest Tests compatibility with saved model formats.

    methods (TestClassSetup)
        function addSourceToPath(testCase)
            projectRoot = fileparts(fileparts(mfilename("fullpath")));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(projectRoot, "src"), IncludingSubfolders=true));
        end
    end

    methods (Test)
        function testLoadsTopLevelMetadata(testCase)
            modelPath = temporaryModelPath(testCase);
            net = testNetwork([32 48 3]);
            inputSize = [32 48 3];
            classNames = ["background", "crack"];
            bestThreshold = 0.6;
            inferenceMode = "tiled";
            thresholdTable = table(0.5, 0.7, 0.8, 0.74, 0.59, ...
                'VariableNames', ["Threshold", "Precision", "Recall", "F1", "Crack_IoU"]);
            save(modelPath, "net", "inputSize", "classNames", ...
                "bestThreshold", "thresholdTable", "inferenceMode");

            [actualNet, metadata] = crack.loadDeepLearningModel(modelPath);

            testCase.verifyClass(actualNet, "dlnetwork");
            testCase.verifyEqual(metadata.ImageSize, inputSize);
            testCase.verifyEqual(metadata.ClassNames, classNames);
            testCase.verifyEqual(metadata.CrackThreshold, bestThreshold);
            testCase.verifyEqual(metadata.InferenceMode, inferenceMode);
            testCase.verifyEqual(metadata.NetworkVariable, "net");
            testCase.verifyEqual(metadata.ThresholdTable, thresholdTable);
        end

        function testLoadsLegacyModelInfo(testCase)
            modelPath = temporaryModelPath(testCase);
            net = testNetwork([24 24 3]);
            modelInfo = struct( ...
                ImageSize=[24 24 3], ...
                ClassNames=["background", "crack"], ...
                CrackThreshold=0.42, ...
                InferenceMode="resize");
            save(modelPath, "net", "modelInfo");

            [~, metadata] = crack.loadDeepLearningModel(modelPath);

            testCase.verifyEqual(metadata.ImageSize, modelInfo.ImageSize);
            testCase.verifyEqual(metadata.ClassNames, modelInfo.ClassNames);
            testCase.verifyEqual(metadata.CrackThreshold, modelInfo.CrackThreshold);
            testCase.verifyEqual(metadata.InferenceMode, modelInfo.InferenceMode);
        end

        function testInfersImageSizeWhenMetadataIsMissing(testCase)
            modelPath = temporaryModelPath(testCase);
            net = testNetwork([20 28 3]);
            save(modelPath, "net");

            [~, metadata] = crack.loadDeepLearningModel(modelPath);

            testCase.verifyEqual(metadata.ImageSize, [20 28 3]);
            testCase.verifyEmpty(metadata.ClassNames);
            testCase.verifyTrue(isnan(metadata.CrackThreshold));
            testCase.verifyEqual(metadata.InferenceMode, "");
        end

        function testRejectsFileWithoutNetwork(testCase)
            modelPath = temporaryModelPath(testCase);
            value = 1;
            save(modelPath, "value");

            testCase.verifyError(@() crack.loadDeepLearningModel(modelPath), ...
                "crack:loadDeepLearningModel:MissingNetwork");
        end
    end
end

function modelPath = temporaryModelPath(testCase)
modelPath = string(tempname) + ".mat";
testCase.addTeardown(@() deleteIfPresent(modelPath));
end

function deleteIfPresent(path)
if isfile(path)
    delete(path);
end
end

function net = testNetwork(inputSize)
layers = [
    imageInputLayer(inputSize, Normalization="none", Name="input")
    convolution2dLayer(1, 2, Name="scores")
    softmaxLayer(Name="softmax")];
net = dlnetwork(layers);
end

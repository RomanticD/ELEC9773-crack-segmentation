classdef prepareDeepLearningInputTest < matlab.unittest.TestCase
    %prepareDeepLearningInputTest Tests model-aware input intensity handling.

    methods (TestClassSetup)
        function addSourceToPath(testCase)
            projectRoot = fileparts(fileparts(mfilename("fullpath")));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(projectRoot, "src"), IncludingSubfolders=true));
        end
    end

    methods (Test)
        function testUsesByteDomainForByteScaleZScoreStatistics(testCase)
            net = testNetwork("zscore", 74, 69);
            I = uint8(cat(3, 10 .* ones(4), 20 .* ones(4), 30 .* ones(4)));

            [networkInput, displayInput, inputScale] = ...
                crack.prepareDeepLearningInput(I, net);

            testCase.verifyEqual(inputScale, single(255));
            testCase.verifyEqual(networkInput, single(I));
            testCase.verifyEqual(displayInput, im2single(I));
        end

        function testKeepsUnitDomainForUnitScaleStatistics(testCase)
            net = testNetwork("zscore", 0.5, 0.25);
            I = uint8(cat(3, 10 .* ones(4), 20 .* ones(4), 30 .* ones(4)));

            [networkInput, displayInput, inputScale] = ...
                crack.prepareDeepLearningInput(I, net);

            testCase.verifyEqual(inputScale, single(1));
            testCase.verifyEqual(networkInput, im2single(I));
            testCase.verifyEqual(displayInput, im2single(I));
        end
    end
end

function net = testNetwork(normalization, meanValue, standardDeviation)
channelMean = repmat(single(meanValue), 1, 1, 3);
channelDeviation = repmat(single(standardDeviation), 1, 1, 3);
layers = [
    imageInputLayer([8 8 3], ...
        Normalization=normalization, ...
        Mean=channelMean, ...
        StandardDeviation=channelDeviation, ...
        Name="input")
    convolution2dLayer(1, 2, Name="scores")
    softmaxLayer(Name="softmax")];
net = dlnetwork(layers);
end

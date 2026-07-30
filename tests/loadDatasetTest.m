classdef loadDatasetTest < matlab.unittest.TestCase
    %loadDatasetTest Tests dataset discovery and image/mask pairing.

    methods (TestClassSetup)
        function addSourceToPath(testCase)
            projectRoot = fileparts(fileparts(mfilename("fullpath")));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(projectRoot, "src"), IncludingSubfolders=true));
        end
    end

    methods (Test)
        function testCfdPairsAreDiscovered(testCase)
            projectRoot = fileparts(fileparts(mfilename("fullpath")));
            samples = crack.loadDataset("CFD", projectRoot);

            testCase.verifyGreaterThanOrEqual(height(samples), 118);
            testCase.verifyTrue(all(isfile(samples.ImagePath)));
            testCase.verifyTrue(all(isfile(samples.MaskPath)));
            testCase.verifyTrue(all(samples.Dataset == "CFD"));
        end

        function testDeepCrackPairsAreDiscovered(testCase)
            projectRoot = fileparts(fileparts(mfilename("fullpath")));
            samples = crack.loadDataset("DeepCrack", projectRoot);

            testCase.verifyGreaterThanOrEqual(height(samples), 500);
            testCase.verifyTrue(any(samples.Split == "train"));
            testCase.verifyTrue(any(samples.Split == "test"));
            testCase.verifyTrue(all(isfile(samples.ImagePath)));
            testCase.verifyTrue(all(isfile(samples.MaskPath)));
        end

        function testCrack500PairsAreDiscovered(testCase)
            projectRoot = fileparts(fileparts(mfilename("fullpath")));
            samples = crack.loadDataset("CRACK500", projectRoot);

            testCase.verifyGreaterThanOrEqual(height(samples), 3000);
            testCase.verifyTrue(any(samples.Split == "train"));
            testCase.verifyTrue(any(samples.Split == "val"));
            testCase.verifyTrue(any(samples.Split == "test"));
            testCase.verifyTrue(all(isfile(samples.ImagePath)));
            testCase.verifyTrue(all(isfile(samples.MaskPath)));
        end

        function testCrack500FullImagePairsAreDiscovered(testCase)
            projectRoot = fileparts(fileparts(mfilename("fullpath")));
            samples = crack.loadDataset("CRACK500", projectRoot, "full");

            testCase.verifyEqual(height(samples), 250);
            testCase.verifyEqual(nnz(samples.Split == "val"), 50);
            testCase.verifyEqual(nnz(samples.Split == "test"), 200);
            testCase.verifyTrue(all(isfile(samples.ImagePath)));
            testCase.verifyTrue(all(isfile(samples.MaskPath)));
        end
    end
end

classdef crackClassIndexTest < matlab.unittest.TestCase
    %crackClassIndexTest Tests model output-class resolution.

    methods (TestClassSetup)
        function addSourceToPath(testCase)
            projectRoot = fileparts(fileparts(mfilename("fullpath")));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(projectRoot, "src"), IncludingSubfolders=true));
        end
    end

    methods (Test)
        function testMatchesCrackCaseInsensitively(testCase)
            testCase.verifyEqual(crack.crackClassIndex(["Background", "Crack"], 2), 2);
        end

        function testRejectsMissingCrackClassInsteadOfGuessing(testCase)
            testCase.verifyError(@() crack.crackClassIndex(["road", "damage"], 2), ...
                "crack:crackClassIndex:MissingCrackClass");
        end

        function testRejectsChannelCountMismatch(testCase)
            testCase.verifyError(@() crack.crackClassIndex(["background", "crack"], 3), ...
                "crack:crackClassIndex:ChannelCountMismatch");
        end
    end
end

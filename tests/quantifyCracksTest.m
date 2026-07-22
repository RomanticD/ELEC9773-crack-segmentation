classdef quantifyCracksTest < matlab.unittest.TestCase
    %quantifyCracksTest Tests crack skeleton geometry measurements.

    methods (TestClassSetup)
        function addSourceToPath(testCase)
            projectRoot = fileparts(fileparts(mfilename("fullpath")));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(projectRoot, "src"), IncludingSubfolders=true));
        end
    end

    methods (Test)
        function testStraightCrackHasEndpointsAndOrientation(testCase)
            mask = false(64, 64);
            mask(32, 12:52) = true;

            [summary, components] = crack.quantifyCracks(mask, ...
                MinSegmentLength=5);

            testCase.verifyEqual(summary.ComponentCount, 1);
            testCase.verifyEqual(summary.BranchPointCount, 0);
            testCase.verifyEqual(summary.EndPointCount, 2);
            testCase.verifyGreaterThanOrEqual(summary.TotalSegmentLengthPixels, 40);
            testCase.verifyEqual(components.OrientationDegrees(1), 0, AbsTol=1);
        end

        function testBranchingCrackReportsBranchPoint(testCase)
            mask = false(64, 64);
            mask(32, 12:52) = true;
            mask(16:32, 32) = true;

            summary = crack.quantifyCracks(mask, MinSegmentLength=5);

            testCase.verifyGreaterThan(summary.BranchPointCount, 0);
            testCase.verifyGreaterThanOrEqual(summary.EndPointCount, 3);
        end
    end
end

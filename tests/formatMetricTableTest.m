classdef formatMetricTableTest < matlab.unittest.TestCase
    %formatMetricTableTest Tests user-facing metric formatting.

    methods (TestClassSetup)
        function addSourceToPath(testCase)
            projectRoot = fileparts(fileparts(mfilename("fullpath")));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(projectRoot, "src"), IncludingSubfolders=true));
        end
    end

    methods (Test)
        function testFormatsNonApplicableValuesWithoutNaNText(testCase)
            rows = table("Current sample", "Classical", NaN, 0, 0.25, 0, 0, 0.0125, ...
                "Single result", 'VariableNames', ["Scope", "Method", ...
                "Threshold", "Precision", "Recall", "F1", "IoU", "RuntimeSeconds", "Selection"]);

            displayRows = crack.formatMetricTable(rows);

            testCase.verifyEqual(displayRows.Threshold, "N/A");
            testCase.verifyEqual(displayRows.Precision, "0.0000");
            testCase.verifyEqual(displayRows.Recall, "0.2500");
            testCase.verifyEqual(displayRows.RuntimeSeconds, "12.5");
            testCase.verifyFalse(any(contains(string(displayRows{1, :}), "NaN")));
        end
    end
end

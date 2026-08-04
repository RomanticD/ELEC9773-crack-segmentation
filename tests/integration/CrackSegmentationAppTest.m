classdef CrackSegmentationAppTest < matlab.unittest.TestCase
    %CrackSegmentationAppTest Desktop integration tests for custom-model UI state.

    properties
        App
    end

    methods (TestClassSetup)
        function addProjectPaths(testCase)
            projectRoot = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(projectRoot, "src"), IncludingSubfolders=true));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(projectRoot, "apps")));
        end
    end

    methods (TestMethodSetup)
        function createApp(testCase)
            testCase.App = CrackSegmentationApp();
            testCase.addTeardown(@() delete(testCase.App));
        end
    end

    methods (Test)
        function testCrack500ClassicalUsesCropProfile(testCase)
            figureHandle = findAppFigure();
            datasetDropDown = findDatasetDropDown(figureHandle);
            testCase.verifyTrue(any(string(datasetDropDown.Items) == "CRACK500 Full"));
            datasetDropDown.Value = "CRACK500 Full";
            invokeCallback(datasetDropDown.ValueChangedFcn, datasetDropDown);
            sampleDropDown = findSampleDropDown(figureHandle);
            testCase.verifyNumElements(sampleDropDown.Items, 250);
            testCase.verifyTrue(contains(string(sampleDropDown.Value), " | val/"));
            datasetDropDown.Value = "CRACK500";
            invokeCallback(datasetDropDown.ValueChangedFcn, datasetDropDown);
            testCase.verifyTrue(startsWith(string(sampleDropDown.Value), ...
                "1 | train/20160222_081011_1281_721"));

            runButton = findButton(figureHandle, "Classical");
            invokeCallback(runButton.ButtonPushedFcn, runButton);
            evaluateButton = findButton(figureHandle, "Eval Classical");
            invokeCallback(evaluateButton.ButtonPushedFcn, evaluateButton);
            metricTable = findOne(figureHandle, 'matlab.ui.control.Table');
            classicalRow = metricTable.Data.Method == "Classical";

            testCase.verifyEqual(nnz(classicalRow), 1);
            testCase.verifyGreaterThan(str2double(metricTable.Data.F1(classicalRow)), 0.74);
            testCase.verifyGreaterThan(str2double(metricTable.Data.IoU(classicalRow)), 0.59);
        end

        function testCustomDeepCrackResultsResetAndDifferBySample(testCase)
            projectRoot = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            modelPath = fullfile(projectRoot, "models", "T5_crack_unet_v2.mat");
            figureHandle = findAppFigure();

            datasetDropDown = findDatasetDropDown(figureHandle);
            datasetDropDown.Value = "DeepCrack";
            invokeCallback(datasetDropDown.ValueChangedFcn, datasetDropDown);

            testCase.App.loadCustomModelFile(modelPath);
            metricTable = findOne(figureHandle, 'matlab.ui.control.Table');
            testCase.verifyTrue(any(metricTable.Data.Scope == "Model file (fixed)"));
            testCase.verifyTrue(any(metricTable.Data.Selection == "Saved—not current"));

            runButton = findButton(figureHandle, "Run Custom");
            testCase.verifyEqual(string(runButton.Visible), "on");
            invokeCallback(runButton.ButtonPushedFcn, runButton);
            evaluateButton = findButton(figureHandle, "Eval Custom");
            invokeCallback(evaluateButton.ButtonPushedFcn, evaluateButton);
            firstBestF1 = selectedCurrentF1(metricTable.Data);
            testCase.verifyGreaterThan(firstBestF1, 0);
            testCase.verifyFalse(any(contains(string(metricTable.Data{:,:}), "NaN"), "all"));

            sampleDropDown = findSampleDropDown(figureHandle);
            sampleDropDown.Value = sampleDropDown.Items{2};
            invokeCallback(sampleDropDown.ValueChangedFcn, sampleDropDown);
            testCase.verifyEqual(height(metricTable.Data), 0, ...
                "Changing the image must clear both current and saved rows.");
            testCase.verifyEqual(string(runButton.Visible), "on", ...
                "The loaded custom model should remain available after changing images.");
            invokeCallback(runButton.ButtonPushedFcn, runButton);
            thresholdField = findOne(figureHandle, 'matlab.ui.control.NumericEditField');
            testCase.verifyEqual(thresholdField.Value, 0.60, ...
                "Running on a new image must restore the model's saved threshold instead of reusing the previous image's optimum.", ...
                AbsTol=1e-12);
            evaluateButton = findButton(figureHandle, "Eval Custom");
            invokeCallback(evaluateButton.ButtonPushedFcn, evaluateButton);
            secondBestF1 = selectedCurrentF1(metricTable.Data);
            testCase.verifyGreaterThan(secondBestF1, 0);
            testCase.verifyGreaterThan(abs(secondBestF1 - firstBestF1), 1e-6);
            testCase.verifyFalse(any(contains(string(metricTable.Data{:,:}), "NaN"), "all"));
        end
    end
end

function figureHandle = findAppFigure()
figures = findall(groot, '-isa', 'matlab.ui.Figure', 'Name', 'Crack Segmentation');
if isempty(figures)
    error("CrackSegmentationAppTest:MissingFigure", "App figure was not created.");
end
figureHandle = figures(1);
end

function dropDown = findDatasetDropDown(figureHandle)
dropDowns = findall(figureHandle, '-isa', 'matlab.ui.control.DropDown');
isDataset = arrayfun(@(item) any(string(item.Items) == "DeepCrack"), dropDowns);
dropDown = dropDowns(isDataset);
if ~isscalar(dropDown)
    error("CrackSegmentationAppTest:DatasetDropDown", "Dataset dropdown was not unique.");
end
end

function dropDown = findSampleDropDown(figureHandle)
dropDowns = findall(figureHandle, '-isa', 'matlab.ui.control.DropDown');
isDataset = arrayfun(@(item) any(string(item.Items) == "DeepCrack"), dropDowns);
dropDown = dropDowns(~isDataset);
if ~isscalar(dropDown)
    error("CrackSegmentationAppTest:SampleDropDown", "Sample dropdown was not unique.");
end
end

function button = findButton(figureHandle, text)
buttons = findall(figureHandle, '-isa', 'matlab.ui.control.Button');
matches = arrayfun(@(item) string(item.Text) == string(text), buttons);
button = buttons(matches);
if ~isscalar(button)
    error("CrackSegmentationAppTest:Button", "Button '%s' was not unique.", text);
end
end

function component = findOne(figureHandle, className)
components = findall(figureHandle, '-isa', className);
if ~isscalar(components)
    error("CrackSegmentationAppTest:Component", "Component '%s' was not unique.", className);
end
component = components;
end

function invokeCallback(callback, source)
callback(source, []);
drawnow;
end

function f1 = selectedCurrentF1(rows)
selected = rows.Scope == "Current sweep*" & rows.Selection == "Best current*";
if nnz(selected) ~= 1
    error("CrackSegmentationAppTest:SelectedRow", ...
        "Expected exactly one selected current-sweep row.");
end
f1 = str2double(rows.F1(selected));
end

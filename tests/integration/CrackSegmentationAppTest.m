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

        function testCrack500BuiltInUsesT5Default(testCase)
            figureHandle = findAppFigure();
            datasetDropDown = findDatasetDropDown(figureHandle);
            datasetDropDown.Value = "CRACK500";
            invokeCallback(datasetDropDown.ValueChangedFcn, datasetDropDown);

            runButton = findButton(figureHandle, "Built-in U-Net");
            invokeCallback(runButton.ButtonPushedFcn, runButton);

            thresholdField = findOne(figureHandle, 'matlab.ui.control.NumericEditField');
            testCase.verifyEqual(thresholdField.Value, 0.60, ...
                "The CRACK500 built-in must adopt T5's saved threshold metadata.", ...
                AbsTol=1e-12);
            mask = singleImageCData(findAxesByTitle(figureHandle, ...
                "Built-in U-Net Mask"));
            testCase.verifyGreaterThan(nnz(mask), 0);

            evaluateButton = findButton(figureHandle, "Eval Built-in");
            invokeCallback(evaluateButton.ButtonPushedFcn, evaluateButton);
            metricTable = findOne(figureHandle, 'matlab.ui.control.Table');
            selected = metricTable.Data.Scope == "Current sweep*" & ...
                metricTable.Data.Method == "Built-in U-Net" & ...
                metricTable.Data.Selection == "Best current*";
            testCase.verifyEqual(nnz(selected), 1);
            testCase.verifyGreaterThan(str2double(metricTable.Data.F1(selected)), 0.5);
        end

        function testDeepCrackBuiltInUsesT5Default(testCase)
            verifyT5DefaultForDataset(testCase, findAppFigure(), "DeepCrack");
        end

        function testCrack500FullBuiltInUsesT5Default(testCase)
            verifyT5DefaultForDataset(testCase, findAppFigure(), "CRACK500 Full");
        end

        function testCfdBuiltInUsesT5Default(testCase)
            verifyT5DefaultForDataset(testCase, findAppFigure(), "CFD");
        end

        function testCustomT5Crack500UiLifecycle(testCase)
            projectRoot = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            modelPath = fullfile(projectRoot, "models", "T5_crack_unet_v2.mat");
            figureHandle = findAppFigure();

            datasetDropDown = findDatasetDropDown(figureHandle);
            datasetDropDown.Value = "CRACK500";
            invokeCallback(datasetDropDown.ValueChangedFcn, datasetDropDown);

            testCase.App.loadCustomModelFile(modelPath);
            metricTable = findOne(figureHandle, 'matlab.ui.control.Table');
            testCase.verifyTrue(any(metricTable.Data.Scope == "Model file (fixed)"));
            testCase.verifyTrue(any(metricTable.Data.Selection == "Saved—not current"));

            runButton = findButton(figureHandle, "Run Custom");
            testCase.verifyEqual(string(runButton.Visible), "on");
            invokeCallback(runButton.ButtonPushedFcn, runButton);
            firstInput = singleImageCData(findAxesByTitle(figureHandle, "Input"));
            deepAxes = findAxesByTitle(figureHandle, ...
                "Custom: T5_crack_unet_v2 Mask");
            overlayAxes = findAxesByTitle(figureHandle, ...
                "Custom: T5_crack_unet_v2 Overlay");
            firstMask = singleImageCData(deepAxes);
            firstOverlay = singleImageCData(overlayAxes);
            testCase.verifySize(firstMask, [360 640]);
            testCase.verifyGreaterThan(nnz(firstMask), 0, ...
                "T5 must not produce the same empty mask caused by a [0,1]/[0,255] input-scale mismatch.");
            testCase.verifyEqual(firstOverlay, ...
                crack.overlayMask(firstInput, firstMask, [0 0.35 1], 0.45), ...
                AbsTol=1e-12);

            evaluateButton = findButton(figureHandle, "Eval Custom");
            testCase.verifyEqual(string(evaluateButton.Enable), "on");
            invokeCallback(evaluateButton.ButtonPushedFcn, evaluateButton);
            firstBestF1 = selectedCurrentF1(metricTable.Data);
            testCase.verifyGreaterThan(firstBestF1, 0.5);
            testCase.verifyFalse(any(contains(string(metricTable.Data{:,:}), "NaN"), "all"));
            verifyCurrentCustomRows(testCase, metricTable.Data);
            evaluatedFirstMask = singleImageCData(findAxesByTitle(figureHandle, ...
                "Custom: T5_crack_unet_v2 Mask"));
            evaluatedFirstOverlay = singleImageCData(findAxesByTitle(figureHandle, ...
                "Custom: T5_crack_unet_v2 Overlay"));
            testCase.verifyEqual(evaluatedFirstOverlay, ...
                crack.overlayMask(firstInput, evaluatedFirstMask, [0 0.35 1], 0.45), ...
                AbsTol=1e-12);

            sampleDropDown = findSampleDropDown(figureHandle);
            sampleDropDown.Value = sampleDropDown.Items{2};
            invokeCallback(sampleDropDown.ValueChangedFcn, sampleDropDown);
            testCase.verifyFalse(any(metricTable.Data.Scope == "Current sweep*"), ...
                "Changing the image must clear the previous image's evaluation rows.");
            testCase.verifyEmpty(findall(deepAxes, Type="Image"));
            testCase.verifyEmpty(findall(overlayAxes, Type="Image"));
            testCase.verifyEqual(string(evaluateButton.Enable), "off");
            testCase.verifyEqual(string(runButton.Visible), "on", ...
                "The loaded custom model should remain available after changing images.");
            invokeCallback(runButton.ButtonPushedFcn, runButton);
            thresholdField = findOne(figureHandle, 'matlab.ui.control.NumericEditField');
            testCase.verifyEqual(thresholdField.Value, 0.60, ...
                "Running on a new image must restore the model's saved threshold instead of reusing the previous image's optimum.", ...
                AbsTol=1e-12);
            secondInput = singleImageCData(findAxesByTitle(figureHandle, "Input"));
            secondMask = singleImageCData(findAxesByTitle(figureHandle, ...
                "Custom: T5_crack_unet_v2 Mask"));
            secondOverlay = singleImageCData(findAxesByTitle(figureHandle, ...
                "Custom: T5_crack_unet_v2 Overlay"));
            testCase.verifyGreaterThan(nnz(secondMask), 0);
            testCase.verifyFalse(isequal(firstMask, secondMask), ...
                "Changing samples must generate a new prediction instead of reusing the previous mask.");
            testCase.verifyEqual(secondOverlay, ...
                crack.overlayMask(secondInput, secondMask, [0 0.35 1], 0.45), ...
                AbsTol=1e-12);

            evaluateButton = findButton(figureHandle, "Eval Custom");
            invokeCallback(evaluateButton.ButtonPushedFcn, evaluateButton);
            secondBestF1 = selectedCurrentF1(metricTable.Data);
            testCase.verifyGreaterThan(secondBestF1, 0.5);
            verifyCurrentCustomRows(testCase, metricTable.Data);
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

function axesHandle = findAxesByTitle(figureHandle, titleText)
axesHandles = findall(figureHandle, '-isa', 'matlab.ui.control.UIAxes');
matches = arrayfun(@(item) hasTitle(item, titleText), axesHandles);
axesHandle = axesHandles(matches);
if ~isscalar(axesHandle)
    error("CrackSegmentationAppTest:Axes", ...
        "Axes titled '%s' was not unique.", titleText);
end
end

function tf = hasTitle(axesHandle, titleText)
actual = string(axesHandle.Title.String);
tf = isscalar(actual) && actual == string(titleText);
end

function data = singleImageCData(axesHandle)
images = findall(axesHandle, Type="Image");
if ~isscalar(images)
    error("CrackSegmentationAppTest:Image", ...
        "Expected exactly one image in axes titled '%s'.", axesHandle.Title.String);
end
data = images.CData;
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

function verifyCurrentCustomRows(testCase, rows)
isCurrent = rows.Scope == "Current sweep*" & ...
    rows.Method == "Custom: T5_crack_unet_v2";
testCase.verifyTrue(any(isCurrent));
testCase.verifyEqual(nnz(isCurrent & rows.Selection == "Best current*"), 1);
numericColumns = ["Threshold", "Precision", "Recall", "F1", "IoU"];
values = str2double(rows{isCurrent, numericColumns});
testCase.verifyTrue(all(isfinite(values), "all"));
end

function verifyT5DefaultForDataset(testCase, figureHandle, datasetName)
datasetDropDown = findDatasetDropDown(figureHandle);
datasetDropDown.Value = datasetName;
invokeCallback(datasetDropDown.ValueChangedFcn, datasetDropDown);

runButton = findButton(figureHandle, "Built-in U-Net");
invokeCallback(runButton.ButtonPushedFcn, runButton);

thresholdField = findOne(figureHandle, 'matlab.ui.control.NumericEditField');
testCase.verifyEqual(thresholdField.Value, 0.60, ...
    "T5 must use its saved threshold for every dataset.", AbsTol=1e-12);
mask = singleImageCData(findAxesByTitle(figureHandle, "Built-in U-Net Mask"));
testCase.verifyGreaterThan(nnz(mask), 0, ...
    "T5 must produce a nonempty preview on the first sample.");
end

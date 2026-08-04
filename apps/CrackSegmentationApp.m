classdef CrackSegmentationApp < handle
    %CrackSegmentationApp Interactive crack segmentation comparison app.

    properties (Access = private)
        UIFigure
        Grid
        ControlGrid
        DatasetDropDown
        SampleDropDown
        UploadImageButton
        UploadFolderButton
        RunClassicalButton
        RunBuiltInButton
        LoadCustomModelButton
        RunCustomButton
        EvaluateButton
        ThresholdField
        ExportButton
        StatusLabel
        MetricsTable
        InputAxes
        GroundTruthAxes
        ClassicalAxes
        DeepAxes
        OverlayAxes
        ComparisonAxes

        Config
        Samples table
        SampleKeys string
        UploadedSamples table
        CurrentImage
        CurrentTruth
        CurrentSampleId string = ""
        CurrentSampleExportStem string = ""
        ClassicalResult
        DeepResult
        CustomResult
        DisplayedDeepResult
        DisplayedDeepMethod string = ""
        ClassicalElapsedSeconds double = NaN
        ClassicalProfileName string = "baseline-v1"
        BuiltInElapsedSeconds double = NaN
        CustomElapsedSeconds double = NaN
        DisplayedDeepElapsedSeconds double = NaN
        ActiveMethod string = ""
        DeepModelPath string = ""
        DeepNet
        DeepModelMetadata
        BuiltInModelThreshold double = 0.30
        BuiltInThreshold double = 0.30
        BuiltInInferenceMode string = "resize"
        CustomModelPath string = ""
        CustomNet
        CustomModelMetadata
        CustomModelThreshold double = 0.30
        CustomThreshold double = 0.30
        CustomInferenceMode string = "resize"
        SavedModelMetricRows table
        CurrentMetricRows table
    end

    methods (Access = public)
        function app = CrackSegmentationApp()
            projectRoot = fileparts(fileparts(mfilename("fullpath")));
            addpath(genpath(fullfile(projectRoot, "src")));
            app.Config = crack.defaultConfig(projectRoot);
            createComponents(app);
            loadDataset(app, "CFD");
            loadCurrentSample(app);

            if nargout == 0
                clear app
            end
        end

        function delete(app)
            if ~isempty(app.UIFigure) && isvalid(app.UIFigure)
                delete(app.UIFigure);
            end
        end

        function loadCustomModelFile(app, modelPath)
            %loadCustomModelFile Load a custom model without a file dialog.
            modelPath = string(modelPath);
            loadCustomModelFromPath(app, modelPath);
            [~, modelName, extension] = fileparts(modelPath);
            if isempty(app.SavedModelMetricRows)
                detail = "No saved validation table was found.";
            else
                detail = "Saved model-level validation is shown below; it is not a result for the current image.";
            end
            setStatus(app, "Loaded custom model " + modelName + extension + ". " + ...
                detail + " Run Custom is now available.");
        end
    end

    methods (Access = private)
        function createComponents(app)
            app.UIFigure = uifigure(Name="Crack Segmentation", ...
                Position=[80 80 1320 820]);

            app.Grid = uigridlayout(app.UIFigure, [2 1]);
            app.Grid.RowHeight = {"fit", "1x"};
            app.Grid.ColumnWidth = {"1x"};
            app.Grid.Padding = [10 10 10 10];
            app.Grid.RowSpacing = 8;

            app.ControlGrid = uigridlayout(app.Grid, [3 15]);
            app.ControlGrid.RowHeight = {"fit", "fit", 160};
            app.ControlGrid.ColumnWidth = {50, 95, 45, 105, 55, 55, ...
                80, 100, 105, 0, 100, 65, 60, 72, "1x"};
            app.ControlGrid.RowSpacing = 5;
            app.ControlGrid.ColumnSpacing = 6;

            datasetLabel = uilabel(app.ControlGrid, Text="Dataset");
            datasetLabel.Layout.Row = 1;
            datasetLabel.Layout.Column = 1;
            app.DatasetDropDown = uidropdown(app.ControlGrid, ...
                Items=["CFD", "DeepCrack", "CRACK500", "CRACK500 Full"], ...
                Value="CFD", ...
                ValueChangedFcn=@(~,~) datasetChanged(app));
            app.DatasetDropDown.Layout.Row = 1;
            app.DatasetDropDown.Layout.Column = 2;

            sampleLabel = uilabel(app.ControlGrid, Text="Sample");
            sampleLabel.Layout.Row = 1;
            sampleLabel.Layout.Column = 3;
            app.SampleDropDown = uidropdown(app.ControlGrid, ...
                ValueChangedFcn=@(~,~) loadCurrentSample(app));
            app.SampleDropDown.Layout.Row = 1;
            app.SampleDropDown.Layout.Column = 4;

            app.UploadImageButton = uibutton(app.ControlGrid, Text="Image", ...
                ButtonPushedFcn=@(~,~) uploadImage(app));
            app.UploadImageButton.Layout.Row = 1;
            app.UploadImageButton.Layout.Column = 5;

            app.UploadFolderButton = uibutton(app.ControlGrid, Text="Folder", ...
                ButtonPushedFcn=@(~,~) uploadFolder(app));
            app.UploadFolderButton.Layout.Row = 1;
            app.UploadFolderButton.Layout.Column = 6;

            app.RunClassicalButton = uibutton(app.ControlGrid, Text="Classical", ...
                Tooltip="Run classical segmentation (no model required)", ...
                ButtonPushedFcn=@(~,~) runClassical(app));
            app.RunClassicalButton.Layout.Row = 1;
            app.RunClassicalButton.Layout.Column = 7;

            app.RunBuiltInButton = uibutton(app.ControlGrid, Text="Built-in U-Net", ...
                Tooltip="Run the dataset-aware built-in U-Net", ...
                ButtonPushedFcn=@(~,~) runBuiltInUnet(app));
            app.RunBuiltInButton.Layout.Row = 1;
            app.RunBuiltInButton.Layout.Column = 8;

            app.LoadCustomModelButton = uibutton(app.ControlGrid, Text="Load Custom...", ...
                Tooltip="Load a custom trained U-Net MAT file", ...
                ButtonPushedFcn=@(~,~) loadCustomModel(app));
            app.LoadCustomModelButton.Layout.Row = 1;
            app.LoadCustomModelButton.Layout.Column = 9;

            app.RunCustomButton = uibutton(app.ControlGrid, Text="Run Custom", ...
                Visible="off", ...
                Tooltip="Run the loaded custom model", ...
                ButtonPushedFcn=@(~,~) runCustomModel(app));
            app.RunCustomButton.Layout.Row = 1;
            app.RunCustomButton.Layout.Column = 10;

            app.EvaluateButton = uibutton(app.ControlGrid, Text="Evaluate Active", ...
                Enable="off", ...
                Tooltip="Evaluate only the most recently run method; U-Nets use the same adaptive threshold sweep", ...
                ButtonPushedFcn=@(~,~) evaluateCurrentSample(app));
            app.EvaluateButton.Layout.Row = 1;
            app.EvaluateButton.Layout.Column = 11;

            thresholdLabel = uilabel(app.ControlGrid, Text="Preview θ");
            thresholdLabel.Layout.Row = 1;
            thresholdLabel.Layout.Column = 12;

            app.ThresholdField = uieditfield(app.ControlGrid, "numeric", ...
                Value=app.Config.DeepLearning.CrackThreshold, ...
                Limits=[0 1], ...
                ValueDisplayFormat="%.2f", ...
                ValueChangedFcn=@(~,~) thresholdChanged(app), ...
                Tooltip="Preview threshold for the displayed U-Net method; Evaluate performs an adaptive sweep");
            app.ThresholdField.Layout.Row = 1;
            app.ThresholdField.Layout.Column = 13;

            app.ExportButton = uibutton(app.ControlGrid, Text="Export", ...
                ButtonPushedFcn=@(~,~) exportReview(app));
            app.ExportButton.Layout.Row = 1;
            app.ExportButton.Layout.Column = 14;

            app.StatusLabel = uilabel(app.ControlGrid, Text="Ready");
            app.StatusLabel.Layout.Row = 2;
            app.StatusLabel.Layout.Column = [1 15];

            app.SavedModelMetricRows = emptyMetricRows();
            app.CurrentMetricRows = emptyMetricRows();
            app.MetricsTable = uitable(app.ControlGrid, ...
                Data=emptyMetricRows(), ...
                ColumnName={"Scope", "Method", "Threshold", "Precision", "Recall", ...
                "F1", "IoU", "Runtime (ms)", "Selection"}, ...
                ColumnWidth={140, "2x", 80, 80, 80, 80, 80, 100, "1x"});
            app.MetricsTable.Layout.Row = 3;
            app.MetricsTable.Layout.Column = [1 15];

            axesGrid = uigridlayout(app.Grid, [2 3]);
            axesGrid.RowHeight = {"1x", "1x"};
            axesGrid.ColumnWidth = {"1x", "1x", "1x"};
            axesGrid.Padding = [0 0 0 0];
            axesGrid.RowSpacing = 8;
            axesGrid.ColumnSpacing = 8;

            app.InputAxes = uiaxes(axesGrid);
            app.InputAxes.Layout.Row = 1;
            app.InputAxes.Layout.Column = 1;
            title(app.InputAxes, "Input");

            app.GroundTruthAxes = uiaxes(axesGrid);
            app.GroundTruthAxes.Layout.Row = 1;
            app.GroundTruthAxes.Layout.Column = 2;
            title(app.GroundTruthAxes, "Ground Truth");

            app.ClassicalAxes = uiaxes(axesGrid);
            app.ClassicalAxes.Layout.Row = 1;
            app.ClassicalAxes.Layout.Column = 3;
            title(app.ClassicalAxes, "Classical");

            app.DeepAxes = uiaxes(axesGrid);
            app.DeepAxes.Layout.Row = 2;
            app.DeepAxes.Layout.Column = 1;
            title(app.DeepAxes, "U-Net");

            app.OverlayAxes = uiaxes(axesGrid);
            app.OverlayAxes.Layout.Row = 2;
            app.OverlayAxes.Layout.Column = 2;
            title(app.OverlayAxes, "Overlay");

            app.ComparisonAxes = uiaxes(axesGrid);
            app.ComparisonAxes.Layout.Row = 2;
            app.ComparisonAxes.Layout.Column = 3;
            title(app.ComparisonAxes, "Classical vs U-Net");

        end

        function datasetChanged(app)
            datasetName = string(app.DatasetDropDown.Value);
            if datasetName == "Uploaded"
                loadUploadedSamples(app);
            else
                loadDataset(app, datasetName);
            end
            loadCurrentSample(app);
        end

        function configureDefaultModel(app, datasetName)
            if nargin < 2 || strlength(string(datasetName)) == 0
                datasetName = app.Config.DatasetName;
            end

            datasetName = string(datasetName);
            candidates = defaultModelCandidates(app, datasetName);
            for i = 1:height(candidates)
                if isfile(candidates.ModelPath(i))
                    app.Config.DeepLearning.ModelFile = candidates.ModelPath(i);
                    app.Config.DeepLearning.CrackThreshold = candidates.Threshold(i);
                    app.Config.DeepLearning.InferenceMode = candidates.InferenceMode(i);
                    app.DeepModelPath = candidates.ModelPath(i);
                    app.DeepNet = [];
                    app.DeepModelMetadata = [];
                    app.BuiltInModelThreshold = candidates.Threshold(i);
                    app.BuiltInThreshold = candidates.Threshold(i);
                    app.BuiltInInferenceMode = candidates.InferenceMode(i);
                    if ~isempty(app.ThresholdField) && isvalid(app.ThresholdField)
                        app.ThresholdField.Value = candidates.Threshold(i);
                    end
                    return
                end
            end

            % Never leave a model from the previous dataset selected when no
            % compatible built-in candidate is available for the new dataset.
            app.DeepModelPath = "";
            app.DeepNet = [];
            app.DeepModelMetadata = [];
            app.BuiltInModelThreshold = 0.30;
            app.BuiltInThreshold = 0.30;
            app.BuiltInInferenceMode = "resize";
            app.Config.DeepLearning.ModelFile = "";
        end

        function loadDataset(app, datasetSelection)
            [datasetName, datasetVariant] = resolveDatasetSelection(datasetSelection);
            [app.Config, profile] = crack.applyClassicalProfile( ...
                app.Config, datasetName, datasetVariant);
            app.ClassicalProfileName = profile.Name;
            samples = crack.loadDataset(datasetName, app.Config.RootFolder, ...
                datasetVariant);
            configureSampleChoices(app, samples);
            configureDefaultModel(app, datasetName);
            app.RunClassicalButton.Tooltip = "Run " + profile.Name + ...
                " classical segmentation (no model required)";
            setStatus(app, "Loaded " + string(datasetSelection) + ...
                " samples with " + profile.Name);
        end

        function loadUploadedSamples(app)
            if isempty(app.UploadedSamples) || height(app.UploadedSamples) == 0
                setStatus(app, "No uploaded images. Use Image or Folder first.");
                return
            end
            [app.Config, profile] = crack.applyClassicalProfile( ...
                app.Config, "Uploaded", "crops");
            app.ClassicalProfileName = profile.Name;
            configureSampleChoices(app, app.UploadedSamples);
            configureDefaultModel(app, "Uploaded");
            setStatus(app, "Loaded uploaded image batch");
        end

        function loadCurrentSample(app)
            sampleKey = string(app.SampleDropDown.Value);
            sampleIndex = find(app.SampleKeys == sampleKey, 1);
            if isempty(sampleIndex)
                error("CrackSegmentationApp:UnknownSample", ...
                    "The selected sample is not available.");
            end
            row = app.Samples(sampleIndex, :);
            sampleId = row.Id(1);
            app.CurrentSampleId = sampleId;
            app.CurrentSampleExportStem = string(sampleIndex) + "_" + ...
                row.Split(1) + "_" + sampleId;
            app.CurrentImage = imread(row.ImagePath(1));
            if strlength(row.MaskPath(1)) > 0 && isfile(row.MaskPath(1))
                app.CurrentTruth = crack.readMask(row.MaskPath(1));
            else
                app.CurrentTruth = [];
            end
            app.ClassicalResult = [];
            app.DeepResult = [];
            app.CustomResult = [];
            app.DisplayedDeepResult = [];
            app.DisplayedDeepMethod = "";
            app.ClassicalElapsedSeconds = NaN;
            app.BuiltInElapsedSeconds = NaN;
            app.CustomElapsedSeconds = NaN;
            app.DisplayedDeepElapsedSeconds = NaN;
            setActiveMethod(app, "");
            app.BuiltInThreshold = app.BuiltInModelThreshold;
            syncCustomModelDefaults(app);
            app.CurrentMetricRows = emptyMetricRows();
            app.SavedModelMetricRows = emptyMetricRows();
            app.ThresholdField.Value = app.BuiltInThreshold;
            imshow(app.CurrentImage, Parent=app.InputAxes);
            showGroundTruth(app);
            cla(app.ClassicalAxes);
            cla(app.DeepAxes);
            cla(app.OverlayAxes);
            showComparison(app);
            title(app.ClassicalAxes, "Classical");
            title(app.DeepAxes, "U-Net");
            updateMetrics(app);
            updateEvaluateButton(app);
            setStatus(app, "Loaded sample " + sampleId);
        end

        function uploadImage(app)
            [file, folder] = uigetfile( ...
                {'*.jpg;*.jpeg;*.png;*.tif;*.tiff;*.bmp', 'Image files'}, ...
                "Select pavement image");
            if isequal(file, 0)
                setStatus(app, "Image upload cancelled");
                return
            end

            imagePath = string(fullfile(folder, file));
            app.UploadedSamples = makeUploadedSamples(imagePath);
            activateUploadedDataset(app);
            loadCurrentSample(app);
            setStatus(app, "Uploaded image " + string(file));
        end

        function uploadFolder(app)
            folder = uigetdir(app.Config.RootFolder, "Select image batch folder");
            if isequal(folder, 0)
                setStatus(app, "Folder upload cancelled");
                return
            end

            imagePaths = listImageFiles(string(folder));
            if isempty(imagePaths)
                setStatus(app, "No supported images found in selected folder");
                return
            end

            app.UploadedSamples = makeUploadedSamples(imagePaths);
            activateUploadedDataset(app);
            loadCurrentSample(app);
            setStatus(app, "Uploaded " + string(height(app.UploadedSamples)) + " images from folder");
        end

        function activateUploadedDataset(app)
            items = string(app.DatasetDropDown.Items);
            items = items(:);
            if ~any(items == "Uploaded")
                app.DatasetDropDown.Items = cellstr([items; "Uploaded"]);
            end
            app.DatasetDropDown.Value = "Uploaded";
            [app.Config, profile] = crack.applyClassicalProfile( ...
                app.Config, "Uploaded", "crops");
            app.ClassicalProfileName = profile.Name;
            configureSampleChoices(app, app.UploadedSamples);
            configureDefaultModel(app, "Uploaded");
        end

        function configureSampleChoices(app, samples)
            app.Samples = samples;
            rowNumbers = string((1:height(samples))');
            app.SampleKeys = rowNumbers + " | " + samples.Split + "/" + samples.Id;
            app.SampleDropDown.Items = cellstr(app.SampleKeys);
            app.SampleDropDown.Value = app.SampleDropDown.Items{1};
        end

        function showGroundTruth(app)
            if isempty(app.CurrentTruth)
                cla(app.GroundTruthAxes);
                axis(app.GroundTruthAxes, "off");
                text(app.GroundTruthAxes, 0.5, 0.5, "No ground truth", ...
                    HorizontalAlignment="center", FontWeight="bold");
                title(app.GroundTruthAxes, "Ground Truth");
            else
                imshow(app.CurrentTruth, Parent=app.GroundTruthAxes);
            end
        end

        function runClassical(app)
            setStatus(app, "Running classical segmentation");
            drawnow;
            tic;
            app.ClassicalResult = crack.segmentClassical(app.CurrentImage, app.Config);
            app.ClassicalElapsedSeconds = toc;
            imshow(app.ClassicalResult.Mask, Parent=app.ClassicalAxes);
            title(app.ClassicalAxes, "Classical Mask (" + ...
                app.ClassicalProfileName + ")", Interpreter="none");
            imshow(crack.overlayMask(app.CurrentImage, app.ClassicalResult.Mask), ...
                Parent=app.OverlayAxes);
            title(app.OverlayAxes, "Classical Overlay");
            showComparison(app);
            setActiveMethod(app, "Classical");
            app.CurrentMetricRows = removeMetricRows(app.CurrentMetricRows, "Classical");
            updateMetrics(app);
            updateEvaluateButton(app);
            setStatus(app, sprintf( ...
                "%s complete in %.1f ms. Press Eval Classical to add its metrics.", ...
                char(app.ClassicalProfileName), 1000 * app.ClassicalElapsedSeconds));
        end

        function loadCustomModel(app)
            [file, folder] = uigetfile("*.mat", "Load custom U-Net model", ...
                app.Config.ModelRoot);
            if isequal(file, 0)
                setStatus(app, "Custom model load cancelled");
                return
            end

            modelPath = string(fullfile(folder, file));
            try
                loadCustomModelFile(app, modelPath);
            catch exception
                setStatus(app, "Custom model could not be loaded: " + string(exception.message));
                uialert(app.UIFigure, exception.message, "Custom model load failed");
                return
            end

        end

        function runBuiltInUnet(app)
            methodName = "Built-in U-Net";
            if isempty(app.DeepNet)
                if strlength(app.DeepModelPath) == 0 || ~isfile(app.DeepModelPath)
                    setStatus(app, "No built-in U-Net is available for this dataset.");
                    return
                end
                try
                    loadBuiltInModelFromPath(app, app.DeepModelPath);
                catch exception
                    setStatus(app, "Built-in U-Net could not be loaded: " + string(exception.message));
                    uialert(app.UIFigure, exception.message, "Built-in U-Net load failed");
                    return
                end
            end

            threshold = previewThreshold(app, methodName, app.BuiltInThreshold);
            app.BuiltInThreshold = threshold;
            cfg = modelConfig(app, app.DeepModelPath, app.DeepModelMetadata, ...
                threshold, app.BuiltInInferenceMode);
            setStatus(app, "Running the built-in U-Net");
            drawnow;
            try
                tic;
                app.DeepResult = crack.segmentDeepLearning(app.CurrentImage, app.DeepNet, cfg);
                waitForGpuCompletion(app);
                app.BuiltInElapsedSeconds = toc;
            catch exception
                setStatus(app, "Built-in U-Net inference failed: " + string(exception.message));
                uialert(app.UIFigure, exception.message, "Built-in U-Net failed");
                return
            end
            app.DisplayedDeepResult = app.DeepResult;
            app.DisplayedDeepMethod = methodName;
            app.DisplayedDeepElapsedSeconds = app.BuiltInElapsedSeconds;
            setActiveMethod(app, methodName);
            showDeepResult(app, app.DeepResult, methodName);
            app.CurrentMetricRows = removeMetricRows(app.CurrentMetricRows, methodName);
            updateMetrics(app);
            updateEvaluateButton(app);
            [~, modelName] = fileparts(app.DeepModelPath);
            setStatus(app, sprintf( ...
                "Built-in U-Net complete in %.1f ms using %s (preview threshold %.2f, %s). Press Eval Built-in for its threshold sweep.", ...
                1000 * app.BuiltInElapsedSeconds, char(modelName), threshold, char(app.BuiltInInferenceMode)));
        end

        function runCustomModel(app)
            if isempty(app.CustomNet)
                setStatus(app, "Load a custom model before running it.");
                return
            end

            methodName = customMethodName(app);
            syncCustomModelDefaults(app, false);
            threshold = previewThreshold(app, methodName, app.CustomThreshold);
            app.CustomThreshold = threshold;
            cfg = modelConfig(app, app.CustomModelPath, app.CustomModelMetadata, ...
                threshold, app.CustomInferenceMode);
            setStatus(app, "Running " + methodName);
            drawnow;
            try
                tic;
                app.CustomResult = crack.segmentDeepLearning(app.CurrentImage, app.CustomNet, cfg);
                waitForGpuCompletion(app);
                app.CustomElapsedSeconds = toc;
            catch exception
                setStatus(app, "Custom model inference failed: " + string(exception.message));
                uialert(app.UIFigure, exception.message, "Custom model failed");
                return
            end
            app.DisplayedDeepResult = app.CustomResult;
            app.DisplayedDeepMethod = methodName;
            app.DisplayedDeepElapsedSeconds = app.CustomElapsedSeconds;
            setActiveMethod(app, methodName);
            showDeepResult(app, app.CustomResult, methodName);
            app.CurrentMetricRows = removeMetricRowsByPrefix(app.CurrentMetricRows, "Custom: ");
            updateMetrics(app);
            updateEvaluateButton(app);
            setStatus(app, sprintf( ...
                "%s complete in %.1f ms (preview threshold %.2f, %s). Press Eval Custom for its threshold sweep.", ...
                char(methodName), 1000 * app.CustomElapsedSeconds, threshold, char(app.CustomInferenceMode)));
        end

        function evaluateCurrentSample(app)
            if isempty(app.CurrentTruth)
                setStatus(app, "Cannot evaluate: the current image has no ground-truth mask.");
                return
            end
            methodName = app.ActiveMethod;
            if methodName == "Classical" && ~isempty(app.ClassicalResult)
                metrics = crack.evaluateMask(app.ClassicalResult.Mask, app.CurrentTruth);
                methodRows = metricRow("Current sample", "Classical", NaN, ...
                    metrics, app.ClassicalElapsedSeconds, "Single result");
                app.CurrentMetricRows = removeMetricRows(app.CurrentMetricRows, methodName);
            elseif methodName == "Built-in U-Net" && ~isempty(app.DeepResult)
                thresholds = crack.evaluationThresholds( ...
                    app.DeepResult.CrackScore, app.BuiltInModelThreshold);
                sweep = crack.evaluateThresholdSweep(app.DeepResult.CrackScore, ...
                    app.CurrentTruth, thresholds, ...
                    app.Config.DeepLearning.PostprocessMinArea);
                methodRows = sweepMetricRows(methodName, sweep, app.BuiltInElapsedSeconds);
                bestThreshold = sweep.Threshold(sweep.IsBest);
                app.DeepResult = applyScoreThreshold(app.DeepResult, bestThreshold(1), ...
                    app.Config.DeepLearning.PostprocessMinArea);
                app.BuiltInThreshold = bestThreshold(1);
                app.CurrentMetricRows = removeMetricRows(app.CurrentMetricRows, methodName);
            elseif startsWith(methodName, "Custom: ") && ~isempty(app.CustomResult)
                thresholds = crack.evaluationThresholds( ...
                    app.CustomResult.CrackScore, app.CustomModelThreshold);
                sweep = crack.evaluateThresholdSweep(app.CustomResult.CrackScore, ...
                    app.CurrentTruth, thresholds, ...
                    app.Config.DeepLearning.PostprocessMinArea);
                methodRows = sweepMetricRows(methodName, sweep, app.CustomElapsedSeconds);
                bestThreshold = sweep.Threshold(sweep.IsBest);
                app.CustomResult = applyScoreThreshold(app.CustomResult, bestThreshold(1), ...
                    app.Config.DeepLearning.PostprocessMinArea);
                app.CustomThreshold = bestThreshold(1);
                app.CurrentMetricRows = removeMetricRowsByPrefix(app.CurrentMetricRows, "Custom: ");
            else
                setStatus(app, "Run a method before using Evaluate Active.");
                updateEvaluateButton(app);
                return
            end

            app.CurrentMetricRows = prioritizeMetricRows( ...
                [app.CurrentMetricRows; methodRows]);
            if methodName ~= "Classical"
                refreshDisplayedDeepResult(app);
            end
            updateMetrics(app);
            sampleId = app.CurrentSampleId;
            setStatus(app, "Evaluated " + methodName + " only for " + sampleId + ...
                ". Its selected row is pinned at the top; other methods are unchanged. " + ...
                "Current sweeps use this sample's ground truth for diagnosis, not held-out validation.");
        end

        function thresholdChanged(app)
            threshold = app.ThresholdField.Value;
            methodName = app.DisplayedDeepMethod;
            if methodName == "Built-in U-Net"
                app.BuiltInThreshold = threshold;
                app.DeepResult = [];
                app.CurrentMetricRows = removeMetricRows(app.CurrentMetricRows, methodName);
            elseif startsWith(methodName, "Custom: ")
                app.CustomThreshold = threshold;
                app.CustomResult = [];
                app.CurrentMetricRows = removeMetricRowsByPrefix(app.CurrentMetricRows, "Custom: ");
            else
                app.BuiltInThreshold = threshold;
                setStatus(app, sprintf("Built-in U-Net preview threshold set to %.2f", threshold));
                return
            end

            app.DisplayedDeepResult = [];
            app.DisplayedDeepElapsedSeconds = NaN;
            cla(app.DeepAxes);
            cla(app.OverlayAxes);
            title(app.DeepAxes, "U-Net");
            title(app.OverlayAxes, "Overlay");
            showComparison(app);
            updateMetrics(app);
            updateEvaluateButton(app);
            setStatus(app, sprintf( ...
                "%s preview threshold set to %.2f. Run that method again to refresh the prediction.", ...
                char(methodName), threshold));
        end

        function loadBuiltInModelFromPath(app, modelPath)
            [app.DeepNet, app.DeepModelMetadata] = crack.loadDeepLearningModel(modelPath);
            if ~isnan(app.DeepModelMetadata.CrackThreshold)
                app.BuiltInModelThreshold = app.DeepModelMetadata.CrackThreshold;
                app.BuiltInThreshold = app.DeepModelMetadata.CrackThreshold;
            end
            if strlength(app.DeepModelMetadata.InferenceMode) > 0
                app.BuiltInInferenceMode = app.DeepModelMetadata.InferenceMode;
            end
        end

        function loadCustomModelFromPath(app, modelPath)
            wasCustomDisplayed = startsWith(app.DisplayedDeepMethod, "Custom: ");
            wasCustomActive = startsWith(app.ActiveMethod, "Custom: ");
            [net, metadata] = crack.loadDeepLearningModel(modelPath);
            [threshold, inferenceMode] = modelDefaultSettings(app, modelPath, ...
                string(app.DatasetDropDown.Value));
            if ~isnan(metadata.CrackThreshold)
                threshold = metadata.CrackThreshold;
            end

            app.CustomNet = net;
            app.CustomModelMetadata = metadata;
            app.CustomModelPath = string(modelPath);
            app.CustomModelThreshold = threshold;
            app.CustomThreshold = threshold;
            if strlength(metadata.InferenceMode) > 0
                inferenceMode = metadata.InferenceMode;
            end
            app.CustomInferenceMode = inferenceMode;
            app.SavedModelMetricRows = savedModelMetricRows(metadata, modelPath);
            app.CustomResult = [];
            app.CurrentMetricRows = removeMetricRowsByPrefix(app.CurrentMetricRows, "Custom: ");
            if wasCustomActive
                setActiveMethod(app, "");
            end
            if wasCustomDisplayed
                app.DisplayedDeepResult = [];
                app.DisplayedDeepMethod = "";
                app.DisplayedDeepElapsedSeconds = NaN;
                cla(app.DeepAxes);
                cla(app.OverlayAxes);
                title(app.DeepAxes, "U-Net");
                title(app.OverlayAxes, "Overlay");
                showComparison(app);
                app.ThresholdField.Value = threshold;
            elseif strlength(app.DisplayedDeepMethod) == 0
                app.ThresholdField.Value = threshold;
            end
            revealCustomRunButton(app);
            updateMetrics(app);
            updateEvaluateButton(app);
        end

        function cfg = modelConfig(app, modelPath, metadata, threshold, inferenceMode)
            cfg = app.Config;
            cfg.DeepLearning.ModelFile = string(modelPath);
            cfg.DeepLearning.CrackThreshold = threshold;
            cfg.DeepLearning.InferenceMode = inferenceMode;
            if ~isempty(metadata) && ~isempty(metadata.ImageSize)
                cfg.DeepLearning.ImageSize = metadata.ImageSize;
                cfg.DeepLearning.TileSize = metadata.ImageSize(1:2);
            end
            if ~isempty(metadata) && ~isempty(metadata.ClassNames)
                cfg.DeepLearning.ClassNames = metadata.ClassNames;
            end
        end

        function setActiveMethod(app, methodName)
            app.ActiveMethod = string(methodName);
            if app.ActiveMethod == "Classical"
                app.EvaluateButton.Text = "Eval Classical";
            elseif app.ActiveMethod == "Built-in U-Net"
                app.EvaluateButton.Text = "Eval Built-in";
            elseif startsWith(app.ActiveMethod, "Custom: ")
                app.EvaluateButton.Text = "Eval Custom";
            else
                app.EvaluateButton.Text = "Evaluate Active";
            end
        end

        function threshold = previewThreshold(app, methodName, defaultThreshold)
            if app.DisplayedDeepMethod == string(methodName)
                threshold = app.ThresholdField.Value;
            else
                threshold = defaultThreshold;
                app.ThresholdField.Value = threshold;
            end
        end

        function name = customMethodName(app)
            [~, modelName] = fileparts(app.CustomModelPath);
            if strlength(string(modelName)) == 0
                name = "Custom model";
            else
                name = "Custom: " + string(modelName);
            end
        end

        function revealCustomRunButton(app)
            widths = app.ControlGrid.ColumnWidth;
            widths{10} = 90;
            app.ControlGrid.ColumnWidth = widths;
            app.RunCustomButton.Visible = "on";
            app.LoadCustomModelButton.Text = "Replace Custom...";
        end

        function showDeepResult(app, result, methodName)
            imshow(result.Mask, Parent=app.DeepAxes);
            title(app.DeepAxes, methodName + " Mask", Interpreter="none");
            imshow(crack.overlayMask(app.CurrentImage, result.Mask, [0 0.35 1], 0.45), ...
                Parent=app.OverlayAxes);
            title(app.OverlayAxes, methodName + " Overlay", Interpreter="none");
            showComparison(app);
        end

        function showComparison(app)
            %showComparison Draw a direct per-image Classical/U-Net metric comparison.
            cla(app.ComparisonAxes);
            if isempty(app.CurrentTruth)
                showComparisonMessage(app, "No ground truth" + newline + "comparison unavailable");
                return
            end
            if isempty(app.ClassicalResult) || isempty(app.DisplayedDeepResult)
                showComparisonMessage(app, "Run Classical and" + newline + "a selected U-Net");
                return
            end

            classicalMetrics = crack.evaluateMask(app.ClassicalResult.Mask, app.CurrentTruth);
            deepMetrics = crack.evaluateMask(app.DisplayedDeepResult.Mask, app.CurrentTruth);
            metricNames = categorical(["Precision", "Recall", "F1", "IoU"]);
            values = [classicalMetrics.Precision, deepMetrics.Precision; ...
                classicalMetrics.Recall, deepMetrics.Recall; ...
                classicalMetrics.F1, deepMetrics.F1; ...
                classicalMetrics.IoU, deepMetrics.IoU];

            axis(app.ComparisonAxes, "on");
            handles = bar(app.ComparisonAxes, metricNames, values, "grouped");
            ylim(app.ComparisonAxes, [0 1]);
            grid(app.ComparisonAxes, "on");
            ylabel(app.ComparisonAxes, "Score");
            classicalLabel = "Classical " + string(app.Config.Classical.Method) + ...
                " (" + app.ClassicalProfileName + ")";
            legend(app.ComparisonAxes, handles, [classicalLabel, app.DisplayedDeepMethod], ...
                Location="southoutside", Interpreter="none");
            runtimeText = "Runtime: " + formatMilliseconds(app.ClassicalElapsedSeconds) + ...
                " | " + formatMilliseconds(app.DisplayedDeepElapsedSeconds);
            title(app.ComparisonAxes, {classicalLabel + " vs " + ...
                app.DisplayedDeepMethod, runtimeText}, Interpreter="none");
        end

        function showComparisonMessage(app, message)
            axis(app.ComparisonAxes, "off");
            text(app.ComparisonAxes, 0.5, 0.5, message, ...
                HorizontalAlignment="center", VerticalAlignment="middle", ...
                FontWeight="bold");
            title(app.ComparisonAxes, "Classical vs U-Net");
        end

        function refreshDisplayedDeepResult(app)
            if app.DisplayedDeepMethod == "Built-in U-Net" && ~isempty(app.DeepResult)
                app.DisplayedDeepResult = app.DeepResult;
                app.ThresholdField.Value = app.BuiltInThreshold;
                app.DisplayedDeepElapsedSeconds = app.BuiltInElapsedSeconds;
            elseif startsWith(app.DisplayedDeepMethod, "Custom: ") && ~isempty(app.CustomResult)
                app.DisplayedDeepResult = app.CustomResult;
                app.ThresholdField.Value = app.CustomThreshold;
                app.DisplayedDeepElapsedSeconds = app.CustomElapsedSeconds;
            else
                return
            end
            showDeepResult(app, app.DisplayedDeepResult, app.DisplayedDeepMethod);
        end

        function updateMetrics(app)
            rows = [app.CurrentMetricRows; app.SavedModelMetricRows];
            app.MetricsTable.Data = crack.formatMetricTable(rows);
        end

        function waitForGpuCompletion(~)
            %waitForGpuCompletion Include asynchronous GPU work in displayed runtime.
            try
                if gpuDeviceCount("available") > 0
                    wait(gpuDevice);
                end
            catch
                % CPU-only MATLAB installations do not need explicit synchronisation.
            end
        end

        function syncCustomModelDefaults(app, resetThreshold)
            if nargin < 2
                resetThreshold = true;
            end
            if isempty(app.CustomNet) || strlength(app.CustomModelPath) == 0
                return
            end

            [fallbackThreshold, fallbackMode] = modelDefaultSettings(app, ...
                app.CustomModelPath, string(app.Config.DatasetName));
            if ~isempty(app.CustomModelMetadata) && ...
                    ~isnan(app.CustomModelMetadata.CrackThreshold)
                fallbackThreshold = app.CustomModelMetadata.CrackThreshold;
            end
            if ~isempty(app.CustomModelMetadata) && ...
                    strlength(app.CustomModelMetadata.InferenceMode) > 0
                fallbackMode = app.CustomModelMetadata.InferenceMode;
            end

            app.CustomModelThreshold = fallbackThreshold;
            app.CustomInferenceMode = fallbackMode;
            if resetThreshold
                app.CustomThreshold = fallbackThreshold;
            end
        end

        function updateEvaluateButton(app)
            if app.ActiveMethod == "Classical"
                hasActiveResult = ~isempty(app.ClassicalResult);
            elseif app.ActiveMethod == "Built-in U-Net"
                hasActiveResult = ~isempty(app.DeepResult);
            elseif startsWith(app.ActiveMethod, "Custom: ")
                hasActiveResult = ~isempty(app.CustomResult);
            else
                hasActiveResult = false;
            end
            canEvaluate = ~isempty(app.CurrentTruth) && hasActiveResult;
            if canEvaluate
                app.EvaluateButton.Enable = "on";
            else
                app.EvaluateButton.Enable = "off";
            end
        end

        function exportReview(app)
            if isempty(app.ClassicalResult)
                runClassical(app);
            end
            outputDir = fullfile(app.Config.OutputRoot, "app_exports");
            if ~isfolder(outputDir)
                mkdir(outputDir);
            end
            sampleId = app.CurrentSampleExportStem;
            outputPath = fullfile(outputDir, sampleId + "_classical_app_review.png");
            crack.createReviewFigure(app.CurrentImage, app.CurrentTruth, ...
                app.ClassicalResult, outputPath, "App export " + sampleId);
            exported = string(outputPath);
            if ~isempty(app.DisplayedDeepResult)
                deepResult = struct("Preprocessed", app.DisplayedDeepResult.ModelInput, ...
                    "Mask", app.DisplayedDeepResult.Mask, ...
                    "PrunedSkeleton", bwmorph(app.DisplayedDeepResult.Mask, "skel", Inf));
                if startsWith(app.DisplayedDeepMethod, "Custom: ")
                    suffix = "_custom_model_app_review.png";
                else
                    suffix = "_built_in_unet_app_review.png";
                end
                deepPath = fullfile(outputDir, sampleId + suffix);
                crack.createReviewFigure(app.CurrentImage, app.CurrentTruth, ...
                    deepResult, deepPath, "App " + app.DisplayedDeepMethod + " export " + sampleId);
                exported = exported + " and " + string(deepPath);
            end
            setStatus(app, "Exported " + exported);
        end

        function setStatus(app, message)
            app.StatusLabel.Text = char(message);
        end

        function candidates = defaultModelCandidates(app, datasetName)
            datasetName = canonicalModelDatasetName(datasetName);
            deepcrackFull = string(fullfile(app.Config.ModelRoot, "unet_deepcrack_full.mat"));
            deepcrackMedium = string(fullfile(app.Config.ModelRoot, "unet_deepcrack_medium.mat"));
            t5Crack = string(fullfile(app.Config.ModelRoot, "T5_crack_unet_v2.mat"));
            crack500Full = string(fullfile(app.Config.ModelRoot, "unet_crack500_full.mat"));
            crack500Augmented = string(fullfile(app.Config.ModelRoot, "unet_crack500_augmented.mat"));

            switch string(datasetName)
                case "DeepCrack"
                    modelPaths = [t5Crack; deepcrackFull; deepcrackMedium; crack500Augmented];
                case "CRACK500"
                    modelPaths = [t5Crack; crack500Augmented; crack500Full; deepcrackFull];
                otherwise
                    modelPaths = [t5Crack; crack500Augmented; deepcrackFull; crack500Full; deepcrackMedium];
            end

            thresholds = zeros(numel(modelPaths), 1);
            inferenceModes = strings(numel(modelPaths), 1);
            for i = 1:numel(modelPaths)
                [thresholds(i), inferenceModes(i)] = modelDefaultSettings(app, ...
                    modelPaths(i), datasetName);
            end
            candidates = table(modelPaths, thresholds, inferenceModes, ...
                'VariableNames', ["ModelPath", "Threshold", "InferenceMode"]);
        end

        function [threshold, inferenceMode] = modelDefaultSettings(~, modelPath, datasetName)
            [~, modelName] = fileparts(modelPath);
            datasetName = canonicalModelDatasetName(datasetName);
            if modelName == "T5_crack_unet_v2"
                inferenceMode = "resize";
                threshold = 0.60;
            else
                inferenceMode = "resize";
                if datasetName == "CFD" || datasetName == "Uploaded"
                    inferenceMode = "tiled";
                end

                if modelName == "unet_crack500_augmented" && ...
                        (datasetName == "CFD" || datasetName == "Uploaded")
                    threshold = 0.20;
                elseif modelName == "unet_deepcrack_full" && ...
                        (datasetName == "CFD" || datasetName == "Uploaded")
                    threshold = 0.04;
                elseif modelName == "unet_deepcrack_full"
                    threshold = 0.35;
                elseif modelName == "unet_deepcrack_medium"
                    threshold = 0.30;
                elseif modelName == "unet_crack500_full" || modelName == "unet_crack500_augmented"
                    threshold = 0.35;
                else
                    threshold = 0.30;
                end
            end
        end
    end
end

function rows = emptyMetricRows()
rows = table(strings(0, 1), strings(0, 1), zeros(0, 1), zeros(0, 1), ...
    zeros(0, 1), zeros(0, 1), zeros(0, 1), zeros(0, 1), strings(0, 1), ...
    'VariableNames', ["Scope", "Method", "Threshold", ...
    "Precision", "Recall", "F1", "IoU", "RuntimeSeconds", "Selection"]);
end

function row = metricRow(scope, name, threshold, metrics, runtimeSeconds, selection)
row = table(string(scope), string(name), threshold, metrics.Precision, ...
    metrics.Recall, metrics.F1, metrics.IoU, runtimeSeconds, string(selection), ...
    'VariableNames', ["Scope", "Method", "Threshold", ...
    "Precision", "Recall", "F1", "IoU", "RuntimeSeconds", "Selection"]);
end

function rows = sweepMetricRows(methodName, sweep, runtimeSeconds)
rowCount = height(sweep);
selection = strings(rowCount, 1);
selectedRow = find(sweep.IsBest, 1);
if sweep.PredictedPixels(selectedRow) == 0
    selection(selectedRow) = "No prediction";
elseif sweep.F1(selectedRow) <= 0
    selection(selectedRow) = "No overlap";
else
    selection(selectedRow) = "Best current*";
end
rows = table(repmat("Current sweep*", rowCount, 1), ...
    repmat(string(methodName), rowCount, 1), sweep.Threshold, ...
    sweep.Precision, sweep.Recall, sweep.F1, sweep.IoU, ...
    repmat(runtimeSeconds, rowCount, 1), selection, ...
    'VariableNames', ["Scope", "Method", "Threshold", ...
    "Precision", "Recall", "F1", "IoU", "RuntimeSeconds", "Selection"]);
end

function result = applyScoreThreshold(result, threshold, postprocessMinArea)
mask = result.CrackScore >= threshold;
if postprocessMinArea > 0
    mask = bwareaopen(mask, postprocessMinArea);
end
result.Mask = logical(mask);
result.Threshold = threshold;
end

function rows = prioritizeMetricRows(rows)
if isempty(rows)
    return
end
isSelected = strlength(rows.Selection) > 0;
rows = [rows(isSelected, :); rows(~isSelected, :)];
end

function rows = savedModelMetricRows(metadata, modelPath)
rows = emptyMetricRows();
thresholdTable = metadata.ThresholdTable;
if isempty(thresholdTable)
    return
end

variableNames = string(thresholdTable.Properties.VariableNames);
thresholdName = matchingVariable(variableNames, "Threshold");
precisionName = matchingVariable(variableNames, "Precision");
recallName = matchingVariable(variableNames, "Recall");
f1Name = matchingVariable(variableNames, "F1");
iouName = matchingVariable(variableNames, ["IoU", "Crack_IoU", "CrackIoU"]);
if any(strlength([thresholdName, precisionName, recallName, f1Name, iouName]) == 0)
    return
end

thresholds = thresholdTable.(thresholdName);
precision = thresholdTable.(precisionName);
recall = thresholdTable.(recallName);
f1 = thresholdTable.(f1Name);
iou = thresholdTable.(iouName);
if ~all(cellfun(@isnumeric, {thresholds, precision, recall, f1, iou})) || ...
        isempty(thresholds)
    return
end
if isnan(metadata.CrackThreshold)
    [~, selectedRow] = max(f1);
else
    [~, selectedRow] = min(abs(thresholds - metadata.CrackThreshold));
end

[~, modelName] = fileparts(modelPath);
rowCount = height(thresholdTable);
scope = repmat("Model file (fixed)", rowCount, 1);
method = repmat("Custom: " + string(modelName), rowCount, 1);
selection = strings(rowCount, 1);
selection(selectedRow) = "Saved—not current";
rows = table(scope, method, double(thresholds(:)), double(precision(:)), ...
    double(recall(:)), double(f1(:)), double(iou(:)), nan(rowCount, 1), selection, ...
    'VariableNames', ["Scope", "Method", "Threshold", ...
    "Precision", "Recall", "F1", "IoU", "RuntimeSeconds", "Selection"]);
rows = [rows(selectedRow, :); rows((1:rowCount)' ~= selectedRow, :)];
end

function label = formatMilliseconds(runtimeSeconds)
if ~isfinite(runtimeSeconds)
    label = "runtime unavailable";
else
    label = sprintf("%.1f ms", 1000 * runtimeSeconds);
end
end

function rows = removeMetricRows(rows, method)
if isempty(rows)
    return
end
rows = rows(rows.Method ~= string(method), :);
end

function rows = removeMetricRowsByPrefix(rows, methodPrefix)
if isempty(rows)
    return
end
rows = rows(~startsWith(rows.Method, string(methodPrefix)), :);
end

function name = matchingVariable(variableNames, candidates)
name = "";
for i = 1:numel(candidates)
    match = find(strcmpi(variableNames, candidates(i)), 1);
    if ~isempty(match)
        name = variableNames(match);
        return
    end
end
end

function samples = makeUploadedSamples(imagePaths)
imagePaths = string(imagePaths(:));
[~, ids] = fileparts(imagePaths);
ids = matlab.lang.makeUniqueStrings(ids);
samples = table(repmat("Uploaded", numel(imagePaths), 1), string(ids(:)), ...
    imagePaths, strings(numel(imagePaths), 1), repmat("custom", numel(imagePaths), 1), ...
    'VariableNames', ["Dataset", "Id", "ImagePath", "MaskPath", "Split"]);
end

function [datasetName, datasetVariant] = resolveDatasetSelection(selection)
selection = string(selection);
if selection == "CRACK500 Full"
    datasetName = "CRACK500";
    datasetVariant = "full";
elseif selection == "CRACK500"
    datasetName = "CRACK500";
    datasetVariant = "crops";
else
    datasetName = selection;
    datasetVariant = "crops";
end
end

function datasetName = canonicalModelDatasetName(datasetName)
datasetName = string(datasetName);
if startsWith(datasetName, "CRACK500")
    datasetName = "CRACK500";
end
end

function imagePaths = listImageFiles(folder)
extensions = ["*.jpg", "*.jpeg", "*.png", "*.tif", "*.tiff", "*.bmp"];
imagePaths = strings(0, 1);
for i = 1:numel(extensions)
    files = dir(fullfile(folder, "**", extensions(i)));
    files = files(~startsWith({files.name}, "._"));
    paths = fullfile(string({files.folder})', string({files.name})');
    imagePaths = [imagePaths; paths]; %#ok<AGROW>
end
imagePaths = sort(unique(imagePaths));
end

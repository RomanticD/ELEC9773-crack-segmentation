function [net, metadata] = loadDeepLearningModel(modelPath)
%loadDeepLearningModel Load a supported segmentation network and metadata.

modelPath = string(modelPath);
if ~isscalar(modelPath) || strlength(modelPath) == 0
    error("crack:loadDeepLearningModel:InvalidPath", ...
        "Model path must be a nonempty string scalar.");
end
if ~isfile(modelPath)
    error("crack:loadDeepLearningModel:FileNotFound", ...
        "Model file does not exist: %s", modelPath);
end

variables = whos("-file", modelPath);
variableNames = string({variables.name});
networkVariable = findNetworkVariable(variables);

metadataVariables = ["modelInfo", "inputSize", "classNames", ...
    "bestThreshold", "thresholdTable", "inferenceMode", "InferenceMode"];
metadataVariables = metadataVariables(ismember(metadataVariables, variableNames));
variablesToLoad = cellstr([networkVariable, metadataVariables]);
loaded = load(modelPath, variablesToLoad{:});

net = loaded.(networkVariable);
if ~isSupportedNetwork(net)
    error("crack:loadDeepLearningModel:UnsupportedNetwork", ...
        "Variable '%s' in %s has unsupported type '%s'.", ...
        networkVariable, modelPath, class(net));
end

metadata = struct();
metadata.ImageSize = [];
metadata.ClassNames = strings(0, 1);
metadata.CrackThreshold = NaN;
metadata.InferenceMode = "";
metadata.NetworkVariable = networkVariable;
metadata.ThresholdTable = table();

if isfield(loaded, "modelInfo") && isstruct(loaded.modelInfo)
    savedInfo = loaded.modelInfo;
    if isfield(savedInfo, "ImageSize")
        metadata.ImageSize = normalizeImageSize(savedInfo.ImageSize, modelPath);
    end
    if isfield(savedInfo, "ClassNames")
        metadata.ClassNames = normalizeClassNames(savedInfo.ClassNames, modelPath);
    end
    if isfield(savedInfo, "BestThreshold")
        metadata.CrackThreshold = normalizeThreshold(savedInfo.BestThreshold, modelPath);
    elseif isfield(savedInfo, "CrackThreshold")
        metadata.CrackThreshold = normalizeThreshold(savedInfo.CrackThreshold, modelPath);
    end
    if isfield(savedInfo, "InferenceMode")
        metadata.InferenceMode = normalizeInferenceMode(savedInfo.InferenceMode, modelPath);
    elseif isfield(savedInfo, "inferenceMode")
        metadata.InferenceMode = normalizeInferenceMode(savedInfo.inferenceMode, modelPath);
    end
end

if isempty(metadata.ImageSize) && isfield(loaded, "inputSize")
    metadata.ImageSize = normalizeImageSize(loaded.inputSize, modelPath);
end
if isempty(metadata.ImageSize)
    metadata.ImageSize = inferInputSize(net);
end
if isempty(metadata.ClassNames) && isfield(loaded, "classNames")
    metadata.ClassNames = normalizeClassNames(loaded.classNames, modelPath);
end
if isnan(metadata.CrackThreshold) && isfield(loaded, "bestThreshold")
    metadata.CrackThreshold = normalizeThreshold(loaded.bestThreshold, modelPath);
end
if strlength(metadata.InferenceMode) == 0 && isfield(loaded, "inferenceMode")
    metadata.InferenceMode = normalizeInferenceMode(loaded.inferenceMode, modelPath);
elseif strlength(metadata.InferenceMode) == 0 && isfield(loaded, "InferenceMode")
    metadata.InferenceMode = normalizeInferenceMode(loaded.InferenceMode, modelPath);
end
if isfield(loaded, "thresholdTable") && istable(loaded.thresholdTable)
    metadata.ThresholdTable = loaded.thresholdTable;
end

end

function networkVariable = findNetworkVariable(variables)
variableNames = string({variables.name});
variableClasses = string({variables.class});
supportedClasses = ["dlnetwork", "DAGNetwork", "SeriesNetwork"];
isNetwork = ismember(variableClasses, supportedClasses);

preferredNames = ["net", "trainedNet", "dlnet", "network"];
for i = 1:numel(preferredNames)
    match = find(variableNames == preferredNames(i) & isNetwork, 1);
    if ~isempty(match)
        networkVariable = variableNames(match);
        return
    end
end

matches = find(isNetwork);
if isscalar(matches)
    networkVariable = variableNames(matches);
    return
end

if isempty(matches)
    available = strjoin(variableNames, ", ");
    error("crack:loadDeepLearningModel:MissingNetwork", ...
        "No supported trained network was found. Variables in the MAT file: %s", ...
        available);
end

names = strjoin(variableNames(matches), ", ");
error("crack:loadDeepLearningModel:AmbiguousNetwork", ...
    "The MAT file contains multiple trained networks (%s). Save the intended network as 'net'.", ...
    names);
end

function tf = isSupportedNetwork(net)
tf = isa(net, "dlnetwork") || isa(net, "DAGNetwork") || isa(net, "SeriesNetwork");
end

function imageSize = normalizeImageSize(imageSize, modelPath)
if ~isnumeric(imageSize) || ~isvector(imageSize) || ...
        ~all(isfinite(imageSize)) || ~all(imageSize > 0) || ...
        ~all(imageSize == round(imageSize)) || ~ismember(numel(imageSize), [2 3])
    error("crack:loadDeepLearningModel:InvalidImageSize", ...
        "Model metadata in %s must define inputSize/ImageSize as two or three positive integers.", ...
        modelPath);
end
imageSize = double(imageSize(:)');
if numel(imageSize) == 2
    imageSize(3) = 3;
end
end

function classNames = normalizeClassNames(classNames, modelPath)
classNames = string(classNames);
classNames = classNames(:)';
if numel(classNames) < 2 || any(ismissing(classNames)) || any(strlength(classNames) == 0)
    error("crack:loadDeepLearningModel:InvalidClassNames", ...
        "Model metadata in %s must define at least two nonempty class names.", ...
        modelPath);
end
end

function threshold = normalizeThreshold(threshold, modelPath)
if ~isnumeric(threshold) || ~isscalar(threshold) || ~isfinite(threshold) || ...
        threshold < 0 || threshold > 1
    error("crack:loadDeepLearningModel:InvalidThreshold", ...
        "Model metadata in %s must define bestThreshold/CrackThreshold between 0 and 1.", ...
        modelPath);
end
threshold = double(threshold);
end

function inferenceMode = normalizeInferenceMode(inferenceMode, modelPath)
inferenceMode = lower(string(inferenceMode));
if ~isscalar(inferenceMode) || ~ismember(inferenceMode, ["resize", "tiled"])
    error("crack:loadDeepLearningModel:InvalidInferenceMode", ...
        "Model metadata in %s must define InferenceMode as 'resize' or 'tiled'.", ...
        modelPath);
end
end

function imageSize = inferInputSize(net)
imageSize = [];
try
    layers = net.Layers;
    for i = 1:numel(layers)
        if isa(layers(i), "nnet.cnn.layer.ImageInputLayer")
            imageSize = double(layers(i).InputSize(:)');
            return
        end
    end
catch
    % Metadata is optional; callers retain their configured size if inference fails.
end
end

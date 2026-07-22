function samples = loadDataset(datasetName, rootFolder)
%loadDataset Build a table of image/mask pairs for a supported dataset.

if nargin < 1 || isempty(datasetName)
    datasetName = "CFD";
end
if nargin < 2 || isempty(rootFolder)
    rootFolder = crack.projectRoot();
end

datasetName = string(datasetName);
switch lower(datasetName)
    case "cfd"
        samples = loadCfd(rootFolder);
    case "deepcrack"
        samples = loadDeepCrack(rootFolder);
    case "crack500"
        samples = loadCrack500(rootFolder);
    otherwise
        error("crack:UnsupportedDataset", ...
            "Unsupported dataset '%s'. Supported datasets are CFD, DeepCrack, and CRACK500.", datasetName);
end

samples.Dataset = repmat(datasetName, height(samples), 1);
samples = movevars(samples, "Dataset", "Before", 1);

end

function samples = loadCrack500(rootFolder)
datasetRoot = fullfile(rootFolder, "datasets", "pavement crack datasets", "CRACK500");
assert(isfolder(datasetRoot), "crack:DatasetNotFound", ...
    "CRACK500 dataset folder not found: %s", datasetRoot);

trainSamples = loadCrack500Split(datasetRoot, "train");
valSamples = loadCrack500Split(datasetRoot, "val");
testSamples = loadCrack500Split(datasetRoot, "test");
samples = [trainSamples; valSamples; testSamples];
end

function samples = loadCrack500Split(datasetRoot, splitName)
manifestPath = fullfile(datasetRoot, splitName + ".txt");
assert(isfile(manifestPath), "crack:DatasetNotFound", ...
    "CRACK500 manifest not found: %s", manifestPath);

lines = readlines(manifestPath);
lines = strtrim(lines);
lines(lines == "") = [];

ids = strings(numel(lines), 1);
imagePaths = strings(numel(lines), 1);
maskPaths = strings(numel(lines), 1);

for i = 1:numel(lines)
    fields = split(lines(i));
    imageRel = fields(1);
    maskRel = fields(2);
    imagePaths(i) = resolveCrack500Path(datasetRoot, imageRel);
    maskPaths(i) = resolveCrack500Path(datasetRoot, maskRel);
    [~, name] = fileparts(imagePaths(i));
    ids(i) = name;
end

existsPair = isfile(imagePaths) & isfile(maskPaths);
samples = table(ids(existsPair), imagePaths(existsPair), maskPaths(existsPair), ...
    repmat(string(splitName), nnz(existsPair), 1), ...
    'VariableNames', ["Id", "ImagePath", "MaskPath", "Split"]);
end

function path = resolveCrack500Path(datasetRoot, relativePath)
parts = split(strrep(relativePath, "\", "/"), "/");
if numel(parts) >= 2
    nestedPath = fullfile(datasetRoot, parts(1), parts(1), parts(end));
    if isfile(nestedPath)
        path = string(nestedPath);
        return
    end
end

directPath = fullfile(datasetRoot, relativePath);
path = string(directPath);
end

function samples = loadCfd(rootFolder)
imageDir = fullfile(rootFolder, "datasets", "pavement crack datasets", ...
    "CFD", "cfd_image", "cfd_image");
maskDir = fullfile(rootFolder, "datasets", "pavement crack datasets", ...
    "CFD", "cfd_gt", "seg_gt");

assert(isfolder(imageDir), "crack:DatasetNotFound", "CFD image folder not found: %s", imageDir);
assert(isfolder(maskDir), "crack:DatasetNotFound", "CFD mask folder not found: %s", maskDir);

images = dir(fullfile(imageDir, "*.jpg"));
images = images(~startsWith({images.name}, "._"));
masks = dir(fullfile(maskDir, "*.png"));
masks = masks(~startsWith({masks.name}, "._"));
imageIds = erase(string({images.name})', ".jpg");
maskIds = erase(string({masks.name})', ".png");
ids = intersect(imageIds, maskIds, "stable");

[~, imageLoc] = ismember(ids, imageIds);
[~, maskLoc] = ismember(ids, maskIds);
samples = table(ids, ...
    fullfile(string({images(imageLoc).folder})', string({images(imageLoc).name})'), ...
    fullfile(string({masks(maskLoc).folder})', string({masks(maskLoc).name})'), ...
    repmat("test", numel(ids), 1), ...
    'VariableNames', ["Id", "ImagePath", "MaskPath", "Split"]);
end

function samples = loadDeepCrack(rootFolder)
datasetRoot = fullfile(rootFolder, "datasets", "DeepCrack", "dataset");
assert(isfolder(datasetRoot), "crack:DatasetNotFound", ...
    "DeepCrack dataset folder not found: %s", datasetRoot);

trainSamples = loadDeepCrackSplit(datasetRoot, "train");
testSamples = loadDeepCrackSplit(datasetRoot, "test");
samples = [trainSamples; testSamples];
end

function samples = loadDeepCrackSplit(datasetRoot, split)
imageDir = fullfile(datasetRoot, split + "_img");
maskDir = fullfile(datasetRoot, split + "_lab");
assert(isfolder(imageDir), "crack:DatasetNotFound", ...
    "DeepCrack %s image folder not found: %s", split, imageDir);
assert(isfolder(maskDir), "crack:DatasetNotFound", ...
    "DeepCrack %s mask folder not found: %s", split, maskDir);

images = dir(fullfile(imageDir, "*.jpg"));
images = images(~startsWith({images.name}, "._"));
ids = erase(string({images.name})', ".jpg");
maskPaths = fullfile(maskDir, ids + ".png");
existsMask = isfile(maskPaths);

samples = table(ids(existsMask), ...
    fullfile(string({images(existsMask).folder})', string({images(existsMask).name})'), ...
    string(maskPaths(existsMask)), ...
    repmat(string(split), nnz(existsMask), 1), ...
    'VariableNames', ["Id", "ImagePath", "MaskPath", "Split"]);
end

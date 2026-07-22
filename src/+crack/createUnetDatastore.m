function ds = createUnetDatastore(samples, cfg, useAugmentation)
%createUnetDatastore Create transformed image/pixel-label datastore.

if nargin < 3 || isempty(useAugmentation)
    useAugmentation = false;
end

imageFiles = cellstr(samples.ImagePath(:)');
imds = imageDatastore(imageFiles);
pxds = crack.createPixelLabelDatastore(samples, samples.Dataset(1), ...
    cfg.DeepLearning.ClassNames);
combined = combine(imds, pxds);
imageSize = cfg.DeepLearning.ImageSize;
classNames = cfg.DeepLearning.ClassNames;
augmentation = struct("Enabled", false);
if useAugmentation && isfield(cfg.DeepLearning, "Augmentation")
    augmentation = cfg.DeepLearning.Augmentation;
    augmentation.Enabled = true;
end

ds = transform(combined, @(data) crack.preprocessUnetBatch( ...
    data, imageSize, classNames, augmentation));

end

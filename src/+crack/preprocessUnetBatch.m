function dataOut = preprocessUnetBatch(data, imageSize, classNames, augmentation)
%preprocessUnetBatch Resize image and categorical pixel labels for U-Net.

if nargin < 4 || isempty(augmentation)
    augmentation = struct("Enabled", false);
end

I = data{1};
labels = data{2};

I = im2single(I);
if ismatrix(I)
    I = repmat(I, 1, 1, 3);
end
I = I(:,:,1:3);

crackMask = labels == classNames(2);
if isfield(augmentation, "Enabled") && augmentation.Enabled
    [I, crackMask] = augmentPair(I, crackMask, augmentation);
end

I = imresize(I, imageSize(1:2), "bilinear");
crackMask = imresize(uint8(crackMask), imageSize(1:2), "nearest") > 0;
labelImage = categorical(uint8(crackMask), [0 1], cellstr(classNames));

dataOut = {I, labelImage};

end

function [I, mask] = augmentPair(I, mask, cfg)
if rand < getField(cfg, "HorizontalFlipProbability", 0)
    I = fliplr(I);
    mask = fliplr(mask);
end

if rand < getField(cfg, "VerticalFlipProbability", 0)
    I = flipud(I);
    mask = flipud(mask);
end

if rand < getField(cfg, "Rotate90Probability", 0)
    rotations = randi([0 3]);
    I = rot90(I, rotations);
    mask = rot90(mask, rotations);
end

I = jitterLighting(I, cfg);

if rand < getField(cfg, "NoiseProbability", 0)
    variance = getField(cfg, "GaussianNoiseVariance", 0);
    if variance > 0
        I = imnoise(I, "gaussian", 0, variance);
    end
end

I = min(max(I, 0), 1);
mask = logical(mask);
end

function I = jitterLighting(I, cfg)
contrastJitter = getField(cfg, "ContrastJitter", 0);
brightnessJitter = getField(cfg, "BrightnessJitter", 0);
contrast = 1 + (2 * rand - 1) * contrastJitter;
brightness = (2 * rand - 1) * brightnessJitter;
I = (I - 0.5) * contrast + 0.5 + brightness;
I = min(max(I, 0), 1);

gammaRange = getField(cfg, "GammaRange", [1 1]);
if numel(gammaRange) == 2
    gamma = gammaRange(1) + rand * (gammaRange(2) - gammaRange(1));
    I = I .^ gamma;
end
end

function value = getField(s, fieldName, defaultValue)
if isfield(s, fieldName)
    value = s.(fieldName);
else
    value = defaultValue;
end
end

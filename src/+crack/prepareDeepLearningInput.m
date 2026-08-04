function [networkInput, displayInput, inputScale] = prepareDeepLearningInput(I, net)
%prepareDeepLearningInput Match image intensities to a network's input statistics.

displayInput = im2single(I);
if ismatrix(displayInput)
    displayInput = repmat(displayInput, 1, 1, 3);
end
displayInput = displayInput(:,:,1:3);

inputScale = inferInputScale(net);
networkInput = displayInput .* inputScale;

end

function inputScale = inferInputScale(net)
% Networks trained from im2single data store statistics in the [0, 1]
% domain. Networks trained from uint8 data store statistics in [0, 255].
% semanticseg does not reconcile these domains before applying the image
% input layer's zero-centre/z-score normalization, so infer the intended
% domain from the learned normalization statistics.
inputScale = single(1);

try
    layers = net.Layers;
catch
    return
end

for i = 1:numel(layers)
    layer = layers(i);
    if ~isa(layer, "nnet.cnn.layer.ImageInputLayer")
        continue
    end

    normalization = lower(string(layer.Normalization));
    if ~ismember(normalization, ["zerocenter", "zscore"])
        return
    end

    statistics = double(layer.Mean(:));
    if normalization == "zscore" && ~isempty(layer.StandardDeviation)
        statistics = [statistics; double(layer.StandardDeviation(:))]; %#ok<AGROW>
    end
    statistics = statistics(isfinite(statistics));
    if ~isempty(statistics) && max(abs(statistics)) > 2
        inputScale = single(255);
    end
    return
end

end

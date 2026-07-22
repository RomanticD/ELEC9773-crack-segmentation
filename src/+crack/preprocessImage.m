function [enhanced, details] = preprocessImage(I, cfg)
%preprocessImage Convert to grayscale, smooth, and enhance local contrast.

arguments
    I
    cfg struct = crack.defaultConfig().Preprocess
end

gray = crack.internal.toGrayDouble(I);
details = struct();
details.Gray = gray;
details.UsedFallback = false;

if exist("imgaussfilt", "file") == 2
    smoothed = imgaussfilt(gray, cfg.GaussianSigma);
else
    smoothed = crack.internal.gaussianSmooth(gray, cfg.GaussianSigma);
    details.UsedFallback = true;
end
details.Smoothed = smoothed;

if exist("adapthisteq", "file") == 2
    enhancedLocal = adapthisteq(smoothed, ...
        NumTiles=cfg.ClaheTiles, ...
        NBins=cfg.ClaheBins, ...
        ClipLimit=cfg.ClaheClipLimit);
else
    enhancedLocal = crack.internal.claheBase(smoothed, ...
        cfg.ClaheTiles, cfg.ClaheBins, cfg.ClaheClipLimit);
    details.UsedFallback = true;
end

blend = min(max(cfg.EnhancementBlend, 0), 1);
enhanced = crack.internal.normalize01(blend .* enhancedLocal + (1 - blend) .* smoothed);
details.EnhancedLocal = enhancedLocal;
details.Enhanced = enhanced;

end

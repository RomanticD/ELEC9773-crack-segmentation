function index = crackClassIndex(classNames, channelCount)
%crackClassIndex Resolve the crack output channel without silent fallback.

classNames = string(classNames(:));
validateattributes(channelCount, {'numeric'}, ...
    {"scalar", "integer", "positive", "finite"}, mfilename, "channelCount");
if numel(classNames) ~= channelCount
    error("crack:crackClassIndex:ChannelCountMismatch", ...
        "The model produced %d score channels but %d class names were configured.", ...
        channelCount, numel(classNames));
end

matches = find(strcmpi(strtrim(classNames), "crack"));
if ~isscalar(matches)
    error("crack:crackClassIndex:MissingCrackClass", ...
        "ClassNames must contain exactly one class named 'crack'. Configured classes: %s", ...
        strjoin(classNames, ", "));
end
index = matches;
end

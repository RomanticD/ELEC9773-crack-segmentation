function displayRows = formatMetricTable(rows)
%formatMetricTable Format metric rows for an App Designer table.
%
% Non-applicable numeric fields are shown as N/A rather than the ambiguous
% MATLAB token NaN. The source table remains numeric for ranking/export.

required = ["Scope", "Method", "Threshold", "Precision", "Recall", ...
    "F1", "IoU", "RuntimeSeconds", "Selection"];
if ~istable(rows) || ~all(ismember(required, string(rows.Properties.VariableNames)))
    error("crack:formatMetricTable:InvalidTable", ...
        "Metric rows must contain Scope, Method, Threshold, Precision, Recall, F1, IoU, RuntimeSeconds, and Selection.");
end

displayRows = table(string(rows.Scope), string(rows.Method), ...
    formatNumbers(rows.Threshold), formatNumbers(rows.Precision), ...
    formatNumbers(rows.Recall), formatNumbers(rows.F1), ...
    formatNumbers(rows.IoU), formatRuntimeMilliseconds(rows.RuntimeSeconds), ...
    string(rows.Selection), ...
    'VariableNames', required);

end

function values = formatRuntimeMilliseconds(seconds)
seconds = double(seconds(:));
values = strings(size(seconds));
finiteRows = isfinite(seconds);
values(finiteRows) = compose("%.1f", 1000 .* seconds(finiteRows));
values(~finiteRows) = "N/A";
end

function values = formatNumbers(numbers)
numbers = double(numbers(:));
values = strings(size(numbers));
finiteRows = isfinite(numbers);
values(finiteRows) = compose("%.4f", numbers(finiteRows));
values(~finiteRows) = "N/A";
end

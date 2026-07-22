function T = metricsStructToTable(metrics)
%metricsStructToTable Convert a scalar metrics struct to a one-row table.

T = struct2table(metrics, AsArray=true);

end

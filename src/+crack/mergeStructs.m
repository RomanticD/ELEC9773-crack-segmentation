function combined = mergeStructs(primary, secondary)
%mergeStructs Merge scalar structs, with secondary fields appended/overwritten.

combined = primary;
names = fieldnames(secondary);
for i = 1:numel(names)
    combined.(names{i}) = secondary.(names{i});
end

end

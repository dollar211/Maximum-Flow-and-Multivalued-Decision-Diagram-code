function [mgr, id] = mfdd_mdd_create_terminal_node(mgr, value)
% Return a canonical terminal node for a numeric value.
key = sprintf('%.17g',double(value));
if isKey(mgr.terminalMap,key)
    id = mgr.terminalMap(key); return;
end
mgr.nodes(end+1) = struct('var',0,'children',[],'value',double(value));
id = numel(mgr.nodes);
mgr.terminalMap(key) = id;
mgr.createdTerminalNodes = mgr.createdTerminalNodes + 1;
end

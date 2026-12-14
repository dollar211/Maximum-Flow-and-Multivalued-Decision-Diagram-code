function [mgr, id] = mfdd_mdd_create_decision_node(mgr, varLevel, children)
% Create/reuse a canonical reduced MDD node. varLevel is variable-order level.
children = reshape(children,1,[]);
if isempty(children), error('MDD node must have at least one child.'); end
if all(children == children(1)), id = children(1); return; end
key = sprintf('%d|',varLevel);
key = [key sprintf('%d,',children)];
if isKey(mgr.decisionMap,key)
    id = mgr.decisionMap(key); return;
end
mgr.nodes(end+1) = struct('var',varLevel,'children',children,'value',NaN);
id = numel(mgr.nodes);
mgr.decisionMap(key) = id;
mgr.createdDecisionNodes = mgr.createdDecisionNodes + 1;
end

function [mgr, mtRoot] = mfdd_step5_map_boolean_to_multiterminal(mgr, boolRoot, demand)
% STEP 5. Convert a Boolean demand MDD into a temporary multi-terminal MDD:
% Boolean terminal 1 -> demand; Boolean terminal 0 -> 0.
[mgr, mtRoot] = mapNode(mgr, boolRoot, demand, containers.Map('KeyType','double','ValueType','double'));
end

function [mgr, outID] = mapNode(mgr, inID, demand, memo)
if isKey(memo, inID)
    outID = memo(inID);
    return;
end
node = mgr.nodes(inID);
if node.var == 0
    if node.value ~= 0
        value = demand;
    else
        value = 0;
    end
    [mgr, outID] = mfdd_mdd_create_terminal_node(mgr, value);
else
    children = zeros(size(node.children));
    for j = 1:numel(node.children)
        [mgr, children(j)] = mapNode(mgr, node.children(j), demand, memo);
    end
    [mgr, outID] = mfdd_mdd_create_decision_node(mgr, node.var, children);
end
memo(inID) = outID;
end

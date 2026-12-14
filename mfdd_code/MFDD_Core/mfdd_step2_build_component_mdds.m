function [mgr, roots] = mfdd_step2_build_component_mdds(mgr, cfg, flowScheme)
% STEP 2. Build one Boolean MDD per component for a given feasible flow
% scheme. Component i satisfies its assigned flow iff capacity_i(state)>=f_i.
% roots(i) is the root node ID for component i's Boolean MDD.

roots = zeros(1, cfg.nComponent);
[mgr, zeroID] = mfdd_mdd_create_terminal_node(mgr, 0);
[mgr, oneID]  = mfdd_mdd_create_terminal_node(mgr, 1);
for i = 1:cfg.nComponent
    varLevel = find(cfg.variableOrder == i, 1);
    children = zeros(1, cfg.nStates(i));
    for s = 1:cfg.nStates(i)
        if cfg.capacity{i}(s) >= flowScheme(i)
            children(s) = oneID;
        else
            children(s) = zeroID;
        end
    end
    [mgr, roots(i)] = mfdd_mdd_create_decision_node(mgr, varLevel, children);
end
end

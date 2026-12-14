function [mgr, flowRoot] = mfdd_step3_and_combine_flow_mdd(mgr, componentRoots, nStates)
% STEP 3. Logical AND of component MDDs for one feasible flow scheme.
[mgr, flowRoot] = mfdd_mdd_create_terminal_node(mgr, 1);
for i = 1:numel(componentRoots)
    [mgr, flowRoot] = mfdd_mdd_apply(mgr, flowRoot, componentRoots(i), 'and', nStates);
end
end

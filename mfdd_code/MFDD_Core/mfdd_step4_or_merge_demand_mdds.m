function [mgr, demandRoot, stats] = mfdd_step4_or_merge_demand_mdds(mgr, cfg, demand)
% STEP 4. OR-merge all feasible-flow MDDs for a given demand level.
schemes = mfdd_step1_generate_feasible_flow_schemes(cfg, demand);
[mgr, demandRoot] = mfdd_mdd_create_terminal_node(mgr, 0);
for k = 1:size(schemes, 1)
    [mgr, componentRoots] = mfdd_step2_build_component_mdds(mgr, cfg, schemes(k,:));
    [mgr, oneFlowRoot] = mfdd_step3_and_combine_flow_mdd(mgr, componentRoots, cfg.nStates(cfg.variableOrder));
    [mgr, demandRoot] = mfdd_mdd_apply(mgr, demandRoot, oneFlowRoot, 'or', cfg.nStates(cfg.variableOrder));
end
stats.nFeasibleFlowSchemes = size(schemes, 1);
end

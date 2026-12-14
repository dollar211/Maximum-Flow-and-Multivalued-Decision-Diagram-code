function [mgr, mfddRoot] = mfdd_step6_max_merge(mgr, mtRoots, cfg)
% STEP 6. MAX-merge temporary multi-terminal MDDs from highest demand down.
% MAX at each shared state assignment returns the largest satisfied demand.
[~, order] = sort(cfg.demands, 'descend');
[mgr, mfddRoot] = mfdd_mdd_create_terminal_node(mgr, 0);
for k = order(:)'
    [mgr, mfddRoot] = mfdd_mdd_apply(mgr, mfddRoot, mtRoots(k), 'max', cfg.nStates(cfg.variableOrder));
end
end

%% Validate the six-step MFDD with variable component state counts.
% The 3-state case is the original paper model. The 4-/5-state capacity grids
% below are explicit synthetic stress-test assumptions, NOT parameters reported
% in the paper. Replace them if the reviewer requires a physically calibrated model.
clear; clc;
tol = 1e-12;
cases = {
    'Original 3-state', {[0 3 6],[0 3 6],[0 5 7]};
    'Synthetic 4-state', {[0 2 4 6],[0 2 4 6],[0 2 5 7]};
    'Synthetic 5-state', {[0 1 3 5 6],[0 1 3 5 6],[0 1 4 5 7]};
    'Mixed 3/4/5-state', {[0 3 6],[0 2 4 6],[0 1 4 5 7]}
};
rows = cell(size(cases,1),1);
fprintf('==========================================================================\n');
fprintf('Variable-state MFDD regression | fixed Section-4 Stage-2 topology\n');
fprintf('Full enumeration independently validates signature multiplicities\n');
fprintf('==========================================================================\n');
for k = 1:size(cases,1)
    label = cases{k,1}; caps = cases{k,2};
    cfg = configure_state_scalability_case(2,caps,[3 7]);
    [mgr,root,flowCounts,buildSec] = buildMFDD(cfg); %#ok<ASGLU>
    [sigMFDD,countMFDD] = mfdd_extract_survival_signature(mgr,root,cfg);
    [sigEnum,distEnum,enumCalls] = mfdd_enumerate_survival_signature(cfg); %#ok<ASGLU>
    keyCols = cfg.nSignatureKeyColumns;
    probCols = keyCols + (1:cfg.nSystemStates);
    nSigCols = size(sigMFDD,2);
    tailCols = (keyCols+1):nSigCols;
    if ~isequal(sigMFDD(:,1:keyCols),sigEnum(:,1:keyCols))
        error('%s: signature keys differ from full enumeration.',label);
    end
    err = max(abs(sigMFDD(:,tailCols)-sigEnum(:,tailCols)),[],'all','omitnan');
    normErr = max(abs(sum(sigMFDD(:,probCols),2)-1),[],'omitnan');
    totalStates = prod(cfg.nStates);
    assert(sum(countMFDD.total)==totalStates,'MFDD multiplicity count mismatch.');
    assert(enumCalls==totalStates,'Enumeration count mismatch.');
    assert(err < tol,'Signature mismatch for %s: %.3e',label,err);
    assert(normErr < tol,'Signature normalization error for %s: %.3e',label,normErr);
    stats = mfdd_get_reachable_statistics(mgr,root);
    rows{k} = {label, cfg.nStates(1),cfg.nStates(2),cfg.nStates(3),totalStates, ...
        stats.reachableDecisionNodeCount,stats.reachableTerminalNodeCount, ...
        stats.reachableNodeCount,buildSec,err,normErr};
    fprintf('%-20s states=[%d %d %d] vectors=%4d nodes(dec/term/total)=%d/%d/%d ', ...
        label,cfg.nStates(1),cfg.nStates(2),cfg.nStates(3),totalStates, ...
        stats.reachableDecisionNodeCount,stats.reachableTerminalNodeCount,stats.reachableNodeCount);
    fprintf('build=%.6fs sigErr=%.3e normErr=%.3e PASS\n',buildSec,err,normErr);
end

% CSV writer avoids table/array2table dependencies in environments where the
% MATLAB table class is broken or shadowed.
outFile = 'MFDD_VariableState_Validation.csv';
fid = fopen(outFile,'w');
assert(fid>=0,'Cannot create output file %s.',outFile);
cleanup = onCleanup(@() fclose(fid));
fprintf(fid,'Case,StatesC1,StatesC2,StatesC3,FullStateVectors,ReachableDecisionNodes,ReachableTerminalNodes,ReachableTotalNodes,BuildSeconds,MaxSignatureError,NormalizationError\n');
for k=1:numel(rows)
    r=rows{k};
    fprintf(fid,'%s,%d,%d,%d,%d,%d,%d,%d,%.12g,%.12g,%.12g\n',r{1},[r{2:8}],r{9},r{10},r{11});
end
clear cleanup;
fprintf('\nPASS: variable-state MFDD signatures match independent enumeration.\nSaved: %s\n',outFile);

function [mgr,root,flowCounts,elapsed] = buildMFDD(cfg)
    mgr=mfdd_mdd_initialize(); mtRoots=zeros(1,numel(cfg.demands));
    flowCounts=zeros(1,numel(cfg.demands));
    tic;
    for j=1:numel(cfg.demands)
        [mgr,boolRoot,st]=mfdd_step4_or_merge_demand_mdds(mgr,cfg,cfg.demands(j));
        [mgr,mtRoots(j)]=mfdd_step5_map_boolean_to_multiterminal(mgr,boolRoot,cfg.demands(j));
        flowCounts(j)=st.nFeasibleFlowSchemes;
    end
    [mgr,root]=mfdd_step6_max_merge(mgr,mtRoots,cfg);
    elapsed=toc;
end

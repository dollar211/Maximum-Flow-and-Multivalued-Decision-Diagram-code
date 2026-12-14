function report = run_21component_mfdd_reliability()
%RUN_21COMPONENT_MFDD_RELIABILITY Evaluate the retained 21-component network.
% The runner uses the frozen d=3 feasible-flow schemes and the 100-hour
% component probabilities, then performs the original MFDD construction steps.
% The main reliability calculation evaluates the resulting MT-MDD directly;
% survival-signature extraction is provided separately in MFDD_Core.
root=fileparts(mfilename('fullpath'));
addpath(genpath(root));
resultsDir=fullfile(root,'Results');
if ~exist(resultsDir,'dir')
    [ok,msg]=mkdir(resultsDir);
    if ~ok, error('Cannot create Results directory: %s',msg); end
end
chunkSize=256; tol=1e-10;
networkCase='21ComponentNetwork';
fprintf('============================================================\n');
fprintf('21-component network | MFDD reliability evaluation\n');
fprintf('Frozen component probabilities | t=100 h | demand d=3\n');
fprintf('Original six-step MFDD core | frozen feasible-flow schemes\n');
fprintf('============================================================\n');

cfg=load_21component_network_config(root);
[probs,reference]=load_21component_probabilities(root,cfg);
validate_reliability_inputs(make_network_validation_input(cfg),probs);
schemeFile=fullfile(root,'Input','Networks','B1F1R_21Component_d3_FeasibleFlowSchemes.csv');
if ~exist(schemeFile,'file'), error('Missing feasible-flow schemes: %s',schemeFile); end
schemes=readmatrix(schemeFile,'NumHeaderLines',1);
if size(schemes,2)~=cfg.nComponent || any(~isfinite(schemes(:)))
    error('Frozen feasible-flow scheme matrix has invalid dimensions or data.');
end
expectedSchemes=1856;
if size(schemes,1)~=expectedSchemes
    error('Expected %d feasible-flow schemes, but found %d.',expectedSchemes,size(schemes,1));
end
fprintf('Components=%d | structural types=%d | feasible-flow schemes=%d\n', ...
    cfg.nComponent,cfg.nTypes,size(schemes,1));

% Steps 2-4: build component MDDs, combine components within each flow scheme,
% and OR-merge all frozen feasible-flow scheme MDDs.
tBuild=tic;
mgr=mfdd_mdd_initialize();
[mgr,boolRoot]=mfdd_mdd_create_terminal_node(mgr,0);
nStatesByLevel=cfg.nStates(cfg.variableOrder);
nSchemes=size(schemes,1);
for k=1:nSchemes
    [mgr,componentRoots]=mfdd_step2_build_component_mdds(mgr,cfg,schemes(k,:));
    [mgr,flowRoot]=mfdd_step3_and_combine_flow_mdd(mgr,componentRoots,nStatesByLevel);
    [mgr,boolRoot]=mfdd_mdd_apply(mgr,boolRoot,flowRoot,'or',nStatesByLevel);
    if mod(k,chunkSize)==0 && k<nSchemes
        % Retain canonical nodes and node maps; clear only transient Apply cache.
        mgr.applyCache=containers.Map('KeyType','char','ValueType','double');
        fprintf('Processed %d/%d feasible-flow schemes\n',k,nSchemes);
    end
end
booleanBuildSeconds=toc(tBuild);

% Step 5: map Boolean success to the requested system-flow demand d=3.
tStep5=tic;
[mgr,mtRoot]=mfdd_step5_map_boolean_to_multiterminal(mgr,boolRoot,3);
step5Seconds=toc(tStep5);

% Step 6: MAX merge for the single requested demand.
tStep6=tic;
[mgr,mfddRoot]=mfdd_step6_max_merge(mgr,mtRoot, ...
    struct('demands',3,'nStates',nStatesByLevel,'variableOrder',cfg.variableOrder));
step6Seconds=toc(tStep6);

% Evaluate the final multi-terminal decision diagram using component probabilities.
tEval=tic;
[reliability,evalStats]=evaluate_mfdd_reliability(mgr,mfddRoot,probs);
probabilityEvaluationSeconds=toc(tEval);
totalSeconds=booleanBuildSeconds+step5Seconds+step6Seconds+probabilityEvaluationSeconds;
reachable=get_mfdd_reachable_statistics(mgr,mfddRoot);
absoluteError=abs(reliability-reference);
status='PASS';
if absoluteError>tol
    status='FAIL';
    error('MFDD/weighted Transfer-DP mismatch: %.3e > %.1e.',absoluteError,tol);
end
if reliability<0 || reliability>1
    error('Invalid MFDD reliability for the 21-component network.');
end

row={networkCase,cfg.nComponent,cfg.nTypes,nSchemes,reference,reliability,absoluteError, ...
    booleanBuildSeconds,step5Seconds,step6Seconds,probabilityEvaluationSeconds,totalSeconds, ...
    reachable.decisionNodes,reachable.terminalNodes,reachable.totalNodes, ...
    mgr.createdDecisionNodes,mgr.createdTerminalNodes,mgr.applyCalls, ...
    mgr.applyExpandedCalls,mgr.applyCacheHits, ...
    mgr.applyCacheHits/max(mgr.applyCalls,1),evalStats.memoizedNodes,status};

fprintf('MFDD reliability (d=3, 100 h)=%.15g | Transfer-DP reference=%.15g | error=%.3e | %s\n', ...
    reliability,reference,absoluteError,status);
fprintf('Reachable nodes=%d | manager nodes=%d | Apply calls=%d | total=%.3f s\n', ...
    reachable.totalNodes,mgr.createdDecisionNodes+mgr.createdTerminalNodes,mgr.applyCalls,totalSeconds);

save(fullfile(resultsDir,'21Component_MFDD_Workspace.mat'), ...
    'cfg','probs','reference','schemes','mgr','boolRoot','mtRoot','mfddRoot', ...
    'reliability','evalStats','reachable','row');
write_results_csv(fullfile(resultsDir,'21Component_MFDD_Reliability.csv'), ...
    {'NetworkCase','NComponents','NStructuralTypes','FeasibleFlowSchemes', ...
    'WeightedTransferDP_Reliability_d3_100h','MFDD_Reliability_d3_100h', ...
    'AbsoluteError','BooleanBuild_s','Step5_s','Step6_s', ...
    'ProbabilityEvaluation_s','TotalMFDD_s','ReachableDecisionNodes', ...
    'ReachableTerminalNodes','ReachableTotalNodes','ManagerDecisionNodes', ...
    'ManagerTerminalNodes','ApplyCalls','ApplyExpandedCalls','ApplyCacheHits', ...
    'ApplyCacheHitRate','ProbabilityEvaluationMemoNodes','ValidationStatus'},row);
write_results_csv(fullfile(resultsDir,'21Component_MFDD_Validation.csv'), ...
    {'NetworkCase','ValidationItem','ObservedError','Tolerance','Status'}, ...
    {networkCase,'MFDD vs weighted Transfer-DP reference',absoluteError,tol,status});

report.summary=row;
report.validation={networkCase,'MFDD vs weighted Transfer-DP reference',absoluteError,tol,status};
report.pass=true;
report.networkCase=networkCase;
report.resultsDirectory=resultsDir;
fprintf('21-COMPONENT MFDD RELIABILITY EVALUATION COMPLETE.\n');
fprintf('Results: %s\n',resultsDir);
end

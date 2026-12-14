function cfg = configure_state_scalability_case(m, capacityOverride, thresholds, componentType)
% Configuration for the Section-4 Stage-2 topology:
%   m parallel components in series with one bottleneck component.
%   GS = min(q_b, sum(q_i)).
%
% Backward-compatible call:
%   cfg = configure_state_scalability_case(m)
% uses the paper's original three-state capacities [0 3 6] and [0 5 7].
%
% Generalized calls:
%   cfg = configure_state_scalability_case(m, capacityOverride)
%   cfg = configure_state_scalability_case(m, capacityOverride, thresholds, componentType)
% where capacityOverride is a 1-by-(m+1) cell array. Each cell contains the
% ordered capacity levels of that component and may have a different length.
% Components assigned the same componentType must have identical state grids.
%
% IMPORTANT: capacityOverride values other than the defaults are model inputs,
% not values inferred from the manuscript. State-count experiments must document
% the chosen extra capacity levels as explicit test assumptions.
if nargin < 1 || isempty(m), m = 2; end
validateattributes(m, {'numeric'}, {'scalar','integer','>=',2});
if nargin < 2, capacityOverride = []; end
if nargin < 3 || isempty(thresholds), thresholds = [3 7]; end
if nargin < 4, componentType = []; end

if isempty(capacityOverride)
    capacityOverride = [repmat({[0 3 6]},1,m), {[0 5 7]}];
end
if ~iscell(capacityOverride) || numel(capacityOverride) ~= m+1
    error('capacityOverride must be a cell array with m+1 capacity vectors.');
end
capacityOverride = reshape(capacityOverride,1,[]);
for i = 1:numel(capacityOverride)
    c = capacityOverride{i};
    validateattributes(c, {'numeric'}, {'vector','nonempty','real','finite'});
    c = double(reshape(c,1,[]));
    if any(diff(c) <= 0) || c(1) ~= 0
        error('Each capacity vector must start at 0 and be strictly increasing.');
    end
    if any(abs(c-round(c)) > 1e-12)
        error(['This six-step flow-allocation implementation currently requires ', ...
               'integer capacity levels. Component %d has noninteger capacities.'],i);
    end
    capacityOverride{i} = c;
end
validateattributes(thresholds, {'numeric'}, {'vector','numel',2,'real','finite','positive'});
if thresholds(1) >= thresholds(2)
    error('System-state thresholds must be strictly increasing.');
end

if isempty(componentType)
    % Infer exchangeable component types from identical capacity grids.
    componentType = zeros(1,m+1);
    nextType = 0;
    for i = 1:m+1
        found = false;
        for j = 1:i-1
            if isequal(capacityOverride{i},capacityOverride{j})
                componentType(i) = componentType(j);
                found = true;
                break;
            end
        end
        if ~found
            nextType = nextType + 1;
            componentType(i) = nextType;
        end
    end
end
if numel(componentType) ~= m+1
    error('componentType must contain one type label per component.');
end
componentType = reshape(componentType,1,[]);
for t = unique(componentType,'stable')
    ids = find(componentType == t);
    ref = capacityOverride{ids(1)};
    for j = ids
        if ~isequal(capacityOverride{j},ref)
            error('Components of the same type must share an identical capacity grid.');
        end
    end
end

cfg.name = sprintf('Section 4 Stage-2 generalized case, m=%d parallel components',m);
cfg.mParallel = m;
cfg.nComponent = m + 1;
cfg.bottleneckComponent = m + 1;
cfg.capacity = capacityOverride;
cfg.componentType = componentType;
cfg.variableOrder = [cfg.bottleneckComponent, 1:m];
cfg.nStates = cellfun(@numel, cfg.capacity);
cfg.systemStateThresholds = reshape(double(thresholds),1,2);
cfg.nSystemStates = 3;
typeList = unique(cfg.componentType,'stable');
cfg.nSignatureKeyColumns = 0;
for kk = 1:numel(typeList)
    firstID = find(cfg.componentType == typeList(kk),1);
    cfg.nSignatureKeyColumns = cfg.nSignatureKeyColumns + cfg.nStates(firstID);
end

% Enumerate attainable maximum-flow values to define the demand set.
sumLevels = 0;
for i = 1:m
    sumLevels = unique(sumLevels(:) + cfg.capacity{i}(:)');
end
qb = cfg.capacity{cfg.bottleneckComponent};
allGS = [];
for a = 1:numel(sumLevels)
    allGS = [allGS, min(qb, sumLevels(a))]; %#ok<AGROW>
end
cfg.demands = unique(allGS(allGS > 0));
end

function [mgr, outID] = mfdd_mdd_apply(mgr, idA, idB, operation, nStates)
% Memoized Apply for commutative AND, OR and MAX operations.
operation = lower(operation);
mgr.applyCalls = mgr.applyCalls + 1;
lo = min(idA,idB); hi = max(idA,idB);
cacheKey = sprintf('%s|%d|%d',operation,lo,hi);
if isKey(mgr.applyCache,cacheKey)
    outID = mgr.applyCache(cacheKey);
    mgr.applyCacheHits = mgr.applyCacheHits + 1;
    return;
end
mgr.applyExpandedCalls = mgr.applyExpandedCalls + 1;
A = mgr.nodes(idA); B = mgr.nodes(idB);
if A.var == 0 && B.var == 0
    switch operation
        case 'and', value = double(A.value ~= 0 && B.value ~= 0);
        case 'or',  value = double(A.value ~= 0 || B.value ~= 0);
        case 'max', value = max(A.value,B.value);
        otherwise, error('Unsupported MDD operation: %s',operation);
    end
    [mgr,outID] = mfdd_mdd_create_terminal_node(mgr,value);
    mgr.applyCache(cacheKey) = outID;
    return;
end
if A.var == 0
    v = B.var;
elseif B.var == 0
    v = A.var;
else
    v = min(A.var,B.var);
end
if A.var == v, childA = A.children; else, childA = repmat(idA,1,nStates(v)); end
if B.var == v, childB = B.children; else, childB = repmat(idB,1,nStates(v)); end
if numel(childA) ~= nStates(v) || numel(childB) ~= nStates(v)
    error('Inconsistent branch count at variable level %d.',v);
end
children = zeros(1,nStates(v));
for s = 1:nStates(v)
    [mgr,children(s)] = mfdd_mdd_apply(mgr,childA(s),childB(s),operation,nStates);
end
[mgr,outID] = mfdd_mdd_create_decision_node(mgr,v,children);
mgr.applyCache(cacheKey) = outID;
end

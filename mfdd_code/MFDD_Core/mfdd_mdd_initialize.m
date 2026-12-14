function mgr = mfdd_mdd_initialize()
% Initialize reduced ordered MDD manager with canonical node maps and Apply cache.
mgr.nodes = struct('var', {}, 'children', {}, 'value', {});
mgr.terminalMap = containers.Map('KeyType','char','ValueType','double');
mgr.decisionMap = containers.Map('KeyType','char','ValueType','double');
mgr.applyCache = containers.Map('KeyType','char','ValueType','double');
mgr.applyCalls = 0;
mgr.applyExpandedCalls = 0;
mgr.applyCacheHits = 0;
mgr.createdDecisionNodes = 0;
mgr.createdTerminalNodes = 0;
end

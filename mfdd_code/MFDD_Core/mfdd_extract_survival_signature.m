function [sigMatrix, counts] = mfdd_extract_survival_signature(mgr, rootID, cfg)
% Extract survival signature by dynamic aggregation over (MDD node, state-count)
% pairs. Unlike a brute-force path walk, merged states with the same node and
% type/state counts are accumulated with multiplicity.
[keyRows,typeList,typeOffsets] = mfdd_generate_signature_keys(cfg);
if isfield(cfg,'signatureType'), typeAssignment=cfg.signatureType; else, typeAssignment=cfg.componentType; end
nTypeStates = size(keyRows,2);
counts.total = zeros(size(keyRows,1),1);
counts.byH = zeros(size(keyRows,1),3);

% A DP state contains current node, counts vector and number of assignments
% represented by this state. State vectors are merged at each variable level.
states = struct('node',rootID,'counts',zeros(1,nTypeStates),'mult',1);
for level = 1:cfg.nComponent
    comp = cfg.variableOrder(level);
    typePos = find(typeList == typeAssignment(comp),1);
    stateOffset = typeOffsets(typePos);
    nextStates = struct('node',{},'counts',{},'mult',{});
    indexMap = containers.Map('KeyType','char','ValueType','double');
    for ii = 1:numel(states)
        cur = states(ii);
        node = mgr.nodes(cur.node);
        if node.var ~= 0 && node.var < level
            error('Variable order violation during signature extraction.');
        end
        for s = 1:cfg.nStates(comp)
            if node.var == level
                child = node.children(s);
            else
                % Current variable was reduced/skipped by this MDD path.
                child = cur.node;
            end
            c = cur.counts;
            c(stateOffset+s) = c(stateOffset+s)+1;
            key = sprintf('%d|',child);
            key = [key sprintf('%d,',c)];
            if isKey(indexMap,key)
                jj = indexMap(key);
                nextStates(jj).mult = nextStates(jj).mult + cur.mult;
            else
                jj = numel(nextStates)+1;
                nextStates(jj) = struct('node',child,'counts',c,'mult',cur.mult); %#ok<AGROW>
                indexMap(key)=jj;
            end
        end
    end
    states = nextStates;
end

for ii = 1:numel(states)
    node = mgr.nodes(states(ii).node);
    if node.var ~= 0, error('MFDD has a decision node after all variables.'); end
    key = states(ii).counts;
    row = find(all(keyRows == key,2),1);
    if isempty(row), error('Could not map a state-count vector to signature row.'); end
    gs = node.value;
    if gs < cfg.systemStateThresholds(1), H=0;
    elseif gs < cfg.systemStateThresholds(2), H=1;
    else, H=2;
    end
    counts.total(row)=counts.total(row)+states(ii).mult;
    counts.byH(row,H+1)=counts.byH(row,H+1)+states(ii).mult;
end

phi = counts.byH ./ max(counts.total,1);
phi(counts.total==0,:) = NaN;
phiGE1 = phi(:,2)+phi(:,3);
phiGE2 = phi(:,3);
sigMatrix = [keyRows,phi,phiGE1,phiGE2];
end

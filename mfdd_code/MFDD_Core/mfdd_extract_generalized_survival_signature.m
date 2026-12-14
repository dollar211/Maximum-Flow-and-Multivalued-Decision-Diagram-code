function [out, dpStats] = mfdd_extract_generalized_survival_signature(mgr, rootID, cfg)
%MFDD_EXTRACT_GENERALIZED_SURVIVAL_SIGNATURE Extract multi-state signature
% by dynamic aggregation over (MFDD node, reliability-type state counts).
% The output is conditional on the counts of components in each state for
% each reliability type. It does not use component structural TypeID groups.
[keyRows,typeList,typeOffsets] = mfdd_generate_signature_keys(cfg);
nKey = size(keyRows,2); nRow = size(keyRows,1); nComp = cfg.nComponent;
demands = cfg.demands(:)';
if isempty(demands) || any(demands<1) || any(demands~=round(demands)) || any(diff(demands)<=0)
    error('cfg.demands must be a strictly increasing vector of positive integer demands.');
end
maxDemand=max(demands);

% Fast lookup from a state-count vector to its output row.
rowMap = containers.Map('KeyType','char','ValueType','double');
for r=1:nRow
    rowMap(countKey(keyRows(r,:))) = r;
end

% Dynamic program: equivalent partial assignments are merged when both the
% current MFDD node and accumulated reliability-type state counts agree.
states = struct('node',rootID,'counts',zeros(1,nKey),'mult',1);
dpStatesPerLevel = zeros(1,nComp);
for level=1:nComp
    comp=cfg.variableOrder(level);
    if isfield(cfg,'signatureType'), typeAssignment=cfg.signatureType; else, typeAssignment=cfg.componentType; end
    typePos=find(typeList==typeAssignment(comp),1);
    if isempty(typePos), error('Component %d has no signature type.',comp); end
    offset=typeOffsets(typePos);
    nextStates=struct('node',{},'counts',{},'mult',{});
    indexMap=containers.Map('KeyType','char','ValueType','double');
    for ii=1:numel(states)
        cur=states(ii); node=mgr.nodes(cur.node);
        if node.var~=0 && node.var<level
            error('Variable-order violation at level %d.',level);
        end
        for s=1:cfg.nStates(comp)
            if node.var==level
                child=node.children(s);
            elseif node.var>level || node.var==0
                child=cur.node;
            else
                error('Unexpected MFDD node ordering.');
            end
            c=cur.counts; c(offset+s)=c(offset+s)+1;
            key=[sprintf('%d|',child),countKey(c)];
            if isKey(indexMap,key)
                jj=indexMap(key); nextStates(jj).mult=nextStates(jj).mult+cur.mult;
            else
                jj=numel(nextStates)+1;
                nextStates(jj)=struct('node',child,'counts',c,'mult',cur.mult); %#ok<AGROW>
                indexMap(key)=jj;
            end
        end
    end
    states=nextStates; dpStatesPerLevel(level)=numel(states);
end

total=zeros(nRow,1); success=zeros(nRow,numel(demands));
for ii=1:numel(states)
    node=mgr.nodes(states(ii).node);
    if node.var~=0, error('A decision node remains after all components have been processed.'); end
    r=rowMap(countKey(states(ii).counts)); total(r)=total(r)+states(ii).mult;
    for j=1:numel(demands)
        if node.value>=demands(j), success(r,j)=success(r,j)+states(ii).mult; end
    end
end
phi=success./max(total,1); phi(total==0,:)=NaN;
if any(total==0)
    error('Some theoretically possible reliability-type state-count rows were not reached by the MFDD traversal.');
end

% Convert cumulative signatures P(GS >= d | l) into exact-state signatures.
% For consecutive demands 1,...,D, this yields P(GS = 0),...,P(GS = D).
if ~isequal(demands,1:maxDemand)
    error('Exact-state output currently requires consecutive demands 1:maxDemand.');
end
exactPhi=zeros(nRow,maxDemand+1);
exactPhi(:,1)=1-phi(:,1);
for s=1:maxDemand-1
    exactPhi(:,s+1)=phi(:,s)-phi(:,s+1);
end
exactPhi(:,maxDemand+1)=phi(:,maxDemand);
smallNegative=exactPhi<0 & exactPhi>-1e-12; exactPhi(smallNegative)=0;
if any(exactPhi(:)<-1e-12) || any(abs(sum(exactPhi,2)-1)>1e-10)
    error('Extracted exact-state signature is not a valid probability distribution.');
end

out.keyRows=keyRows; out.typeList=typeList; out.typeOffsets=typeOffsets;
out.demands=demands; out.multiplicity=total; out.successMultiplicity=success;
% The returned signature is represented in exact system-state form.
out.exactPhi=exactPhi;
out.exactStateMatrix=[keyRows,total,exactPhi];
dpStats.statesPerLevel=dpStatesPerLevel;
dpStats.finalDPStates=numel(states);
dpStats.signatureRows=nRow;
dpStats.multiplicitySum=sum(total);
dpStats.totalAssignments=prod(cfg.nStates);
end

function k=countKey(x)
k=sprintf('%d,',x);
end

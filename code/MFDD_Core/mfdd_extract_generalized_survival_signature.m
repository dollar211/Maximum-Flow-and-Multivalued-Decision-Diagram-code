function [out, dpStats] = mfdd_extract_generalized_survival_signature(mgr, rootID, cfg)
% Generalized extraction of P(GS>=d | type-state counts), d=1..maxDemand.
% This preserves the original MDD-state-count dynamic-programming idea,
% but returns one survival probability column per requested demand.
[keyRows,typeList,typeOffsets] = mfdd_generate_signature_keys(cfg);
nKey = size(keyRows,2);
nRow = size(keyRows,1);
nComp = cfg.nComponent;
maxDemand = max(cfg.demands);

% Fast key-row lookup.
rowMap = containers.Map('KeyType','char','ValueType','double');
for r=1:nRow
    rowMap(countKey(keyRows(r,:))) = r;
end

states = struct('node',rootID,'counts',zeros(1,nKey),'mult',1);
dpStatesPerLevel = zeros(1,nComp);
for level=1:nComp
    comp=cfg.variableOrder(level);
    typePos=find(typeList==cfg.componentType(comp),1);
    if isempty(typePos), error('Component type missing from signature keys.'); end
    offset=typeOffsets(typePos);
    nextStates=struct('node',{},'counts',{},'mult',{});
    indexMap=containers.Map('KeyType','char','ValueType','double');
    for ii=1:numel(states)
        cur=states(ii);
        node=mgr.nodes(cur.node);
        if node.var~=0 && node.var<level
            error('Variable order violation at level %d.',level);
        end
        for s=1:cfg.nStates(comp)
            if node.var==level
                child=node.children(s);
            elseif node.var>level || node.var==0
                child=cur.node;
            else
                error('Unexpected MDD node ordering.');
            end
            c=cur.counts;
            c(offset+s)=c(offset+s)+1;
            key=[sprintf('%d|',child),countKey(c)];
            if isKey(indexMap,key)
                jj=indexMap(key);
                nextStates(jj).mult=nextStates(jj).mult+cur.mult;
            else
                jj=numel(nextStates)+1;
                nextStates(jj)=struct('node',child,'counts',c,'mult',cur.mult); %#ok<AGROW>
                indexMap(key)=jj;
            end
        end
    end
    states=nextStates;
    dpStatesPerLevel(level)=numel(states);
end

total=zeros(nRow,1);
success=zeros(nRow,maxDemand);
for ii=1:numel(states)
    node=mgr.nodes(states(ii).node);
    if node.var~=0, error('Decision node remains after all variables.'); end
    r=rowMap(countKey(states(ii).counts));
    total(r)=total(r)+states(ii).mult;
    for d=1:maxDemand
        if node.value>=d
            success(r,d)=success(r,d)+states(ii).mult;
        end
    end
end
phi=success./max(total,1);
phi(total==0,:)=NaN;
out.keyRows=keyRows;
out.typeList=typeList;
out.typeOffsets=typeOffsets;
out.multiplicity=total;
out.successMultiplicity=success;
out.phi=phi;
out.matrix=[keyRows,total,phi];
dpStats.statesPerLevel=dpStatesPerLevel;
dpStats.finalDPStates=numel(states);
dpStats.signatureRows=nRow;
dpStats.multiplicitySum=sum(total);
end

function k=countKey(x)
k=sprintf('%d,',x);
end

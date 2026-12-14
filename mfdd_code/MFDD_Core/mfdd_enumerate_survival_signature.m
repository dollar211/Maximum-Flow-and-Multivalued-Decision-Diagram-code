function [sigMatrix, dist, maxFlowCalls] = mfdd_enumerate_survival_signature(cfg)
% Independent full enumeration for generalized topology GS=min(qb,sum(qi)).
[keyRows,typeList,typeOffsets] = mfdd_generate_signature_keys(cfg);
if isfield(cfg,'signatureType'), typeAssignment=cfg.signatureType; else, typeAssignment=cfg.componentType; end
Ntotal=zeros(size(keyRows,1),1); NH=zeros(size(keyRows,1),3);
dist = containers.Map('KeyType','double','ValueType','double');
maxFlowCalls=0; stateAssignment=ones(1,cfg.nComponent);
recurse(1);
phi=NH./max(Ntotal,1); phi(Ntotal==0,:)=NaN;
sigMatrix=[keyRows,phi,phi(:,2)+phi(:,3),phi(:,3)];

    function recurse(pos)
        if pos <= cfg.nComponent
            comp=pos;
            for s=1:cfg.nStates(comp)
                stateAssignment(comp)=s;
                recurse(pos+1);
            end
            return;
        end
        branchIDs=1:cfg.mParallel;
        qbID=cfg.bottleneckComponent;
        qsum=0;
        for c=branchIDs, qsum=qsum+cfg.capacity{c}(stateAssignment(c)); end
        gs=min(cfg.capacity{qbID}(stateAssignment(qbID)),qsum);
        maxFlowCalls=maxFlowCalls+1;
        if gs<cfg.systemStateThresholds(1), H=0;
        elseif gs<cfg.systemStateThresholds(2), H=1;
        else, H=2;
        end
        key=zeros(1,size(keyRows,2));
        for c=1:cfg.nComponent
            tp=find(typeList==typeAssignment(c),1);
            key(typeOffsets(tp)+stateAssignment(c)) = key(typeOffsets(tp)+stateAssignment(c))+1;
        end
        row=find(all(keyRows==key,2),1);
        Ntotal(row)=Ntotal(row)+1; NH(row,H+1)=NH(row,H+1)+1;
        if isKey(dist,gs), dist(gs)=dist(gs)+1; else, dist(gs)=1; end
    end
end

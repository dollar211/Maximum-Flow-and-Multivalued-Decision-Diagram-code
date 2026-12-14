function [keyRows, typeList, typeOffsets] = mfdd_generate_signature_keys(cfg)
%MFDD_GENERATE_SIGNATURE_KEYS Generate all component-state-count vectors.
% For the 21-component paper case, cfg.signatureType is the reliability-type
% assignment (20 ordinary components + component C). The legacy componentType
% field is used only by older generic test configurations that do not define
% signatureType.
if isfield(cfg,'signatureType')
    typeAssignment=cfg.signatureType;
else
    typeAssignment=cfg.componentType;
end
if numel(typeAssignment)~=cfg.nComponent
    error('Signature type assignment must contain one entry per component.');
end
typeList = unique(typeAssignment,'stable');
keyRows = 0; typeOffsets = zeros(1,numel(typeList)+1);
for t = 1:numel(typeList)
    ids = find(typeAssignment == typeList(t));
    S = unique(cfg.nStates(ids));
    if numel(S) ~= 1
        error('All components within a signature type must have the same number of states.');
    end
    comp = weakCompositions(numel(ids),S);
    if isequal(keyRows,0)
        keyRows = comp;
    else
        A = keyRows; B = comp;
        keyRows = zeros(size(A,1)*size(B,1),size(A,2)+size(B,2));
        rr = 0;
        for i = 1:size(A,1)
            for j = 1:size(B,1)
                rr=rr+1; keyRows(rr,:)=[A(i,:),B(j,:)];
            end
        end
    end
    typeOffsets(t+1) = typeOffsets(t) + S;
end
end

function C = weakCompositions(n,S)
% Rows sum to n; first-state count descends.
C = zeros(0,S);
recurse(1,n,zeros(1,S));
    function recurse(pos,remaining,x)
        if pos == S
            x(pos)=remaining; C(end+1,:)=x; %#ok<AGROW>
            return;
        end
        for v=remaining:-1:0
            x(pos)=v; recurse(pos+1,remaining-v,x);
        end
    end
end

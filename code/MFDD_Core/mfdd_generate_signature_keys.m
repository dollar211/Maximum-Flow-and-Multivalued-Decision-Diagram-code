function [keyRows, typeList, typeOffsets] = mfdd_generate_signature_keys(cfg)
% Generate all possible state-count vectors for each component type.
typeList = unique(cfg.componentType,'stable');
keyRows = 0; typeOffsets = zeros(1,numel(typeList)+1);
for t = 1:numel(typeList)
    ids = find(cfg.componentType == typeList(t));
    S = unique(cfg.nStates(ids));
    if numel(S) ~= 1
        error('All components of a type must have the same number of states.');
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
% Rows sum to n; first-state count descends, matching original table order.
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

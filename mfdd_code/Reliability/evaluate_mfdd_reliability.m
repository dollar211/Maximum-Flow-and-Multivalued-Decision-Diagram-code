function [value,stats]=evaluate_mfdd_reliability(mgr,rootID,probs)
% Exact probability evaluation of a reduced ordered multi-valued DD.
% Terminal value >=3 denotes successful system function.
memo=containers.Map('KeyType','double','ValueType','double');
[value]=visit(rootID);
stats.memoizedNodes=memo.Count;
    function v=visit(id)
        if isKey(memo,id),v=memo(id);return;end
        nd=mgr.nodes(id);
        if nd.var==0
            v=double(nd.value>=3);
        else
            if nd.var<1 || nd.var>size(probs,1),error('MDD variable level outside probability matrix.');end
            if numel(nd.children)~=3,error('Expected three-state MDD node at level %d.',nd.var);end
            v=0;
            for s=1:3
                v=v+probs(nd.var,s)*visit(nd.children(s));
            end
        end
        memo(id)=v;
    end
end

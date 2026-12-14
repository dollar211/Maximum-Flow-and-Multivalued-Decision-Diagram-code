function s=get_mfdd_reachable_statistics(mgr,rootID)
seen=false(1,numel(mgr.nodes)); stack=rootID;
while ~isempty(stack)
    id=stack(end);stack(end)=[];
    if seen(id),continue;end
    seen(id)=true;nd=mgr.nodes(id);
    if nd.var~=0,stack=[stack nd.children];end %#ok<AGROW>
end
ids=find(seen); dec=0;term=0;
for id=ids
    if mgr.nodes(id).var==0,term=term+1;else,dec=dec+1;end
end
s.decisionNodes=dec;s.terminalNodes=term;s.totalNodes=numel(ids);
end

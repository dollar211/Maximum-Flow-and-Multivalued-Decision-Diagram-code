function stats = mfdd_get_reachable_statistics(mgr, rootID)
% Count only nodes reachable from the FINAL MFDD root, separately from all
% intermediate nodes retained by the shared manager during construction.
seen = false(1,numel(mgr.nodes)); stack = rootID;
while ~isempty(stack)
    id = stack(end); stack(end)=[];
    if seen(id), continue; end
    seen(id)=true;
    node=mgr.nodes(id);
    if node.var ~= 0, stack=[stack,node.children]; %#ok<AGROW>
    end
end
ids=find(seen); vars=[mgr.nodes(ids).var];
termIDs=ids(vars==0); decIDs=ids(vars~=0);
termVals=unique([mgr.nodes(termIDs).value]);
stats.reachableNodeCount=numel(ids);
stats.reachableDecisionNodeCount=numel(decIDs);
stats.reachableTerminalNodeCount=numel(termIDs);
stats.reachableTerminalValues=sort(termVals);
stats.managerNodeCount=numel(mgr.nodes);
stats.managerDecisionNodeCount=sum([mgr.nodes.var]~=0);
stats.managerTerminalNodeCount=sum([mgr.nodes.var]==0);
stats.applyCalls=mgr.applyCalls;
stats.applyExpandedCalls=mgr.applyExpandedCalls;
stats.applyCacheHits=mgr.applyCacheHits;
stats.createdDecisionNodes=mgr.createdDecisionNodes;
stats.createdTerminalNodes=mgr.createdTerminalNodes;
end

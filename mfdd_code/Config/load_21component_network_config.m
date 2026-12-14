function cfg = load_21component_network_config(root)
%LOAD_21COMPONENT_NETWORK_CONFIG Load the retained 21-component B1-F-1R network.
edgeFile = fullfile(root,'Input','Networks','B1F1R_21Component_EdgeList.csv');
structuralGroupFile = fullfile(root,'Input','Networks','B1F1R_21Component_StructuralGroups.csv');
if ~exist(edgeFile,'file'), error('Missing EdgeList: %s',edgeFile); end
if ~exist(structuralGroupFile,'file'), error('Missing StructuralGroups: %s',structuralGroupFile); end

e = readcell(edgeFile);
h = cellfun(@(x) char(string(x)),e(1,:),'UniformOutput',false);
rows = e(2:end,:);
ix = @(s)find(strcmp(h,s),1);
iComp=ix('Component'); iFrom=ix('FromNodeID'); iTo=ix('ToNodeID');
iCap=ix('StateCapacityValues'); iEdgeType=ix('TypeID');
if any(cellfun(@isempty,{iComp,iFrom,iTo,iCap,iEdgeType}))
    error('Unexpected EdgeList schema in %s.',edgeFile);
end
n = size(rows,1);
cfg.name = 'B1-F-1R 21-component network';
cfg.networkCase = '21ComponentNetwork';
cfg.nComponent = n;
cfg.componentNames = cell(1,n);
cfg.edgeFrom=zeros(1,n); cfg.edgeTo=zeros(1,n);
cfg.capacity=cell(1,n); edgeTypeID=zeros(1,n);
for k=1:n
    cfg.componentNames{k}=char(string(rows{k,iComp}));
    cfg.edgeFrom(k)=localNumber(rows{k,iFrom},'FromNodeID',k);
    cfg.edgeTo(k)=localNumber(rows{k,iTo},'ToNodeID',k);
    edgeTypeID(k)=localNumber(rows{k,iEdgeType},'EdgeList TypeID',k);
    capText=char(string(rows{k,iCap}));
    cap=sscanf(regexprep(capText,'[\[\]]',''),'%f').';
    if isempty(cap), error('Could not parse capacity vector for component %s.',cfg.componentNames{k}); end
    cfg.capacity{k}=cap;
end
cfg.nNode=max([cfg.edgeFrom cfg.edgeTo]);
cfg.nStates=cellfun(@numel,cfg.capacity);

t=readcell(structuralGroupFile);
th=cellfun(@(x) char(string(x)),t(1,:),'UniformOutput',false);
tr=t(2:end,:);
it=find(strcmp(th,'TypeID'),1); iname=find(strcmp(th,'TypeName'),1);
im=find(strcmp(th,'Members'),1); icount=find(strcmp(th,'ComponentCount'),1);
if any(cellfun(@isempty,{it,iname,im,icount}))
    error('Unexpected StructuralGroups schema in %s.',structuralGroupFile);
end
typeIDs=zeros(size(tr,1),1);
for k=1:size(tr,1), typeIDs(k)=localNumber(tr{k,it},'TypeID',k); end
if any(~isfinite(typeIDs)) || any(typeIDs<1) || any(typeIDs~=round(typeIDs)) || numel(unique(typeIDs))~=numel(typeIDs)
    error('TypeID values must be unique positive integers in %s.',structuralGroupFile);
end
cfg.nStructuralGroups=max(typeIDs);
cfg.nTypes=cfg.nStructuralGroups; % Backward-compatible alias for legacy scripts
if ~isequal(sort(typeIDs(:))',(1:cfg.nStructuralGroups))
    error('TypeID values must be contiguous from 1 to nTypes in %s.',structuralGroupFile);
end
cfg.structuralGroupID=zeros(1,n); cfg.structuralGroupNames=cell(1,cfg.nStructuralGroups);
cfg.componentType=zeros(1,n); cfg.typeNames=cell(1,cfg.nStructuralGroups); % Legacy aliases
for k=1:size(tr,1)
    tid=typeIDs(k);
    cfg.structuralGroupNames{tid}=char(string(tr{k,iname}));
    cfg.typeNames{tid}=cfg.structuralGroupNames{tid};
    members=split(string(tr{k,im}),';');
    listed=strings(1,0);
    for j=1:numel(members)
        memberName=strtrim(members(j));
        if strlength(memberName)==0, continue; end
        listed(end+1)=memberName; %#ok<AGROW>
        q=find(strcmp(cfg.componentNames,char(memberName)),1);
        if isempty(q), error('Type %d lists unknown component "%s".',tid,char(memberName)); end
        if cfg.structuralGroupID(q)~=0, error('Component %s appears in multiple structural types.',char(memberName)); end
        cfg.structuralGroupID(q)=tid; cfg.componentType(q)=tid;
    end
    declaredCount=localNumber(tr{k,icount},'ComponentCount',k);
    if numel(listed)~=declaredCount
        error('Type %d declares %g members but lists %d.',tid,declaredCount,numel(listed));
    end
end
if any(cfg.structuralGroupID==0), error('Some components have no structural type assignment.'); end
if any(cfg.structuralGroupID~=edgeTypeID)
    bad=find(cfg.structuralGroupID~=edgeTypeID,1);
    error('Type membership and EdgeList TypeID disagree for component %s.',cfg.componentNames{bad});
end
if n~=21, error('Expected the retained 21-component network, but found %d components.',n); end
cfg.variableOrder=1:n;
cfg.demands=3;
end

function x=localNumber(v,fieldName,rowID)
if isnumeric(v) && isscalar(v)
    x=double(v);
else
    x=str2double(strtrim(char(string(v))));
end
if ~isscalar(x) || ~isfinite(x)
    error('Invalid numeric value in %s at data row %d.',fieldName,rowID);
end
end

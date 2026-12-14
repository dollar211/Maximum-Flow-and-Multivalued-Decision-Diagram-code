function [probs,reference,signatureInfo] = load_21component_probabilities(root,cfg)
%LOAD_21COMPONENT_PROBABILITIES Load 100-hour probabilities and identify
% reliability-parameter types for Survival Signature extraction.
% Type 1: the 20 ordinary components (identical transition parameters).
% Type 2: component C (its transition parameters differ from Type 1).

f = fullfile(root,'Input','ProbabilityModel','ComponentProbabilities_100h.csv');
if ~exist(f,'file'), error('Missing component probability CSV: %s',f); end
C=readcell(f);
if size(C,1)<2, error('Component probability CSV is empty: %s',f); end
h=cellfun(@(x)strtrim(char(string(x))),C(1,:),'UniformOutput',false);
iCase=col(h,'NetworkCase'); iComp=col(h,'ComponentIndex'); iName=col(h,'Component');
iL10=col(h,'Lambda10_per_hour'); iL21=col(h,'Lambda21_per_hour');
iP0=col(h,'P0'); iP1=col(h,'P1'); iP2=col(h,'P2');
if any(cellfun(@isempty,{iCase,iComp,iName,iL10,iL21,iP0,iP1,iP2}))
    error('Unexpected component probability CSV schema: %s',f);
end
rows=C(2:end,:); selected=false(size(rows,1),1);
for k=1:size(rows,1)
    selected(k)=strcmp(strtrim(char(string(rows{k,iCase}))),cfg.networkCase);
end
D=rows(selected,:);
if size(D,1)~=cfg.nComponent
    error('Probability rows mismatch: got %d, expected %d.',size(D,1),cfg.nComponent);
end
probs=zeros(cfg.nComponent,3); componentIndex=zeros(cfg.nComponent,1);
componentNames=cell(cfg.nComponent,1); transitionParameters=zeros(cfg.nComponent,2);
for k=1:cfg.nComponent
    componentIndex(k)=num(D{k,iComp},'ComponentIndex',k);
    componentNames{k}=strtrim(char(string(D{k,iName})));
    if ~strcmp(componentNames{k},cfg.componentNames{k})
        error('Component-name/order mismatch at probability row %d: %s vs %s.',k,componentNames{k},cfg.componentNames{k});
    end
    transitionParameters(k,:)=[num(D{k,iL10},'Lambda10_per_hour',k), ...
                                num(D{k,iL21},'Lambda21_per_hour',k)];
    probs(k,:)=[num(D{k,iP0},'P0',k),num(D{k,iP1},'P1',k),num(D{k,iP2},'P2',k)];
end
if any(componentIndex(:)'~=(1:cfg.nComponent))
    error('Component order mismatch in probability CSV.');
end
if any(abs(sum(probs,2)-1)>1e-12) || any(probs(:)<0) || any(~isfinite(probs(:)))
    error('Component probabilities are invalid or not normalized.');
end

% Define reliability types from the component reliability parameters, not
% from the 13 structural/parallel-edge groups in the network EdgeList.
cIndex=find(strcmp(componentNames,'C'));
if numel(cIndex)~=1, error('Expected exactly one component named C.'); end
ordinary=setdiff(1:cfg.nComponent,cIndex,'stable');
if numel(ordinary)~=20, error('Expected 20 ordinary components and one component C.'); end
refParam=transitionParameters(ordinary(1),:);
refProb=probs(ordinary(1),:);
if any(max(abs(transitionParameters(ordinary,:)-refParam),[],2)>1e-14) || ...
        any(max(abs(probs(ordinary,:)-refProb),[],2)>1e-14)
    error('The 20 ordinary components do not share identical reliability parameters/probabilities.');
end
if max(abs(transitionParameters(cIndex,:)-refParam))<=1e-14
    error('Component C does not have a distinct reliability-parameter type.');
end
if max(abs(probs(cIndex,:)-refProb))<=1e-14
    error('Component C probability vector unexpectedly matches ordinary components.');
end
signatureType=ones(1,cfg.nComponent); signatureType(cIndex)=2;
signatureInfo.signatureType=signatureType;
signatureInfo.typeNames={'OrdinaryComponents','ComponentC'};
signatureInfo.typeCounts=[numel(ordinary),1];
signatureInfo.typeProbabilities=[refProb;probs(cIndex,:)];
signatureInfo.typeParameters=[refParam;transitionParameters(cIndex,:)];
signatureInfo.componentNames=componentNames;
signatureInfo.nTypes=2;

% Cross-check the component CSV against the retained MATLAB probability workspace.
matFile=fullfile(root,'Input','ProbabilityModel','21Component_ProbabilityModel_Workspace.mat');
if ~exist(matFile,'file'), error('Missing probability-model MAT reference: %s',matFile); end
S=load(matFile,'model','dp');
if ~isfield(S,'model') || ~isfield(S,'dp') || ...
        ~isfield(S.model,'stateProbabilities') || ~isfield(S.dp,'reliability')
    error('MAT workspace lacks model.stateProbabilities or dp.reliability: %s',matFile);
end
matProbs=S.model.stateProbabilities;
if ~isequal(size(matProbs),size(probs)) || max(abs(matProbs(:)-probs(:)))>1e-14
    error('Probability CSV and MAT workspace are inconsistent.');
end
reference=S.dp.reliability;

% Cross-check the weighted Transfer-DP reference result.
rf=fullfile(root,'Input','ProbabilityModel','WeightedTransferDP_ReliabilityReference.csv');
if exist(rf,'file')
    Q=readcell(rf); qh=cellfun(@(x)strtrim(char(string(x))),Q(1,:),'UniformOutput',false);
    qCase=col(qh,'NetworkCase'); qRel=col(qh,'Reliability_d3_100h'); found=false;
    for k=2:size(Q,1)
        if strcmp(strtrim(char(string(Q{k,qCase}))),cfg.networkCase)
            csvReference=num(Q{k,qRel},'Reliability_d3_100h',k-1); found=true; break;
        end
    end
    if ~found || abs(csvReference-reference)>1e-12
        error('Weighted Transfer-DP CSV and MAT workspace are inconsistent.');
    end
end
end

function j=col(headers,name)
j=find(strcmp(headers,name),1);
end

function x=num(v,fieldName,rowID)
if isnumeric(v) && isscalar(v)
    x=double(v);
else
    x=str2double(strtrim(char(string(v))));
end
if ~isscalar(x) || ~isfinite(x)
    error('Invalid numeric value in %s at data row %d.',fieldName,rowID);
end
end

function [probs,reference] = load_21component_probabilities(root,cfg)
%LOAD_21COMPONENT_PROBABILITIES Load and cross-check 100-hour component probabilities.
f = fullfile(root,'Input','ProbabilityModel','ComponentProbabilities_100h.csv');
if ~exist(f,'file'), error('Missing component probability CSV: %s',f); end
C=readcell(f);
if size(C,1)<2, error('Component probability CSV is empty: %s',f); end
h=cellfun(@(x)strtrim(char(string(x))),C(1,:),'UniformOutput',false);
iCase=col(h,'NetworkCase'); iComp=col(h,'ComponentIndex');
iP0=col(h,'P0'); iP1=col(h,'P1'); iP2=col(h,'P2');
if any(cellfun(@isempty,{iCase,iComp,iP0,iP1,iP2}))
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
for k=1:cfg.nComponent
    componentIndex(k)=num(D{k,iComp},'ComponentIndex',k);
    probs(k,:)=[num(D{k,iP0},'P0',k),num(D{k,iP1},'P1',k),num(D{k,iP2},'P2',k)];
end
if any(componentIndex(:)'~=(1:cfg.nComponent))
    error('Component order mismatch in probability CSV.');
end
if any(abs(sum(probs,2)-1)>1e-12) || any(probs(:)<0) || any(~isfinite(probs(:)))
    error('Component probabilities are invalid or not normalized.');
end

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

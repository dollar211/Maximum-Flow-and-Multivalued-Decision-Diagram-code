function [schemes, stats] = mfdd_step1_generate_feasible_flow_schemes_general_network(cfg, demand)
% STEP 1 (GENERAL NETWORK).
% Enumerate all nonnegative integer edge-flow vectors for an arbitrary
% directed network, subject to:
%   (i)  0 <= f_e <= max(cfg.capacity{e});
%   (ii) flow conservation at every intermediate node;
%   (iii) source outflow = sink inflow = demand.
%
% Output:
%   schemes(k,e) is the flow assigned to physical component/edge e.
%   Each row is one feasible integral flow scheme of exactly "demand".
%
% The implementation uses depth-first enumeration with admissible
% residual-balance bounds. It is topology-generic; no parallel-plus-
% bottleneck formula is assumed.
%
% Network fields required:
%   cfg.nNode, cfg.nComponent, cfg.edgeFrom, cfg.edgeTo,
%   cfg.capacity, cfg.sourceNode (optional, default 1),
%   cfg.sinkNode (optional, default cfg.nNode).

if nargin < 2 || ~isscalar(demand) || demand < 0 || demand ~= round(demand)
    error('demand must be a nonnegative integer scalar.');
end
n = cfg.nNode;
m = cfg.nComponent;
source = 1; sink = n;
if isfield(cfg,'sourceNode'), source = cfg.sourceNode; end
if isfield(cfg,'sinkNode'), sink = cfg.sinkNode; end
if source == sink || source < 1 || source > n || sink < 1 || sink > n
    error('Invalid source/sink node indices.');
end
if numel(cfg.edgeFrom) ~= m || numel(cfg.edgeTo) ~= m || numel(cfg.capacity) ~= m
    error('Network edge arrays and capacity cell array must have nComponent entries.');
end

maxCap = cellfun(@max,cfg.capacity(:))';
if any(maxCap < 0 | maxCap ~= round(maxCap))
    error('This integer-flow implementation requires nonnegative integer maximum capacities.');
end
if demand > sum(maxCap(cfg.edgeFrom == source)) || ...
   demand > sum(maxCap(cfg.edgeTo == sink))
    schemes = zeros(0,m);
    stats = struct('nSchemes',0,'recursiveCalls',0,'prunedCalls',0);
    return;
end

% A balance is inflow minus outflow. Target balances for exact s-t flow d.
target = zeros(1,n);
target(source) = -demand;
target(sink) = demand;

% Remaining maximum incoming/outgoing capacity from current edge onward.
remIn = zeros(m+1,n);
remOut = zeros(m+1,n);
for k = m:-1:1
    remIn(k,:) = remIn(k+1,:);
    remOut(k,:) = remOut(k+1,:);
    remIn(k,cfg.edgeTo(k)) = remIn(k,cfg.edgeTo(k)) + maxCap(k);
    remOut(k,cfg.edgeFrom(k)) = remOut(k,cfg.edgeFrom(k)) + maxCap(k);
end

schemes = zeros(0,m);
flow = zeros(1,m);
balance = zeros(1,n);
recursiveCalls = 0;
prunedCalls = 0;

recurse(1,balance);

% Remove any accidental duplicates defensively (normally none).
if ~isempty(schemes)
    schemes = unique(schemes,'rows','stable');
end
stats.nSchemes = size(schemes,1);
stats.recursiveCalls = recursiveCalls;
stats.prunedCalls = prunedCalls;
stats.demand = demand;

    function recurse(k,bal)
        recursiveCalls = recursiveCalls + 1;

        % Residual balance required at each node must be reachable using
        % the still-unassigned incoming/outgoing edge capacities.
        need = target - bal;
        if any(need < -remOut(k,:) - 1e-12) || ...
           any(need >  remIn(k,:) + 1e-12)
            prunedCalls = prunedCalls + 1;
            return;
        end

        if k > m
            if all(bal == target)
                schemes(end+1,:) = flow; %#ok<AGROW>
            end
            return;
        end

        u = cfg.edgeFrom(k);
        v = cfg.edgeTo(k);
        for f = 0:maxCap(k)
            flow(k) = f;
            nextBal = bal;
            nextBal(u) = nextBal(u) - f;
            nextBal(v) = nextBal(v) + f;
            recurse(k+1,nextBal);
        end
        flow(k) = 0;
    end
end

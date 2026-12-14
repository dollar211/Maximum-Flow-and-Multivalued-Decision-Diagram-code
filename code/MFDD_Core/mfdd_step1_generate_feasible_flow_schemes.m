function schemes = mfdd_step1_generate_feasible_flow_schemes(cfg, demand)
% STEP 1. Enumerate bounded integer flow allocations for the generalized
% topology. Each row is [f_1,...,f_m,f_b], sum(f_i)=demand and f_b=demand.
% Component-level MDDs subsequently enforce capacity_i(state)>=f_i.
m = cfg.mParallel;
maxCaps = cellfun(@max, cfg.capacity(1:m));
if demand > max(cfg.capacity{cfg.bottleneckComponent}) || demand > sum(maxCaps)
    schemes = zeros(0,cfg.nComponent); return;
end
allocations = boundedCompositions(demand, maxCaps);
schemes = [allocations, repmat(demand,size(allocations,1),1)];
end

function A = boundedCompositions(total, caps)
% Enumerate all integer vectors x with 0<=x(i)<=caps(i), sum(x)=total.
n = numel(caps);
A = zeros(0,n);
recurse(1,total,zeros(1,n));
    function recurse(pos,remaining,x)
        if pos == n
            if remaining >= 0 && remaining <= caps(pos)
                x(pos) = remaining;
                A(end+1,:) = x; %#ok<AGROW>
            end
            return;
        end
        lo = max(0, remaining - sum(caps(pos+1:end)));
        hi = min(caps(pos), remaining);
        for v = lo:hi
            x(pos) = v;
            recurse(pos+1,remaining-v,x);
        end
    end
end

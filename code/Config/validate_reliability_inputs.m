function validate_reliability_inputs(net, probs)
%VALIDATE_RELIABILITY_INPUTS Validate shared reliability input.
if net.demand~=3, error('This frozen benchmark currently requires d=3.'); end
if size(probs,1)~=net.nComponents || size(probs,2)~=3
    error('stateProbabilities must be nComponents-by-3, ordered [P0 P1 P2].');
end
if any(~isfinite(probs(:))) || any(probs(:)<0) || any(probs(:)>1)
    error('State probabilities must be finite values in [0,1].');
end
if any(abs(sum(probs,2)-1)>1e-12)
    error('Each component probability row must sum to one.');
end
for k=1:net.nComponents
    if ~isequal(net.components(k).capacity,[0 1 2]) && ~isequal(net.components(k).capacity,[0 2 4])
        error('Unexpected capacity levels for component %s.',net.components(k).name);
    end
end
end

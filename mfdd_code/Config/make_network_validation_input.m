function net=make_network_validation_input(cfg)
% Build the minimal common-interface network object for input validation.
net.demand=3;
net.nComponents=cfg.nComponent;
net.components=repmat(struct('name','','capacity',[]),cfg.nComponent,1);
for k=1:cfg.nComponent
    net.components(k).name=cfg.componentNames{k};
    net.components(k).capacity=cfg.capacity{k};
end
end

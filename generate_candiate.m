function [population_output]=generate_candiate(population_size,size_range,rule_weights,parts)
%   GENERATE_CANDIATE: generates a population of candidates for the genetic
%                       algorithm
%   INPUTS: population_size -
%           size_range -
%           rule_chances -
%           part_type_chances -
%   OUTPUTS: population_output -

population_output=struct('types',{},'netlist',{},'bits',{});

% make rule_weights sum to 1
rule_chances = rule_weights/sum(rule_weights);

for ii=1:1:population_size

    for maxIter=1:200

        size_kk=randi([size_range(1),size_range(2)]);
        seed_size=randi([1, size_kk]);

        % pick the type
        types     = randperm(size(parts,1), size_kk);
        for p=1:size_kk
            types(p)=find(rand <= cumsum(parts), 1);
        end

        % setup the seed
        netlist=zeros(size_kk,2);
        chain=[1, 3:seed_size+1, 2];       
        order=randperm(seed_size);         
        for p=1:seed_size
            netlist(order(p),:)=chain([p, p+1]);
        end
        next_node=seed_size+2;

        % grow
        for p=seed_size+1:size_kk
            rule=find(rand <= cumsum(rule_chances), 1);
            old=randi(p-1);                
            if rule==1          
                % series
                netlist(p,:)=[next_node, netlist(old,2)];
                netlist(old,2)=next_node;
                next_node=next_node+1;
            elseif rule==2      
                % parallel
                netlist(p,:)=netlist(old,:);
            else                
                % bridge
                netlist(p,:)=randperm(next_node-1, 2);
            end
        end

        % netlist -> adjacency 
        adj=zeros(size_kk+2);
        for i=1:size_kk
            adj(1,i+2)=any(netlist(i,:)==1);
            adj(2,i+2)=any(netlist(i,:)==2);
            for j=i+1:size_kk
                adj(i+2,j+2)=any(intersect(netlist(i,:),netlist(j,:))>2);
            end
        end
        adj=adj+adj.';

        % unwrap to bits
        bits=[];
        for r=1:size_kk+1
            bits=[bits, adj(r, r+1:end)];
        end

        % checks
        % nothing left unconnected
        gn=get_global_nodes(adj);
        if any(gn==0)
            continue
        end

        % continuity?
        T=node_table(netlist);
        if ~isequal(T, node_table(reshape(gn,2,[]).'))
            continue
        end

        % duplicate?
        dup=false;
        for jj=1:ii-1
            if isequal(types,population_output(jj).types) && ...
                    isequal(T,node_table(population_output(jj).netlist))
                dup=true;
            end
        end
        if dup
            continue
        end

        break   % passed all checks
    end

    population_output(ii).types=types;
    population_output(ii).netlist=netlist;
    population_output(ii).bits=bits;
end
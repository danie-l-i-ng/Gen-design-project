function [population_output]=generate_candiate(population_size,size_range,rule_chances,part_type_chances)

% initialization
maxIter=1e3;
sizes=size_range(1):size_range(2);
size_list=[];

for ii=1:1:population_size

    size_kk=size_list(ii);
    found=false;

    size_kk=randi([size_range(1),size_range(2)]);
    seed_size=randi([1, size_kk]);

    % pick the size




    % lay the seed chain




    % grow



    % convert to adjacency


    % unwrap to bits


    % (1) check: nothing left unconnected


    % (2) check: continuity 


    % (3) check: duplicate



end


end
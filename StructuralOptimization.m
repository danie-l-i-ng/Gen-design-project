classdef StructuralOptimization
    %STRUCTURALOPTIMIZATION structural optimization of a given FEStudy
    % uses genetic algorithm
    properties
        festudy % the FE Study this is based upon
        population % the actual population,
        % each row is an individual, each column is an element
        % individual is a bit-encoded (boolean) row vector where true means
        % element exists, false means element does not exist
        populationSize = 100; % number of individuals in genetic algorithm
        maxDisplacement % displacement constraint
        mutationRate = 0.02; % rate at which bits flip, "genes" in "chromosome" mutate
        eliteFraction = 0.1; % fraction of individials considered "elite" each generation and carried over unmodified
        disconnectPenalty = 10; % penalty for disconnected mesh in individual
        compliancePenalty = 1000; % penalty for having too large displacment in mesh
        boundConditionFailurePenalty = 100; % penalty for failing to enforce boundary condition
        fullWeight % surface area of complete mesh (before evolving)
        maxGenerations = 10000 % number of generations before terminating

        best_individuals
        best_fitness = 0
        gen_time = 0
        
    
    end
    
    methods
        function obj = StructuralOptimization(festudy)
            arguments
                festudy FEStudy
            end
            %STRUCTURALOPTIMIZATION Construct an instance of this class
            obj.festudy = festudy;
            % make the adjacency list for the mesh
            obj.festudy = obj.festudy.createAdjacencyList();
            obj.best_individuals = zeros(1,size(obj.festudy.elems,2));

            obj.fullWeight = calc_weight(obj.festudy.nodes,obj.festudy.elems);
        end

        function obj = solve(obj)
            % actually solve structural optimization problem

            % check if displacement constraint exists
            if isempty(obj.maxDisplacement)
                error("No displacement constraint found")
            end
            % check if FEStudy satisfies constraints when no elements are
            % removed (100% material)
            scenario = 'planestress'; % only deal with planestress for now
            numGP = 3; % seems to be a good amount
            scaling = 1; % obviously don't want to mess up the displaced nodes
            obj.festudy = obj.festudy.solve(scenario, numGP, scaling,0);
            if max(abs(obj.festudy.U)) > obj.maxDisplacement
                error("Displacement constraint impossible to satisfy, full model's displacement is %5.3f but max allowable displacement is %5.3f",max(abs(obj.festudy.U)),obj.maxDisplacement)
            end
            % initialize population
            % its all ones because every individual has 100% weight
            obj.population = ones(obj.populationSize,size(obj.festudy.elems,2));
            % get number of elite and crossover individuals
            n_elite = round(obj.eliteFraction*obj.populationSize);
            n_crossover = obj.populationSize-n_elite;
            % sum of probabilities for ranked roulette parent selection
            roulette_total = sum(sqrt(1:obj.populationSize).^-1);

            % want a map between encoding of individual and fitness, so we
            % don't have to repeatedly analyze festudies
            fitness_cache = containers.Map();

            % loop for each generation
            for gen=1:obj.maxGenerations
                tic
                fitness_vec = zeros(obj.populationSize,1);
                for II=1:obj.populationSize
                    % if the individual has already been computed, return
                    % its key's value
                    if isKey(fitness_cache,mat2str(obj.population(II,:)))
                        fitness_vec(II) = fitness_cache(mat2str(obj.population(II,:)));
                    else
                        fitness_vec(II) = obj.fitness(obj.population(II,:));
                        fitness_cache(mat2str(obj.population(II,:))) = fitness_vec(II);
                    end
                end
                % sort fitness from most fit (lowest fitness score) to
                % least fit (highest fitness score)
                [fitness_sorted,I] = sort(fitness_vec);
                obj.population = obj.population(I,:);
                
                % now implement crossover and mutation
                new_population = zeros(obj.populationSize,size(obj.festudy.elems,2));
                % elite individuals pass through unchanged
                new_population(1:n_elite,:) = obj.population(1:n_elite,:);
                % roulette wheel selection
                for II=1:n_crossover
                    x = rand()*roulette_total;
                    running_total = 0;
                    parentind1 = 1;
                    while true
                        running_total = running_total + sqrt(parentind1)^-1;
                        if x < running_total
                            break
                        else
                            parentind1 = parentind1 + 1;
                        end
                    end
                    % repeat for second parent
                    x = rand()*roulette_total;
                    parentind2 = 1;
                    while true
                        if x < running_total
                            break
                        else
                            running_total = running_total + sqrt(parentind2)^-1;
                            parentind2 = parentind2 + 1;
                        end
                    end
                    % now we have the two parent indices, we do a single
                    % point cross-over at a random index
                    crossover_point = randi(size(obj.population,2));
                    new_individual = [obj.population(parentind1,1:crossover_point), obj.population(parentind2,crossover_point+1:end)];
                    % perform mutations
                    for JJ=1:size(obj.population,2)
                        x = rand();
                        if x<obj.mutationRate
                            if new_individual(JJ)==1
                                new_individual(JJ)=0;
                            else
                                new_individual(JJ)=1;
                            end
                        end
                    end
                    new_population(n_elite+II,:) = new_individual;
                end
                % set population to be new population
                obj.population = new_population;
                obj.gen_time(gen) = toc;
                if mod(gen,5)==0
                    obj.visualize_individual(obj.population(1,:));
                end
                fprintf('Best fitness after %d generations is %5.3f\n',gen,fitness_sorted(1));
                
                obj.best_fitness(gen) = fitness_sorted(1);
                obj.best_individuals(gen,:) = obj.population(1,:);

                
            end

        end

        function f = fitness(obj, individual)
            % evaluate fitness for a single individual
            % individual is a row vector of bools (0 or 1) where 0
            % represents no element present, 1 represents element present
            
            % create a new festudy by modifying original one
            f = 0;
            individual_festudy = obj.festudy.removeElements(individual);
            % if multiple components (disconnected mesh) then just penalize
            % fitness very heavily
            if length(individual_festudy.components) < 1
                f = f + obj.disconnectPenalty*(length(individual_festudy.components)-1)^2;
            else
                % now we have to actually solve the mesh
                % add all the displacement/forcing boundary conditions to
                % get new displacement and force vectors
                num_distloads = length(individual_festudy.DistLoads);
                for II=1:num_distloads
                    this_distload = individual_festudy.DistLoads(II);
                    before = sum(individual_festudy.F);
                    individual_festudy = individual_festudy.addDistLoad(this_distload,0);
                    after = sum(individual_festudy.F);
                    % we want to figure out if the total force on the study
                    % has changed, if it hasnt something went wrong like no
                    % elements along the DistLoad
                    if before - after == 0
                        f = f + obj.boundConditionFailurePenalty;
                    end
    
                end
                num_dispBCs = length(individual_festudy.DispBCs);
                for II=1:num_dispBCs
                    this_dispBCs = individual_festudy.DispBCs(II);
                    before = length(individual_festudy.DOFs);
                    individual_festudy = individual_festudy.addDispBC(this_dispBCs,0);
                    after = length(individual_festudy.DOFs);
                    if before - after == 0
                        f = f + obj.boundConditionFailurePenalty;
                    end
                end
                if f == 0
    
                    scenario = 'planestress'; % only deal with planestress for now
                    numGP = 3; % seems to be a good amount
                    scaling = 1; % obviously don't want to mess up the displaced nodes
                    individual_festudy = individual_festudy.solve(scenario,numGP,scaling,0);
                    % find the maximum displacement of any node
                    maxU = max(abs(individual_festudy.U));
                    if maxU>obj.maxDisplacement
                        f = obj.compliancePenalty*(maxU-obj.maxDisplacement)^2;
                    end
                    w = calc_weight(individual_festudy.nodes,individual_festudy.elems);
                    f = f + w/obj.fullWeight;
                end
            end

        end

        function visualize_individual(obj, individual)
            % visualize individual chromosome
            % this method trusts that the individual can be analyzed
            % properly, i.e. it is connected and boundary conditions can be
            % enforced
            individual_festudy = obj.festudy.removeElements(individual);
            num_distloads = length(individual_festudy.DistLoads);
            for II=1:num_distloads
                this_distload = individual_festudy.DistLoads(II);
                individual_festudy = individual_festudy.addDistLoad(this_distload,0);
            end
            num_dispBCs = length(individual_festudy.DispBCs);
            for II=1:num_dispBCs
                this_dispBCs = individual_festudy.DispBCs(II);
                individual_festudy = individual_festudy.addDispBC(this_dispBCs,0);
            end
            scenario = 'planestress'; % only deal with planestress for now
            numGP = 3; % seems to be a good amount
            scaling = 1; % obviously don't want to mess up the displaced nodes
            individual_festudy = individual_festudy.solve(scenario,numGP,scaling,1,2);
            fprintf("Maximum displacement is %5.3f\n",max(abs(individual_festudy.U)));
            individual_festudy = individual_festudy.stress_plot('von Mises',3);
            figure(3); xlim([-0.0 2.1]); ylim([-0.25 1.1]);
            exportgraphics(gca,'evolution.gif','Append',true);
        end

        function evolution_gif(obj)
            for gen=1:size(obj.best_individuals,1)
                individual_festudy = obj.festudy.removeElements(obj.best_individuals(gen,:));
                num_distloads = length(individual_festudy.DistLoads);
                for II=1:num_distloads
                    this_distload = individual_festudy.DistLoads(II);
                    individual_festudy = individual_festudy.addDistLoad(this_distload,0);
                end
                num_dispBCs = length(individual_festudy.DispBCs);
                for II=1:num_dispBCs
                    this_dispBCs = individual_festudy.DispBCs(II);
                    individual_festudy = individual_festudy.addDispBC(this_dispBCs,0);
                end
                scenario = 'planestress'; % only deal with planestress for now
                numGP = 3; % seems to be a good amount
                scaling = 1; % obviously don't want to mess up the displaced nodes
                individual_festudy = individual_festudy.solve(scenario,numGP,scaling,0,1);
                individual_festudy = individual_festudy.stress_plot('von Mises',3);
                exportgraphics(gca,'evolution.gif','Append',true);
            end
        end
        
        
    end
end


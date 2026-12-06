function run_algorithm(r_list,c_list,l_list,FRF_data,param)
rng(param.random_seed)
%RUN_ALGORITHM High level function that takes designer inputs, runs genetic
%algorithm, and outputs results
%   INPUTS: r_list - 2 x n matrix where first row contains element sizes
%   (in terms of resistance) and second row contains count for each size
%           c_list - 2 x n matrix where first row contains element sizes
%   (in terms of capacitance) and second row contains count for each size
%           l_list - 2 x n matrix where first row contains element sizes
%   (in terms of inductance) and second row contains count for each size
%           FRF data - m x 3 matrix where first column contains frequency
%           (in radians) of data points, second column contains FRF
%           magnitude at each frequency, and third column contains FRF
%           phase (in degrees) at each frequency
%           param - parameters for genetic algorithm

num_population = param.generation.num_population;
size_range = param.generation.size_range;
rule_weights = param.generation.rule_weights;
num_generations = param.optimization.num_generations;
stall_generations = param.optimization.stall_generations;
size_penal = param.optimization.size_penal;

% get property matrix from lists of resistors, capacitors, and inductors
prop_mat = build_property_matrix(r_list,c_list,l_list);

population = generate_candiate(num_population, size_range, rule_weights, prop_mat);

input_node = 1;
ground_node = 2;
v_IN=1;
[best, f_best, history, best_hist] = genetic_algorithm(population, FRF_data, prop_mat, num_generations, stall_generations, 0.01, input_node, ground_node, v_IN, size_penal);

graphics(best, f_best, history, best_hist, prop_mat, FRF_data, param.graphics)

end
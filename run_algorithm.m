function run_algorithm(r_list,c_list,l_list,FRF_data,param)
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

num_population = param.num_population;
size_range = param.size_range;
rule_weights = param.rule_weights;
num_generations = param.num_generations;

% get property matrix from lists of resistors, capacitors, and inductors
prop_mat = build_property_matrix(r_list,c_list,l_list);

population = generate_candiate(num_population, size_range, rule_weights, prop_mat);

input_node = 1;
ground_node = 2;
v_IN=1;
[best, f_best, history, best_hist] = genetic_algorithm(population, FRF_data, prop_mat, num_generations, 0.01, input_node, ground_node, v_IN);

graphics(best, f_best, history, best_hist, prop_mat, FRF_data)

end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
% Jacob Cockerill
% Daniel Ingram
% 
% MEEN 703 Generative Design Project
%
% test_fitness_func.m: This file tests the fitness function over
% known circuits.
%
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

clc;
clear variables;
close all;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Data

% Parameters
R = 1e3; % Ohms
C = 10e-6; % Farad
L = 1e-6; % Henry


input_node = 1;
ground_node = 2;
v_IN=1;
output_element=1;

frequency_vector=logspace(-1, 8, 1000);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Applying a Test Circuit

% circuit_type="Standard";
circuit_type="VeryComplicated";
% circuit_type="RCL_2_Resistors_Parallel";
% circuit_type="RCL_R_C_I_Parallel";

[adj_matrix,prop_matrix]=known_test_circuits(circuit_type,R,C,L);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Evaluator

[FRF_mag, FRF_phase] = eval_circuit(adj_matrix,prop_matrix, output_element,frequency_vector,input_node,ground_node,v_IN);

bode_data=[frequency_vector', FRF_mag, FRF_phase];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Applying a Different Test Circuit

circuit_type_diff="Standard";
%circuit_type_diff="VeryComplicated";
% circuit_type_diff="RCL_2_Resistors_Parallel";
% circuit_type_diff="RCL_R_C_I_Parallel";

[adj_matrix_diff,prop_matrix_diff]=known_test_circuits(circuit_type_diff,R,C,L);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Testing Fitness Function

nn=size(adj_matrix_diff,1);
individual=[];
for rr = 1:nn-1
    individual = [individual, adj_matrix_diff(rr, rr+1:nn)];
end

[f] = fitness(individual,prop_matrix_diff,output_element,bode_data,input_node,ground_node,v_IN)
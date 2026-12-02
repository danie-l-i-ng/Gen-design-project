%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
% Jacob Cockerill
% Daniel Ingram
% 
% MEEN 703 Generative Design Project
%
% test_eval_circuit.m: This file tests the circuit Evaluator over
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

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Results

figure;

subplot(2,1,1);
semilogx(frequency_vector, 20*log10(FRF_mag), 'LineWidth', 1.5);
grid on;
ylabel('Magnitude (dB)');
title('Circuit Frequency Response');

subplot(2,1,2);
semilogx(frequency_vector, (FRF_phase), 'LineWidth', 1.5);
grid on;
xlabel('Angular frequency (rad/s)');
ylabel('Phase (degrees)');


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% generating a population

population_size=100;

size_range=[1 20];

rule_chances=[0.33 0.33 0.34];

part_type_chances=[0.33 0.33 0.34];

[population_output]=generate_candiate(population_size,size_range,rule_chances,part_type_chances)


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






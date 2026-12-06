%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
% Jacob Cockerill
% Daniel Ingram
% 
% MEEN 703 Generative Design Project
%
% TOP LEVEL MAIN SCRIPT
%
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


clc;
clear variables;
close all;

% THE DESIGNER PROVIDES THREE INPUTS TO THE ALGORITHM: A LIST OF ELEMENTS
% AVAILABLE TO THE DESIGNER FOR THE CIRCUITS TO USE, A LIST OF FREQUENCY
% RESPONSE DATA THAT SHOULD RESULT FROM THE CIRCUIT, AND THE DOMAIN OF
% INTEREST (ELECTRICAL, LINEAR MECHANICAL, etc.) 



r_list = [10 100 220 330 1e3 2e3 5e3 10e3 100e3 1e6;
          3  3   3   3   3   3   3   3    3     3];
c_list = [100e-6 10e-6  22e-9 104e-9;
          2      2      2     2];
l_list = [1e-6 3.3e-6 6.8e-6 15e-6 33e-6 100e-6 220e-6 470e-6 1e-3 3.3e-3;
          1    1      1      1     1     1      1      1      1    1];

FRF_data = readmatrix("t09_noisy_measurement.csv");

param.random_seed = 43;
param.generation.num_population = 100;
param.generation.size_range = [1 20];
param.generation.rule_weights = [1 1 1];

param.optimization.num_generations = 100;
param.optimization.stall_generations = 40;
param.optimization.size_penal = 2;

param.graphics.create_convergence_plot = true;
param.graphics.create_frf_comparison_plot = true;
param.graphics.create_schematic = true;
param.graphics.create_evolution_gif = false;


run_algorithm(r_list,c_list,l_list,FRF_data,param)

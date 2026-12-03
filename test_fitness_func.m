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

[adj_matrix,prop_matrix, parts]=known_test_circuits(circuit_type);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Evaluator

[FRF_mag, FRF_phase] = eval_circuit(adj_matrix,prop_matrix, output_element,frequency_vector,input_node,ground_node,v_IN);

bode_data=[frequency_vector', FRF_mag, FRF_phase];

% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% % Applying a Different Test Circuit
% 
% circuit_type_diff="Standard";
% %circuit_type_diff="VeryComplicated";
% % circuit_type_diff="RCL_2_Resistors_Parallel";
% % circuit_type_diff="RCL_R_C_I_Parallel";
% 
% [adj_matrix_diff,prop_matrix_diff]=known_test_circuits(circuit_type_diff,R,C,L);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Testing Fitness Function

% nn=size(adj_matrix_diff,1);
% individual=[];
% for rr = 1:nn-1
%     individual = [individual, adj_matrix_diff(rr, rr+1:nn)];
% end
% 
% [f] = fitness(individual,prop_matrix_diff,output_element,bode_data,input_node,ground_node,v_IN)

population = generate_candiate(100, [1 20], [0.33 0.33 0.34], parts);

[best, f_best, history, best_hist] = genetic_algorithm(population, bode_data, parts, 100, 0.01, input_node, ground_node, v_IN);

figure; semilogy(history); xlabel('generation'); ylabel('best f'); grid on; set(gcf,'color','w');


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%

%% best circuit vs target
% decode best.bits into its adjacency matrix
nb = numel(best.bits);  n = (1 + sqrt(1 + 8*nb)) / 2;
adj = zeros(n);  k = 0;
for r = 1:n-1
    adj(r, r+1:n) = best.bits(k+1 : k+n-r);
    k = k + n - r;
end
adj = adj + adj.';

prop = parts(best.types, :);          % the bin parts the best circuit uses
[mag_best, phase_best] = eval_circuit(adj, prop, 1, frequency_vector, input_node, ground_node, v_IN);

figure;
subplot(2,1,1);
semilogx(frequency_vector, 20*log10(FRF_mag), frequency_vector, 20*log10(mag_best), '--');
set(gcf,'color','w');
ylabel('Magnitude (dB)'); legend('target', 'GA best'); grid on;
subplot(2,1,2);
semilogx(frequency_vector, FRF_phase, frequency_vector, phase_best, '--');
ylabel('Phase (deg)'); xlabel('\omega (rad/s)'); grid on; set(gcf,'color','w');

%% schematics
gn = get_global_nodes(adj);
draw_schematic(reshape(gn, 2, []).', prop, sprintf('GA best, f = %.3g', f_best));

gn_t = get_global_nodes(adj_matrix);
draw_schematic(reshape(gn_t, 2, []).', prop_matrix, 'Target');

% %% gifs: best circuit + its bode plot each generation
% fig   = figure('Color', 'w');                       % schematic
% fig_b = figure('Color', 'w');                       % bode
% mag_t   = 20*log10(FRF_mag);
% mag_lim = [min(mag_t) - 20, max(mag_t) + 20];       % fixed axes so frames don't jump
% ph_lim  = [min(FRF_phase) - 30, max(FRF_phase) + 30];
% 
% for g = 1:numel(best_hist)
%     % decode bits (don't use .netlist, crossover doesn't update it)
%     b = best_hist(g).bits;
%     n = (1 + sqrt(1 + 8*numel(b))) / 2;
%     A = zeros(n); A(tril(true(n), -1)) = b; adj_g = A + A.';
%     prop_g = parts(best_hist(g).types, :);
%     gtitle = sprintf('Generation %d,  f = %.3g', g, history(g));
% 
%     % schematic frame
%     gn = get_global_nodes(adj_g);
%     draw_schematic(reshape(gn, 2, []).', prop_g, gtitle, fig);
%     drawnow
%     add_frame(fig, 'ga_evolution.gif', g == 1);
% 
%     % bode frame
%     [mag_g, phase_g] = eval_circuit(adj_g, prop_g, 1, frequency_vector, input_node, ground_node, v_IN);
%     figure(fig_b); clf;
%     subplot(2,1,1);
%     semilogx(frequency_vector, mag_t, 'k', frequency_vector, 20*log10(mag_g), 'r--', 'LineWidth', 1.5); set(gcf,'color','w');
%     ylim(mag_lim); ylabel('Magnitude (dB)'); grid on;
%     legend('target', 'GA best', 'Location', 'southwest');
%     title(gtitle);
%     subplot(2,1,2);
%     semilogx(frequency_vector, FRF_phase, 'k', frequency_vector, phase_g, 'r--', 'LineWidth', 1.5); set(gcf,'color','w');
%     ylim(ph_lim); ylabel('Phase (deg)'); xlabel('\omega (rad/s)'); grid on;
%     drawnow
%     add_frame(fig_b, 'ga_bode.gif', g == 1);
% end

%% gifs: best circuit + its bode plot each generation (2 separate gifs)
fig   = figure('Color', 'w');                       % schematic
fig_b = figure('Color', 'w');                       % bode
mag_t   = 20*log10(FRF_mag);
mag_lim = [min(mag_t) - 20, max(mag_t) + 20];       % fixed axes so frames don't jump
ph_lim  = [min(FRF_phase) - 30, max(FRF_phase) + 30];

for g = 1:numel(best_hist)
    % decode bits (don't use .netlist, crossover doesn't update it)
    b = best_hist(g).bits;
    n = (1 + sqrt(1 + 8*numel(b))) / 2;
    A = zeros(n); A(tril(true(n), -1)) = b; adj_g = A + A.';
    prop_g = parts(best_hist(g).types, :);
    gn = get_global_nodes(adj_g);
    gtitle = sprintf('Generation %d,  f = %.3g', g, history(g));

    % schematic frame
    clf(fig);
    ax_s = axes('Parent', fig);
    draw_schematic(reshape(gn, 2, []).', prop_g, gtitle, ax_s);
    drawnow
    add_frame(fig, 'ga_evolution.gif', g == 1);

    % bode frame
    [mag_g, phase_g] = eval_circuit(adj_g, prop_g, 1, frequency_vector, input_node, ground_node, v_IN);
    figure(fig_b); clf;
    subplot(2,1,1);
    semilogx(frequency_vector, mag_t, 'k', frequency_vector, 20*log10(mag_g), 'r--', 'LineWidth', 1.5);
    ylim(mag_lim); ylabel('Magnitude (dB)'); grid on;
    legend('target', 'GA best', 'Location', 'southwest');
    title(gtitle);
    subplot(2,1,2);
    semilogx(frequency_vector, FRF_phase, 'k', frequency_vector, phase_g, 'r--', 'LineWidth', 1.5);
    ylim(ph_lim); ylabel('Phase (deg)'); xlabel('\omega (rad/s)'); grid on;
    drawnow
    add_frame(fig_b, 'ga_bode.gif', g == 1);
end













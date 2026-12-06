function graphics(best, f_best, history, best_hist, prop_mat, FRF_data, param)
%GRAPHICS receives outputs from genetic algorithm and produces graphics for
%designer
%   Detailed explanation goes here

%% The code below was created with the help of Generative A.I.

% best circuit vs target
% decode best.bits into its adjacency matrix
if param.create_convergence_plot
    figure; semilogy(history); xlabel('generation'); ylabel('best f'); grid on; set(gcf,'color','w');
end 

nb = numel(best.bits);  n = (1 + sqrt(1 + 8*nb)) / 2;
adj = zeros(n);  k = 0;
for r = 1:n-1
    adj(r, r+1:n) = best.bits(k+1 : k+n-r);
    k = k + n - r;
end
adj = adj + adj.';

prop = prop_mat(best.types, :);          % the bin parts the best circuit uses
input_node = 1;
ground_node = 2;
v_IN=1;
[mag_best, phase_best] = eval_circuit(adj, prop, 1, FRF_data(:,1), input_node, ground_node, v_IN);

if param.create_frf_comparison_plot
    figure;
    subplot(2,1,1);
    semilogx(FRF_data(:,1), 20*log10(FRF_data(:,2)), 'b.', FRF_data(:,1), 20*log10(mag_best), 'r--');
    set(gcf,'color','w');
    ylabel('Magnitude (dB)'); legend('target', 'GA best'); grid on;
    subplot(2,1,2);
    semilogx(FRF_data(:,1), FRF_data(:,3), 'b.', FRF_data(:,1), phase_best, 'r--');
    ylabel('Phase (deg)'); xlabel('\omega (rad/s)'); grid on; set(gcf,'color','w');
end

% schematics
if param.create_schematic
    gn = get_global_nodes(adj);
    draw_schematic(reshape(gn, 2, []).', prop, sprintf('GA best, f = %.3g', f_best));
end

if param.create_evolution_gif
    % gifs: best circuit + its bode plot each generation (2 separate gifs)
    fig   = figure('Color', 'w');                       % schematic
    fig_b = figure('Color', 'w');                       % bode
    mag_t   = 20*log10(FRF_data(:,2));
    mag_lim = [min(mag_t) - 20, max(mag_t) + 20];       % fixed axes so frames don't jump
    ph_lim  = [min(FRF_data(:,3)) - 30, max(FRF_data(:,3)) + 30];
    for g = 1:numel(best_hist)
        % decode bits (don't use .netlist, crossover doesn't update it)
        b = best_hist(g).bits;
        n = (1 + sqrt(1 + 8*numel(b))) / 2;
        A = zeros(n); A(tril(true(n), -1)) = b; adj_g = A + A.';
        prop_g = prop_mat(best_hist(g).types, :);
        gn = get_global_nodes(adj_g);
        gtitle = sprintf('Generation %d,  f = %.3g', g, history(g));
    
        % schematic frame
        clf(fig);
        ax_s = axes('Parent', fig);
        draw_schematic(reshape(gn, 2, []).', prop_g, gtitle, ax_s);
        drawnow
        add_frame(fig, 'ga_evolution.gif', g == 1);
    
        % bode frame
        [mag_g, phase_g] = eval_circuit(adj_g, prop_g, 1, FRF_data(:,1), input_node, ground_node, v_IN);
        figure(fig_b); clf;
        subplot(2,1,1);
        semilogx(FRF_data(:,1), mag_t, 'k', FRF_data(:,1), 20*log10(mag_g), 'r--', 'LineWidth', 1.5);
        ylim(mag_lim); ylabel('Magnitude (dB)'); grid on;
        legend('target', 'GA best', 'Location', 'southwest');
        title(gtitle);
        subplot(2,1,2);
        semilogx(FRF_data(:,1), FRF_data(:,3), 'k', FRF_data(:,1), phase_g, 'r--', 'LineWidth', 1.5);
        ylim(ph_lim); ylabel('Phase (deg)'); xlabel('\omega (rad/s)'); grid on;
        drawnow
        add_frame(fig_b, 'ga_bode.gif', g == 1);
    end
end

% % draw the target, the GA best and the initial population in any domain
% system_type = "bondgraph";   % "electrical", "translational", "rotational", "fluid" or "bondgraph"
% 
% gn_t = get_global_nodes(adj_matrix);
% draw_system(reshape(gn_t, 2, []).', prop_matrix, 'Target', system_type);
% 
% gn_b = get_global_nodes(adj);
% draw_system(reshape(gn_b, 2, []).', prop, sprintf('GA best, f = %.3g', f_best), system_type);

end
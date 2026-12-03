function [adj_matrix,prop_matrix]=known_test_circuits(circuit_type,R,C,L)
% KNOWN_TEST_CIRCUITS gives a test circuit
%   INPUTS: circuit_type - a string defining the desired test circuit
%           R - resistors input
%           C - capacitor input
%           L - inductor input
%   OUTPUTS: top_mat - Adjacency matrix containing topology of circuit
%           prop_mat - Matrix containing properties of each element

% Standard RCL circuit

R_list = [10 100 220 330 1e3 2e3 5e3 10e3 100e3 1e6;
          3  3   3   3   3   3   3   3    3     3];
C_list = [100e-6 10e-6  22e-9 104e-9;
          2      2      2     2];
L_list = [1e-6 3.3e-6 6.8e-6 15e-6 33e-6 100e-6 220e-6 470e-6 1e-3 3.3e-3;
          1    1      1      1     1     1      1      1      1    1];

% build prop_matrix
prop_matrix = [];
for i=1:size(R_list,2)
    for j=1:R_list(2,i)
        prop_matrix = [prop_matrix; R_list(1,i) 0 0];
    end
end

parts = [];
for i = 1:size(R_list,2)
    for j = 1:R_list(2,i)
        parts = [parts; R_list(1,i) 0 0];
    end
end

for i=1:size(C_list,2)
    for j=1:C_list(2,i)
        prop_matrix = [prop_matrix; 0 C_list(1,i) 0];
    end
end
for i=1:size(L_list,2)
    for j=1:L_list(2,i)
        prop_matrix = [prop_matrix; 0 0 L_list(1,i)];
    end
end
disp(prop_matrix)

if circuit_type == "Standard"

    adj_matrix = [0 0 1 0 0;
        0 0 0 0 1;
        1 0 0 1 0;
        0 0 1 0 1;
        0 1 0 1 0];

    % Very Large & Complicated Circuit
elseif circuit_type == "VeryComplicated"

    adj_matrix=zeros(12,12);

    adj_matrix(1,1:12)=[0 0 0 1 0 1 0 0 1 0 0 1];
    adj_matrix(2,1:12)=[0 0 1 0 0 0 0 0 0 0 0 0];
    adj_matrix(3,3:12)=[0 1 1 0 0 0 0 0 0 0];
    adj_matrix(4,4:12)=[0 1 0 0 0 0 0 0 0];
    adj_matrix(5,5:12)=[0 1 1 1 0 0 0 0];
    adj_matrix(6,6:12)=[0 1 1 0 0 0 0];
    adj_matrix(7,7:12)=[0 1 0 1 1 0];
    adj_matrix(8,8:12)=[0 0 1 1 0];
    adj_matrix(9,9:12)=[0 1 0 0];
    adj_matrix(10,10:12)=[0 1 0];
    adj_matrix(11,11:12)=[0 1];
    adj_matrix(12,12)=0;

    adj_matrix=adj_matrix+transpose(adj_matrix);

    % Standard RCL circuit with 2 Resistors in Parallel
elseif circuit_type == "RCL_2_Resistors_Parallel"

    adj_matrix = [0 0 0 0 0 1;
        0 0 1 0 0 0;
        0 1 0 1 1 0;
        0 0 1 0 1 1;
        0 0 1 1 0 1;
        1 0 0 1 1 0];

    % RCL Circuit with resistor, capacitor, and inductor in parallel

elseif circuit_type == "RCL_R_C_I_Parallel"

    adj_matrix=[0 0 0 0 0 0 1; 
        0 0 1 1 1 0 0;
        0 1 0 1 1 1 0;
        0 1 1 0 1 1 0;
        0 1 1 1 0 1 0; 
        0 0 1 1 1 0 1; 
        1 0 0 0 0 1 0];
end

end

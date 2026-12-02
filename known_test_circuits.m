function [adj_matrix,prop_matrix]=known_test_circuits(circuit_type,R,C,L)
% KNOWN_TEST_CIRCUITS gives a test circuit
%   INPUTS: circuit_type - a string defining the desired test circuit
%           R - resistors input
%           C - capacitor input
%           L - inductor input
%   OUTPUTS: top_mat - Adjacency matrix containing topology of circuit
%           prop_mat - Matrix containing properties of each element

% Standard RCL circuit
if circuit_type == "Standard"

    adj_matrix = [0 0 1 0 0;
        0 0 0 0 1;
        1 0 0 1 0;
        0 0 1 0 1;
        0 1 0 1 0];

    prop_matrix = [R 0 0;
        0 C 0;
        0 0 L];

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

    prop_matrix=[0 0 L;
        0 C 0;
        R 0 0;
        R 0 0;
        0 0 L;
        0 C 0;
        R 0 0;
        0 C 0;
        0 0 L;
        R 0 0];

    % Standard RCL circuit with 2 Resistors in Parallel
elseif circuit_type == "RCL_2_Resistors_Parallel"

    adj_matrix = [0 0 0 0 0 1;
        0 0 1 0 0 0;
        0 1 0 1 1 0;
        0 0 1 0 1 1;
        0 0 1 1 0 1;
        1 0 0 1 1 0];

    prop_matrix = [0 C 0;
        R 0 0;
        R 0 0;
        0 0 L];

    % RCL Circuit with resistor, capacitor, and inductor in parallel

elseif circuit_type == "RCL_R_C_I_Parallel"

    adj_matrix=[0 0 0 0 0 0 1; 
        0 0 1 1 1 0 0;
        0 1 0 1 1 1 0;
        0 1 1 0 1 1 0;
        0 1 1 1 0 1 0; 
        0 0 1 1 1 0 1; 
        1 0 0 0 0 1 0];

    prop_matrix=[0 C 0; 
        R 0 0; 
        0 0 L; 
        R 0 0; 
        0 0 L];
end

end

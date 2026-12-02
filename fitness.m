function [f] = fitness(individual,prop_matrix,output_element,bode_data,input_node,ground_node,v_IN)
%FITNESS Computes fitness of a candidate circuit design
%   INPUTS: individual - "unwrapped" binary string containing connections
%                       between elements
%           prop_matrix - Matrix containing properties of each element
%           output_element - Element whose voltage is the ouput of the FRF
%           bode_data - Nx3 where column 1 is frequency and column 2 is
%           desired magnitude and column 3 is desired phase





%   OUTPUTS: f - fitness of indidivual, SSE between circuit FRF and data

% data imports
frequency_vector=bode_data(:,1);
FRF_mag=bode_data(:,2);
FRF_phase=bode_data(:,3);

% reconstructing the individual from the binary string

% nn=size(prop_matrix, 1)+2;   % 3 parts + input + ground = 5

nbits = numel(individual);
nn = (1 + sqrt(1 + 8*nbits)) / 2;   % 10 bits -> 5, 66 bits -> 12


top_mat=zeros(nn);
kk=0;
for rr=1:nn-1
    distance=nn-rr;
    top_mat(rr, rr+1:nn)=individual(kk+1 : kk+distance);
    kk=kk+distance;
end
top_mat=top_mat+top_mat.';

% checks



% evaluating the circuit

[FRF_mag_constructed, FRF_phase_constructed] = eval_circuit(top_mat, prop_matrix, output_element,frequency_vector,input_node,ground_node,v_IN)

% Sum of Squared Error
SEE_FRF_mag=sum((FRF_mag_constructed-FRF_mag).^2);
SEE_FRF_phase=sum((FRF_phase_constructed-FRF_phase).^2);

% fitness output
f=sqrt(SEE_FRF_mag^2+SEE_FRF_phase^2);

end
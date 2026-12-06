function [f] = fitness(individual,prop_matrix,output_element,bode_data,input_node,ground_node,v_IN, size_penal)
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

nbits=numel(individual);
nn=(1+sqrt(1+8*nbits))/2;

top_mat=zeros(nn);
kk=0;
for rr=1:nn-1
    distance=nn-rr;
    top_mat(rr, rr+1:nn)=individual(kk+1 : kk+distance);
    kk=kk+distance;
end
top_mat=top_mat+top_mat.';

num_elements = get_num_elements(top_mat);

% evaluating the circuit
[FRF_mag_constructed, FRF_phase_constructed] = eval_circuit(top_mat, prop_matrix, output_element,frequency_vector,input_node,ground_node,v_IN);

% magnitude error in dB
mag_err=20*log10(FRF_mag_constructed(:))-20*log10(FRF_mag(:));

% phase error wrapped to -180..180 degrees
phase_err=mod(FRF_phase_constructed(:)-FRF_phase(:)+180,360)-180;

% Sum of Squared Error
SSE_FRF_mag=sum(mag_err.^2);
SSE_FRF_phase=sum(phase_err.^2);

% fitness output
f=SSE_FRF_mag/20^2+SSE_FRF_phase/90^2;

% penalize number of elements
f = f + size_penal*num_elements;

if ~isfinite(f)
    f=1e10;   % penalty for circuits that couldn't be simulated
end

end
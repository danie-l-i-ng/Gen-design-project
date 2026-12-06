function [prop_mat] = build_property_matrix(r_list,c_list,l_list)
%BUILD_PROPERTY_MATRIX.M takes list of elements provided by designer and
%assembles matrix of element properties used by the algorithm
%   INPUTS: r_list - 2 x n matrix where first row contains element sizes
%   (in terms of resistance) and second row contains count for each size
%           c_list - 2 x n matrix where first row contains element sizes
%   (in terms of capacitance) and second row contains count for each size
%           l_list - 2 x n matrix where first row contains element sizes
%   (in terms of inductance) and second row contains count for each size
%   OUTPUTS: prop_mat - n x 3 matrix where each row is the property values
%   for a single element

prop_mat = [];
for i = 1:size(r_list,2)
    for j = 1:r_list(2,i)
        prop_mat = [prop_mat; r_list(1,i) 0 0];
    end
end
for i = 1:size(c_list,2)
    for j = 1:c_list(2,i)
        prop_mat = [prop_mat; 0 c_list(1,i) 0];
    end
end
for i = 1:size(l_list,2)
    for j = 1:l_list(2,i)
        prop_mat = [prop_mat; 0 0 l_list(1,i)];
    end
end

end
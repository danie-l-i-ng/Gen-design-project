function [num_elements] = get_num_elements(top_mat)
%GET_NUM_ELEMENTS get number of elements used in circuit defined by top_mat
%   Detailed explanation goes here
num_elements = 0;
for i=3:size(top_mat,1)
    if sum(top_mat(i,:))>0
        num_elements = num_elements + 1;
    end
end
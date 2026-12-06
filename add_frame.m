function add_frame(fig, gif_name, first)


%% The function was created with the help of Generative A.I.

% grab the figure and add it to the gif (first frame starts a new file)
[img, map] = rgb2ind(frame2im(getframe(fig)), 256);
if first
    imwrite(img, map, gif_name, 'gif', 'LoopCount', Inf, 'DelayTime', 0.3);
else
    imwrite(img, map, gif_name, 'gif', 'WriteMode', 'append', 'DelayTime', 0.3);
end
end
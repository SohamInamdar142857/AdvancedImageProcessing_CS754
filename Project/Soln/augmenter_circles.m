% Define parameters
radius = 40; % Radius of each circle
distance = 200; % Distance between centers of adjacent circles

% Calculate image size
image_size = [10*radius + 3*distance, 10*radius + 3*distance]; % Size of the image

% Create a blank image matrix
image = zeros(image_size);

% Calculate the margin from the edges
margin_x = (image_size(2) - 3*radius - 2*distance) / 2;
margin_y = (image_size(1) - 3*radius - 2*distance) / 2;

% Define circle centers
centers = zeros(4, 4, 2); % 4x4 grid of circle centers
for i = 1:4
    for j = 1:4
        centers(i, j, :) = [margin_x + (i-1)*(distance+2*radius) + radius, margin_y + (j-1)*(distance+2*radius) + radius];
    end
end

% Draw circles
for i = 1:4
    for j = 1:4
        center_x = centers(i, j, 1);
        center_y = centers(i, j, 2);
        [x, y] = meshgrid(1:image_size(2), 1:image_size(1));
        circle = ((x - center_x).^2 + (y - center_y).^2) <= radius^2;
        image(circle) = 1;
    end
end

% Display the image
imshow(image);
title('4x4 Grid of Circles');

function J = MedianFilter(I, N)

I = im2double(I);

[rows, cols] = size(I);

p = floor(N / 2);

% Symmetric padding
P = padarray(I, [p p], 'symmetric');

J = zeros(rows, cols);

for r = 1:rows
    for c = 1:cols

        % Extract neighborhood
        window = P(r:r+N-1, c:c+N-1);

        % Sort pixel values
        values = sort(window(:));

        % Find the median manually
        J(r,c) = values((N*N+1)/2);

    end
end
end
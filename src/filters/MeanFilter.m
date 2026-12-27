function J = MeanFilter(I, N)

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

        % Calculate average manually
        J(r,c) = sum(window(:)) / (N*N);

    end
end
end
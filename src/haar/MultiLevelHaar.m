function C = MultiLevelHaar(I, levels)

C = double(I);

[rows, cols] = size(C);

assert(mod(rows, 2^levels) == 0 && ...
    mod(cols, 2^levels) == 0, ...
    'Invalid image dimensions.');

for L = 1:levels

    C(1:rows, 1:cols) = ...
        HaarTransform(C(1:rows, 1:cols));

    rows = rows / 2;
    cols = cols / 2;

end
end
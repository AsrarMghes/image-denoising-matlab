function I = InverseMultiLevelHaar(C, levels)

I = double(C);

[rows, cols] = size(C);

for L = levels:-1:1

    % Current reconstruction region
    r = rows / 2^(L-1);
    c = cols / 2^(L-1);

    % Reconstruct the current region
    I(1:r, 1:c) = ...
        InverseHaarTransform(I(1:r, 1:c));

end
end
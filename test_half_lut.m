
clear;
clc;
close all;

%% 1. Generate the original LUT
fs = 1e9;
fc = 100e6;
M = 16;
N = 8;

[LUT, k, levels] = gen_lut(fs, fc, M, N);

%% 2. Store only the upper half
half_LUT = LUT(1:N/2, :, :);

fprintf('\nHALF-LUT IMPLEMENTATION\n');
fprintf('-----------------------\n');

fprintf('Full LUT entries = %d\n', N*N);
fprintf('Half LUT entries = %d\n', numel(half_LUT)/M);

fprintf('Full LUT storage = %d bits\n', N*N*M);
fprintf('Half LUT storage = %d bits\n', numel(half_LUT));

%% 3. Reconstruct and verify all entries
reconstructed_LUT = zeros(N,N,M);

for I_code = 0:N-1
    for Q_code = 0:N-1

        if I_code < N/2

            % Upper half: direct lookup
            sequence = squeeze( ...
                half_LUT(I_code+1,Q_code+1,:));

        else

            % Lower half: invert address
            mirror_I = N-1-I_code;
            mirror_Q = N-1-Q_code;

            sequence = squeeze( ...
                half_LUT(mirror_I+1,mirror_Q+1,:));

            % Invert output bits (+1 becomes -1)
            sequence = -sequence;

        end

        reconstructed_LUT(I_code+1,Q_code+1,:) = sequence;

    end
end

%% 4. Compare reconstructed LUT with original LUT
if isequal(reconstructed_LUT,LUT)
    disp('SUCCESS: All LUT entries reconstructed correctly!');
else
    disp('ERROR: LUT reconstruction mismatch!');
end

%% 5. Calculate memory saving
saving = (1-numel(half_LUT)/numel(LUT))*100;

fprintf('Memory reduction = %.1f%%\n',saving);

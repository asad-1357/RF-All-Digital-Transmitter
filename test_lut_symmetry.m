
clear;
clc;
close all;

%% Generate the original full LUT
fs = 1e9;
fc = 100e6;
M = 16;
N = 8;

[LUT, k, levels] = gen_lut(fs, fc, M, N);

%% Check inverse symmetry
pass_count = 0;
fail_count = 0;

for I_code = 4:7
    for Q_code = 0:7

        % Original lower-half entry
        lower_sequence = squeeze( ...
            LUT(I_code+1, Q_code+1, :));

        % Corresponding upper-half entry
        mirror_I = 7 - I_code;
        mirror_Q = 7 - Q_code;

        upper_sequence = squeeze( ...
            LUT(mirror_I+1, mirror_Q+1, :));

        % Expected lower sequence is inverted upper sequence
        expected_sequence = -upper_sequence;

        if isequal(lower_sequence, expected_sequence)
            pass_count = pass_count + 1;
        else
            fail_count = fail_count + 1;
            fprintf('Mismatch: I=%d, Q=%d\n', ...
                I_code, Q_code);
        end

    end
end

%% Display results
fprintf('\nHALF-LUT SYMMETRY TEST\n');
fprintf('----------------------\n');
fprintf('Passed entries = %d\n', pass_count);
fprintf('Failed entries = %d\n', fail_count);

if fail_count == 0
    disp('Inverse symmetry verified!');
else
    disp('Inverse symmetry needs investigation.');
end

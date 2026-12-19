
clear;
clc;
close all;

%% 1. Parameters
fs = 1e9;
fc = 100e6;
M = 16;
N = 8;

%% 2. Generate full LUT (reference)
[LUT, k, levels] = gen_lut(fs, fc, M, N);

%% 3. Store only upper half
half_LUT = LUT(1:N/2, :, :);

%% 4. Define changing I/Q samples
I_codes = [5 2 7 4 1];
Q_codes = [3 6 1 4 2];

num_samples = length(I_codes);

%% 5. Prepare output streams
full_output = [];
half_output = [];

fprintf('\nHALF-LUT READOUT\n');
fprintf('----------------\n');

%% 6. Retrieve sequences
for n = 1:num_samples

    I_code = I_codes(n);
    Q_code = Q_codes(n);

    % Original full LUT address
    address = I_code*N + Q_code;

    % Read from full LUT (reference)
    full_sequence = squeeze( ...
        LUT(I_code+1, Q_code+1, :));

    % Read using Half-LUT
    if I_code < N/2

        % Upper half: direct lookup
        half_sequence = squeeze( ...
            half_LUT(I_code+1, Q_code+1, :));

        method = 'Direct';

    else

        % Lower half: mirror the I/Q address
        mirror_I = N-1-I_code;
        mirror_Q = N-1-Q_code;

        half_sequence = squeeze( ...
            half_LUT(mirror_I+1, mirror_Q+1, :));

        % Invert output sequence
        half_sequence = -half_sequence;

        method = 'Inverted';

    end

    % Append sequences
    full_output = [full_output; full_sequence];
    half_output = [half_output; half_sequence];

    fprintf('I=%d Q=%d Address=%d Binary=%s Method=%s\n', ...
        I_code, Q_code, address, dec2bin(address,6), method);

end

%% 7. Compare both output streams
fprintf('\nOUTPUT VERIFICATION\n');
fprintf('-------------------\n');

fprintf('Full LUT output bits = %d\n', length(full_output));
fprintf('Half LUT output bits = %d\n', length(half_output));

if isequal(full_output, half_output)
    disp('PASS: Full and Half-LUT outputs are identical!');
else
    disp('FAIL: Outputs do not match!');
end

%% 8. Plot Half-LUT output
figure;

stairs(0:length(half_output)-1, half_output, ...
    'LineWidth', 1.2);

grid on;
xlabel('Output Sample Number');
ylabel('DSM Output');
title('Continuous Output Using Half-LUT');

ylim([-1.5 1.5]);
yticks([-1 1]);

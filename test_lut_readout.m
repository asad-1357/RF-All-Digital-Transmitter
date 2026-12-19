
clear;
clc;
close all;

%% 1. Generate LUT
fs = 1e9;
fc = 100e6;
M = 16;
N = 8;

[LUT, k, levels] = gen_lut(fs, fc, M, N);

%% 2. Define changing I/Q input codes
I_codes = [5 2 7 4 1];
Q_codes = [3 6 1 4 2];

num_samples = length(I_codes);

%% 3. Prepare output stream
output_stream = [];

fprintf('\nLUT READOUT RESULTS\n');
fprintf('-------------------\n');

%% 4. Read LUT entries
for n = 1:num_samples

    I_code = I_codes(n);
    Q_code = Q_codes(n);

    % Calculate LUT address
    address = I_code*N + Q_code;

    % Retrieve stored sequence
    sequence = squeeze(LUT(I_code+1, Q_code+1, :));

    % Append sequence to output stream
    output_stream = [output_stream; sequence];

    fprintf('Sample %d: I=%d, Q=%d, Address=%d, Binary=%s\n', ...
        n, I_code, Q_code, address, dec2bin(address,6));

end

%% 5. Display output stream
fprintf('\nTotal output bits = %d\n', length(output_stream));

%% 6. Plot continuous output stream
figure;

stairs(0:length(output_stream)-1, output_stream, ...
    'LineWidth', 1.2);

grid on;
xlabel('Output Sample Number');
ylabel('DSM Output');
title('Continuous Output from LUT Readout');

ylim([-1.5 1.5]);
yticks([-1 1]);

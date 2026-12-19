
clear;
clc;
close all;

% 1. Generate the LUT first
fs = 1e9;
fc = 100e6;
M = 16;
N = 8;

[LUT, k, levels] = gen_lut(fs, fc, M, N);

% 2. Select one I/Q combination
I_code = 5;
Q_code = 3;

% 3. Extract its 16-bit sequence
sequence = squeeze(LUT(I_code+1, Q_code+1, :));

% 4. Plot the stored sequence
figure;
stairs(0:15, sequence, 'LineWidth', 1.5);
grid on;

xlabel('Sample Number');
ylabel('DSM Output');
title('One LUT Entry: I Code 5, Q Code 3');
ylim([-1.5 1.5]);
yticks([-1 1]);

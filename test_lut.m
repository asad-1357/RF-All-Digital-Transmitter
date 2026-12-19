
clear;
clc;
close all;

%% Small configuration
fs = 1e9;
fc = 100e6;
M = 16;
N = 8;

%% Generate LUT
[LUT, k, levels] = gen_lut(fs, fc, M, N);

%% Inspect dimensions
disp('LUT dimensions:');
disp(size(LUT));

%% Inspect one LUT entry
I_code = 5;
Q_code = 3;

address = I_code*N + Q_code;

fprintf('\nI code = %d\n', I_code);
fprintf('Q code = %d\n', Q_code);
fprintf('LUT address = %d\n', address);
fprintf('Binary address = %s\n', dec2bin(address, 6));

disp('Stored 1-bit sequence:');

disp(squeeze(LUT(I_code+1, Q_code+1, :)).');

%% Verify binary output
disp('Unique LUT output values:');
disp(unique(LUT(:)));

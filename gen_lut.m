
function [LUT, k, levels] = gen_lut(fs, fc, M, N)
% GEN_LUT
% Generate a LUT of bandpass DSM output sequences.
%
% LUT dimensions: N x N x M
% LUT(i+1,q+1,:) contains M output samples.
%
% Address convention:
% I_code = MSBs
% Q_code = LSBs

%% Quantization levels
levels = linspace(-1/sqrt(2), 1/sqrt(2), N);

%% Carrier generation
n = 0:M-1;

CW_I = cos(2*pi*(fc/fs)*n);
CW_Q = sin(2*pi*(fc/fs)*n);

%% Allocate LUT
LUT = zeros(N, N, M);

%% DSM coefficient
k = -2*cos(2*pi*fc/fs);

%% Generate every I/Q combination
for i = 0:N-1

    for q = 0:N-1

        Iq = levels(i+1);
        Qq = levels(q+1);

        % Generate one M-sample RF waveform
        SRF = Iq*CW_I + Qq*CW_Q;

        % Repeat three times to reduce initial transient effects
        SRF_repeated = repmat(SRF, 1, 3);

        % Run bandpass DSM
        PRF_repeated = gen_dsm(SRF_repeated, fs, fc);

        % Keep only the final M samples
        PRF = PRF_repeated(end-M+1:end);

        % Store in LUT
        LUT(i+1, q+1, :) = PRF;

    end
end

fprintf('LUT generation complete.\n');
fprintf('I/Q combinations = %d\n', N*N);
fprintf('Bits per entry   = %d\n', M);
fprintf('Total LUT bits   = %d\n', N*N*M);
fprintf('DSM coefficient  = %.6f\n', k);

end

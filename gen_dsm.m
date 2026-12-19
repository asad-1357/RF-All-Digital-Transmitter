
function [y, v, e, k] = gen_dsm(x, fs, fc)
% GEN_DSM
% First-order? No: second-order bandpass error-feedback DSM
% Based on the topology in:
% Pereira et al., IEEE TCAS-I, Vol. 70, No. 8, 2023.
%
% INPUTS:
%   x  - Input signal (row or column vector)
%   fs - Final DSM sampling frequency in Hz
%   fc - Desired carrier / NTF zero frequency in Hz
%
% OUTPUTS:
%   y  - One-bit output (+1 or -1)
%   v  - Quantizer input
%   e  - Quantization error (v - y)
%   k  - DSM filter coefficient
%
% Paper equations:
%   H(z)   = k*z^(-1) + z^(-2)
%   NTF(z) = 1 + k*z^(-1) + z^(-2)
%   k      = -2*cos(2*pi*fc/fs)

% Check input parameters
if fs <= 0
    error('Sampling frequency fs must be positive.');
end

if fc < 0 || fc > fs/2
    error('Carrier frequency must be between 0 and fs/2.');
end

% Convert input into a column vector
x = x(:);

% Calculate bandpass DSM coefficient
f0 = fc / fs;
k = -2*cos(2*pi*f0);

% Allocate memory
L = length(x);

y = zeros(L, 1);
v = zeros(L, 1);
e = zeros(L, 1);

% Initial error states
e1 = 0;  % e[n-1]
e2 = 0;  % e[n-2]

% DSM feedback loop
for n = 1:L

    % Error-feedback filter
    v(n) = x(n) - k*e1 - e2;

    % One-bit quantizer
    if v(n) >= 0
        y(n) = +1;
    else
        y(n) = -1;
    end

    % Quantization error: paper convention
    e(n) = v(n) - y(n);

    % Update error history
    e2 = e1;
    e1 = e(n);

end

end

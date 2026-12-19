
%% MAIN TRANSMITTER SIMULATION
% LUT-Based All-Digital RF Transmitter
% Information payload: HELLO WORLD

clear;
clc;
close all;

%% 1. TRANSMITTER PARAMETERS

fs = 15.72864e9;    % RF sampling frequency
fc = 2.4e9;         % Carrier frequency

M = 64;             % RF samples per symbol
N = 128;            % I/Q quantization levels

fbb = fs/M;

fprintf('TRANSMITTER PARAMETERS\n');
fprintf('----------------------\n');
fprintf('Sampling frequency = %.2f GHz\n', fs/1e9);
fprintf('Carrier frequency  = %.2f MHz\n', fc/1e6);
fprintf('Baseband rate      = %.2f MHz\n', fbb/1e6);
fprintf('N                  = %d\n', N);
fprintf('M                  = %d\n', M);

%% 2. INFORMATION SOURCE: HELLO WORLD

message = 'HELLO WORLD';

% Convert text into 8-bit ASCII binary
asciiValues = uint8(message);

bitMatrix = dec2bin(asciiValues,8).';

bits = bitMatrix(:) - '0';
bits = double(bits);

% 4 bits per 16-QAM symbol
numSymbols = length(bits)/4;

% Group bits into sets of four
symbolBits = reshape(bits,4,[]);

% Gray-coded 16-QAM mapping:
% 00 -> -3
% 01 -> -1
% 11 -> +1
% 10 -> +3

grayLevels = [-3 -1 3 1]/sqrt(10);

I = grayLevels( ...
    2*symbolBits(1,:) + symbolBits(2,:) + 1);

Q = grayLevels( ...
    2*symbolBits(3,:) + symbolBits(4,:) + 1);

% Scale constellation to fit LUT input range
scale = (1/sqrt(2))/(3/sqrt(10));

I = I(:)*scale;
Q = Q(:)*scale;

symbols = I + 1j*Q;

fprintf('\nINFORMATION SOURCE\n');
fprintf('------------------\n');
fprintf('Original message     = %s\n',message);
fprintf('Total information bits = %d\n',length(bits));
fprintf('Total 16-QAM symbols   = %d\n',numSymbols);

%% 3. GENERATE THE LUT

fprintf('\nGenerating LUT...\n');

[LUT,k,levels] = gen_lut(fs,fc,M,N);

fprintf('LUT generation complete.\n');

%% 4. QUANTIZE I AND Q

I_quantized = zeros(numSymbols,1);
Q_quantized = zeros(numSymbols,1);

I_index = zeros(numSymbols,1);
Q_index = zeros(numSymbols,1);

for s = 1:numSymbols

    [~,I_index(s)] = min(abs(levels-I(s)));
    [~,Q_index(s)] = min(abs(levels-Q(s)));

    I_quantized(s) = levels(I_index(s));
    Q_quantized(s) = levels(Q_index(s));

end

quantizedSymbols = I_quantized + 1j*Q_quantized;

fprintf('\nI/Q quantization complete.\n');

%% 5. LUT ADDRESSING AND RF OUTPUT GENERATION

tx = zeros(numSymbols*M,1);

for s = 1:numSymbols

    i_addr = I_index(s);
    q_addr = Q_index(s);

    % Read selected LUT entry
    rf_sequence = squeeze(LUT(i_addr,q_addr,:));

    firstSample = (s-1)*M+1;
    lastSample = s*M;

    tx(firstSample:lastSample) = rf_sequence;

end

fprintf('\nLUT READOUT COMPLETE\n');
fprintf('--------------------\n');
fprintf('Total RF samples = %d\n',length(tx));
fprintf('Output values    = %d and %d\n',min(tx),max(tx));

%% 6. RECEIVER: COHERENT I/Q RECOVERY

n = (0:M-1)';

carrierI = cos(2*pi*(fc/fs)*n);
carrierQ = sin(2*pi*(fc/fs)*n);

A = [carrierI carrierQ];

recoveredSymbols = zeros(numSymbols,1);

for s = 1:numSymbols

    firstSample = (s-1)*M+1;
    lastSample = s*M;

    rf_block = tx(firstSample:lastSample);

    % Least-squares I/Q estimation
    coefficients = A \ rf_block;

    I_recovered = coefficients(1);
    Q_recovered = coefficients(2);

    recoveredSymbols(s) = I_recovered + 1j*Q_recovered;

end

fprintf('\nI/Q recovery complete.\n');

%% 7. 16-QAM DEMAPPING

% Sorted amplitude levels for nearest-level detection
constellationLevels = [-3 -1 1 3]/sqrt(10)*scale;

% Corresponding Gray-coded bit pairs
grayBits = [0 0;
            0 1;
            1 1;
            1 0];

% Ensure column vector
recoveredSymbols = recoveredSymbols(:);

% Detect nearest I and Q levels
[~,I_dec_idx] = min( ...
    abs(real(recoveredSymbols)-constellationLevels),[],2);

[~,Q_dec_idx] = min( ...
    abs(imag(recoveredSymbols)-constellationLevels),[],2);

% Recover four bits per symbol
decodedBitMatrix = zeros(4,numSymbols);

decodedBitMatrix(1:2,:) = grayBits(I_dec_idx,:).';
decodedBitMatrix(3:4,:) = grayBits(Q_dec_idx,:).';

% Convert symbol bits back into serial bit stream
decodedBits = decodedBitMatrix(:);

%% 8. BINARY TO ASCII MESSAGE RECOVERY

% Group recovered bits into 8-bit bytes
decodedBytes = reshape(decodedBits,8,[]).';

% Convert binary bytes to decimal ASCII values
recoveredASCII = bin2dec(char(decodedBytes+'0'));

% Convert ASCII values to text
recoveredMessage = char(recoveredASCII.');

fprintf('\nMESSAGE RECOVERY RESULTS\n');
fprintf('------------------------\n');
fprintf('Original message  : %s\n',message);
fprintf('Recovered message : %s\n',recoveredMessage);

% Compare messages
if isequal(message,recoveredMessage)

    fprintf('\nSUCCESS: MESSAGE RECOVERED CORRECTLY!\n');

else

    fprintf('\nERROR: MESSAGE MISMATCH!\n');

end

%% 9. SYMBOL DECISION ERROR CHECK

% Compare detected bit groups against original bit groups
symbolErrors = sum(any(symbolBits ~= decodedBitMatrix,1));

fprintf('Symbol errors = %d out of %d\n', ...
    symbolErrors,numSymbols);

bitErrors = sum(bits ~= decodedBits);

fprintf('Bit errors    = %d out of %d\n', ...
    bitErrors,length(bits));

%% 10. EVM CALCULATION

symbols = symbols(:);
quantizedSymbols = quantizedSymbols(:);

% EVM against original symbols
gainOriginal = ...
    (recoveredSymbols'*symbols)/ ...
    (recoveredSymbols'*recoveredSymbols);

alignedOriginal = gainOriginal*recoveredSymbols;

errorOriginal = alignedOriginal-symbols;

EVM_original = ...
    sqrt(mean(abs(errorOriginal).^2)/ ...
    mean(abs(symbols).^2))*100;

% EVM against quantized symbols
gainQuantized = ...
    (recoveredSymbols'*quantizedSymbols)/ ...
    (recoveredSymbols'*recoveredSymbols);

alignedQuantized = gainQuantized*recoveredSymbols;

errorQuantized = alignedQuantized-quantizedSymbols;

EVM_quantized = ...
    sqrt(mean(abs(errorQuantized).^2)/ ...
    mean(abs(quantizedSymbols).^2))*100;

fprintf('\nEVM RESULTS\n');
fprintf('-----------\n');
fprintf('Original-symbol EVM  = %.3f %%\n',EVM_original);
fprintf('Quantized-symbol EVM = %.3f %%\n',EVM_quantized);

%% 11. PLOT ORIGINAL AND RECOVERED CONSTELLATIONS

figure;

subplot(1,2,1);

plot(real(symbols),imag(symbols),'bo','MarkerSize',7);
grid on;
axis equal;
xlabel('In-phase (I)');
ylabel('Quadrature (Q)');
title('Original 16-QAM');

subplot(1,2,2);

plot(real(recoveredSymbols),imag(recoveredSymbols),'r.');
grid on;
axis equal;
xlabel('Recovered I');
ylabel('Recovered Q');
title('Recovered 16-QAM');

%% 12. PLOT RF OUTPUT PULSE SEQUENCE

numPlotSamples = min(300,length(tx));

figure;

stairs(0:numPlotSamples-1,tx(1:numPlotSamples), ...
    'LineWidth',1.2);

grid on;
xlabel('Sample number');
ylabel('RF output');
title('One-bit RF pulse sequence');

ylim([-1.5 1.5]);

%% 13. RF OUTPUT SPECTRUM

L = length(tx);

Nfft = 2^nextpow2(max(4096,L));

if L > 1
    window = 0.5-0.5*cos(2*pi*(0:L-1)'/(L-1));
else
    window = 1;
end

windowedSignal = tx.*window;

spectrum = fftshift(fft(windowedSignal,Nfft));

PSD = abs(spectrum).^2/(fs*sum(window.^2));

PSD_dB = 10*log10(PSD+eps);

frequency = (-Nfft/2:Nfft/2-1)'*(fs/Nfft);

figure;

plot(frequency/1e6,PSD_dB,'LineWidth',1);

grid on;
xlabel('Frequency (MHz)');
ylabel('Power spectral density (dB/Hz)');
title('One-bit RF output spectrum');

% Show carrier region around +/- 2.4 GHz
xlim([-4000 4000]);

%% 14. FINAL SUMMARY

fprintf('\nTRANSMITTER SIMULATION SUMMARY\n');
fprintf('------------------------------\n');

fprintf('Information message = %s\n',message);
fprintf('Recovered message   = %s\n',recoveredMessage);
fprintf('Baseband symbols    = %d\n',numSymbols);
fprintf('LUT dimensions      = %d x %d x %d\n',N,N,M);
fprintf('RF output samples   = %d\n',length(tx));
fprintf('DSM coefficient k   = %.6f\n',k);
fprintf('Bit errors          = %d\n',bitErrors);
fprintf('Symbol errors       = %d\n',symbolErrors);
fprintf('Original EVM        = %.3f %%\n',EVM_original);
fprintf('Quantized EVM       = %.3f %%\n',EVM_quantized);

fprintf('\nSimulation completed.\n');

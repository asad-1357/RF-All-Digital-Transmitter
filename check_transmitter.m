
%% TRANSMITTER DIAGNOSTIC REPORT

fprintf('\n========== TRANSMITTER DIAGNOSTICS ==========\n');

%% 1. Check recovered constellation

fprintf('\n1. CONSTELLATION CHECK\n');

fprintf('Original symbol power  = %.6f\n', ...
    mean(abs(symbols).^2));

fprintf('Recovered symbol power = %.6f\n', ...
    mean(abs(recoveredSymbols).^2));

fprintf('Quantized symbol power = %.6f\n', ...
    mean(abs(quantizedSymbols).^2));

%% 2. Check RF pulse output

fprintf('\n2. RF OUTPUT CHECK\n');

fprintf('Total samples = %d\n', length(tx));
fprintf('Minimum value = %.2f\n', min(tx));
fprintf('Maximum value = %.2f\n', max(tx));

fprintf('Number of +1 samples = %d\n', sum(tx == 1));
fprintf('Number of -1 samples = %d\n', sum(tx == -1));

fprintf('Percentage of +1 = %.2f %%\n', ...
    100*sum(tx == 1)/length(tx));

%% 3. Check spectrum around carrier

fprintf('\n3. SPECTRUM CHECK\n');

L = length(tx);

Nfft = 2^nextpow2(max(4096,L));

window = 0.5 - 0.5*cos(2*pi*(0:L-1)'/(L-1));

spectrum = fftshift(fft(tx.*window,Nfft));

PSD = abs(spectrum).^2/(fs*sum(window.^2));

PSD_dB = 10*log10(PSD + eps);

frequency = (-Nfft/2:Nfft/2-1)'*(fs/Nfft);

[~, carrierIndex] = min(abs(frequency-fc));

fprintf('Carrier frequency = %.2f MHz\n', fc/1e6);
fprintf('PSD near carrier  = %.2f dB/Hz\n', ...
    PSD_dB(carrierIndex));

%% 4. Find strongest spectral peak

[peakValue, peakIndex] = max(PSD_dB);

fprintf('Strongest spectral peak = %.2f dB/Hz\n', peakValue);
fprintf('Peak frequency          = %.2f MHz\n', ...
    frequency(peakIndex)/1e6);

%% 5. Check for NaN or Inf

fprintf('\n5. NUMERICAL CHECK\n');

fprintf('NaN in RF output       = %d\n', any(isnan(tx)));
fprintf('Inf in RF output       = %d\n', any(isinf(tx)));

fprintf('NaN in recovered I/Q   = %d\n', ...
    any(isnan(recoveredSymbols)));

fprintf('\n========== DIAGNOSTICS COMPLETE ==========\n');

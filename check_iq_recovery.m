
%% I/Q RECOVERY VALIDATION

fprintf('\nI/Q RECOVERY VALIDATION\n');
fprintf('-----------------------\n');

fprintf('First 10 symbols:\n\n');

fprintf('Symbol | Original I | Original Q | Recovered I | Recovered Q\n');

for s = 1:10

    fprintf('%6d | %10.4f | %10.4f | %11.4f | %11.4f\n', ...
        s, ...
        real(symbols(s)), ...
        imag(symbols(s)), ...
        real(recoveredSymbols(s)), ...
        imag(recoveredSymbols(s)));

end

%% Correlation between original and recovered I/Q

corrI = corrcoef(real(symbols), real(recoveredSymbols));
corrQ = corrcoef(imag(symbols), imag(recoveredSymbols));

fprintf('\nI correlation = %.4f\n', corrI(1,2));
fprintf('Q correlation = %.4f\n', corrQ(1,2));

%% Plot comparison

figure;

subplot(2,1,1);

plot(real(symbols(1:50)), 'bo-');
hold on;
plot(real(recoveredSymbols(1:50)), 'rx-');

grid on;
legend('Original I','Recovered I');
title('In-phase comparison');

subplot(2,1,2);

plot(imag(symbols(1:50)), 'bo-');
hold on;
plot(imag(recoveredSymbols(1:50)), 'rx-');

grid on;
legend('Original Q','Recovered Q');
title('Quadrature comparison');

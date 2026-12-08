function [dspcorrelo, R] = Correlo(signal, NbpointCorrelation)
    signal = signal(:);
    N = length(signal);
    M = NbpointCorrelation;
    assert(M >= 1 && M < N && M == floor(M));
    k = (-M:M)';
    R = zeros(2*M+1, 1);
    for p = 0:M
        valeur = sum(signal(1:N-p) .* signal(1+p:N)) / N;
        R(M+1+p) = valeur;
        R(M+1-p) = valeur;
    end
    w = 0.5 * (1 + cos(pi*k/M));
    % Embed lag zero at index 1 and negative lags modulo N.
    r = accumarray(mod(k,N)+1, R .* w, [N,1]);
    dspcorrelo = real(fftshift(fft(r)));
end

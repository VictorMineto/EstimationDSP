function [biais, variance] = BiaisVar(Nbpoints)
    K = 1000;
    a = [1 1.4 0.981]; b = 1;
    M = 16;
    h = [0.1 0.2 0.4 0.2 0.1];
    nu_max = acos(-a(2)*(1+a(3))/(4*a(3))) / (2*pi);
    nu = (-floor(Nbpoints/2):ceil(Nbpoints/2)-1)' / Nbpoints;
    [~, indice] = min(abs(nu - nu_max));
    DSP_theorique = Gain_Filtre(a, b, Nbpoints);
    valeur_theorique = DSP_theorique(indice);
    estimations = zeros(K, 3);
    Ntrans = 1500;
    for i = 1:K
        bruit = Initbruit(Nbpoints + Ntrans, 1);
        signal = Initsignal(bruit, a, b);
        signal = signal(Ntrans+1:end);
        C = Correlo(signal, M);
        P = Periodo(signal);
        S = Periodolisse(signal, h);
        estimations(i,:) = [C(indice), P(indice), S(indice)];
    end
    biais = mean(estimations, 1) - valeur_theorique;
    variance = var(estimations, 0, 1);
end

function signal = Initsignal(bruit, a, b)
    signal = filter(b, a, bruit);
end

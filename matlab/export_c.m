function export_c(meno, typ, hodnoty)
% Vypíše vektor ako pole v jazyku C, napr. export_c('b', 'float', b)
if strcmp(typ, 'float')
    format = '%.9g';
else
    format = '%d';
end
text = strjoin(compose(format, hodnoty(:)'), ', ');
fprintf('const %s %s[%d] = { %s };\n\n', typ, meno, numel(hodnoty), text);
end

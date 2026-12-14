function mfdd_write_csv(filename, data, headers)
% Write a numeric matrix to CSV without using table/array2table/writetable.
fid = fopen(filename, 'w');
if fid < 0
    error('Could not open output file: %s', filename);
end
cleanup = onCleanup(@() fclose(fid));
for j = 1:numel(headers)
    if j > 1, fprintf(fid, ','); end
    fprintf(fid, '%s', headers{j});
end
fprintf(fid, '\n');
for i = 1:size(data,1)
    for j = 1:size(data,2)
        if j > 1, fprintf(fid, ','); end
        if isnan(data(i,j))
            fprintf(fid, 'NaN');
        else
            fprintf(fid, '%.15g', data(i,j));
        end
    end
    fprintf(fid, '\n');
end
end

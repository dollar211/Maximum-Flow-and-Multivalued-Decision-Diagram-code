function write_results_csv(file,header,rows)
fid=fopen(file,'w');if fid<0,error('Cannot write %s.',file);end
c=onCleanup(@()fclose(fid)); %#ok<NASGU>
for j=1:numel(header),if j>1,fprintf(fid,',');end;fprintf(fid,'%s',header{j});end
fprintf(fid,'\n');
for i=1:size(rows,1)
    for j=1:size(rows,2)
        if j>1,fprintf(fid,',');end
        x=rows{i,j};
        if isnumeric(x),fprintf(fid,'%.16g',x);
        else,fprintf(fid,'%s',char(string(x)));end
    end
    fprintf(fid,'\n');
end
end

function tune_random_forest(input_file, output_file)
% Evaluate random forest leaf sizes and tree counts using out-of-bag errors.
if ~isfolder(output_file), mkdir(output_file); end

fid = fopen(input_file,'r');
data = textscan(fid,'%d %d %d %f %f %f %f %f %f %f %f %f %f', "HeaderLines",0);
fclose(fid);
data_x = cell2mat(data([4:7,9:13]));
data_y = data{8};


for RFNum=1:3
    RFLeaf=[10,50,100,200,500,800];

    for i=1:length(RFLeaf)
        out_data = oobError(RFmodel);
        out_name = fullfile(output_file, strcat('oobError_C',num2str(RFNum),'_',num2str(RFLeaf(i)),'.txt'));
        fid_out = fopen(out_name,'w');
        for j=1:length(out_data)
            fprintf(fid_out,'%.4f\n',out_data(j));
        end
        fclose(fid_out);
    end
end
end

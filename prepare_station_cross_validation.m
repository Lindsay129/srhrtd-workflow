function prepare_station_cross_validation(input_file, output_file)
% Prepare randomized within-station cross-validation folds.
% Input files have numeric station IDs and 13 columns. Files with fewer
% than five records contribute all their records to the training folds.
if ~isfolder(output_file), mkdir(output_file); end

files = dir(fullfile(input_file, '*.txt'));
station_ids = str2double(erase({files.name}, '.txt'));
files = files(isfinite(station_ids));
[~, order] = sort(station_ids(isfinite(station_ids)));
files = files(order);
num = numel(files);
fid_cali = zeros(5,1);
fid_vali = zeros(5,1);
all_length = 0;
length_each_station = zeros(num,1);
for i=1:5
    out_name_cali = fullfile(output_file, sprintf('training_fold_%d.txt', i));
    out_name_vali = fullfile(output_file, sprintf('validation_fold_%d.txt', i));
    fid_cali(i) = fopen(out_name_cali,"w");
    fid_vali(i) = fopen(out_name_vali,"w");
end
for i=1:num
    name = fullfile(input_file, files(i).name);
    if files(i).bytes == 0
        continue;
    end
    data = readmatrix(name,"NumHeaderLines",0);
    data_rdm = randperm(length(data(:,1)));
    all_length = all_length + length(data(:,1));
    length_each_station(i) = length(data(:,1));
    for j=1:5
        if length(data(:,1)) < 5
            disp([num2str(i),'.txt']);
            for kk=1:length(data(:,1))
                fprintf(fid_cali(j),'%d %d %d %d %.3f %.3f %.2f %.3f %.3f %.3f %.3f %.3f %.3f\n', ...
                    data(data_rdm(kk),1),data(data_rdm(kk),2),data(data_rdm(kk),3),...
                    data(data_rdm(kk),4),data(data_rdm(kk),5),data(data_rdm(kk),6),...
                    data(data_rdm(kk),7),data(data_rdm(kk),8),data(data_rdm(kk),9),...
                    data(data_rdm(kk),10),data(data_rdm(kk),11),data(data_rdm(kk),12),...
                    data(data_rdm(kk),13));
            end
        else
            strting = round(length(data(:,1))*0.2*(j-1) + 1);
            ending = round(length(data(:,1))*0.2*j + 1);
            for kk=strting:(ending-1)
                fprintf(fid_vali(j),'%d %d %d %d %.3f %.3f %.2f %.3f %.3f %.3f %.3f %.3f %.3f\n', ...
                    data(data_rdm(kk),1),data(data_rdm(kk),2),data(data_rdm(kk),3),...
                    data(data_rdm(kk),4),data(data_rdm(kk),5),data(data_rdm(kk),6),...
                    data(data_rdm(kk),7),data(data_rdm(kk),8),data(data_rdm(kk),9),...
                    data(data_rdm(kk),10),data(data_rdm(kk),11),data(data_rdm(kk),12),...
                    data(data_rdm(kk),13));
            end
            if strting > 1
                for kk=1:(strting-1)
                    fprintf(fid_cali(j),'%d %d %d %d %.3f %.3f %.2f %.3f %.3f %.3f %.3f %.3f %.3f\n', ...
                        data(data_rdm(kk),1),data(data_rdm(kk),2),data(data_rdm(kk),3),...
                        data(data_rdm(kk),4),data(data_rdm(kk),5),data(data_rdm(kk),6),...
                        data(data_rdm(kk),7),data(data_rdm(kk),8),data(data_rdm(kk),9),...
                        data(data_rdm(kk),10),data(data_rdm(kk),11),data(data_rdm(kk),12),...
                        data(data_rdm(kk),13));
                end
            end
            if ending<=length(data(:,1))
                for kk=ending:length(data(:,1))
                    fprintf(fid_cali(j),'%d %d %d %d %.3f %.3f %.2f %.3f %.3f %.3f %.3f %.3f %.3f\n', ...
                        data(data_rdm(kk),1),data(data_rdm(kk),2),data(data_rdm(kk),3),...
                        data(data_rdm(kk),4),data(data_rdm(kk),5),data(data_rdm(kk),6),...
                        data(data_rdm(kk),7),data(data_rdm(kk),8),data(data_rdm(kk),9),...
                        data(data_rdm(kk),10),data(data_rdm(kk),11),data(data_rdm(kk),12),...
                        data(data_rdm(kk),13));
                end
            end
        end
        %disp([num2str(strting),'  ',num2str(ending)]);
    end
    disp(['Finished station file ', files(i).name]);
end

for i=1:5
    fclose(fid_cali(i));
    fclose(fid_vali(i));
end
end

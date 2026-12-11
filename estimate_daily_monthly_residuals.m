function estimate_daily_monthly_residuals(input_station, input_file_CMA, input_file_GHCN, input_file_TPDC, input_file_sim, output_name, output_vali)
% Estimate five-fold residuals from daily and monthly observations.
% The station table follows the original source-group order. TPDC files
% must be listed in the same order as the corresponding station rows.
if ~isfolder(output_vali), mkdir(output_vali); end
for fold = 1:5
    fold_dir = fullfile(output_vali, sprintf('fold_%d', fold));
    if ~isfolder(fold_dir), mkdir(fold_dir); end
end

data_station_info = readmatrix(input_station,"NumHeaderLines",1); %No. ID lat long ele	Name Source
data_out = zeros(size(data_station_info,1),9); %num, lat, long, ele, rsdl1,rsdl2,rsdl3,rsdl4,rsdl5
data_out(:,1) = data_station_info(:,1);
data_out(:,2) = data_station_info(:,3);
data_out(:,3) = data_station_info(:,4);
data_out(:,4) = data_station_info(:,5);
data_cali_effe_num = zeros(size(data_station_info,1),5);

for i=1:29
    name_sim = fullfile(input_file_sim, strcat(num2str(i),'_daily.txt'));
    data_sim = readmatrix(name_sim,"NumHeaderLines",0);  %year,month,day,temp
    if i<27
        name_CMA = fullfile(input_file_CMA, strcat(num2str(data_station_info(i,2)),'.txt'));
        data_obs = readmatrix(name_CMA,"NumHeaderLines",1);  %station,year,month,day,Temp
    end

    data_rdm = randperm(length(data_obs(:,1)));
    for cc=1:5
        strting = round(length(data_obs(:,1))*0.2*(cc-1) + 1);
        ending = round(length(data_obs(:,1))*0.2*cc + 1);

        output_vali_name = fullfile(output_vali, sprintf('fold_%d', cc), sprintf('%d.txt', i));
        fid_vali = fopen(output_vali_name,'w');
        for kk=strting:(ending-1)
            fprintf(fid_vali,'%d %d %d %f\n',data_obs(data_rdm(kk),2), data_obs(data_rdm(kk),3), ...
                data_obs(data_rdm(kk),4), data_obs(data_rdm(kk),5));
        end
        fclose(fid_vali);
        %--

        num_cali = (strting - 1) + (length(data_obs(:,1)) - ending + 1);
        data_cali = zeros(num_cali,5);
        rcd = 1;
        if strting == 1
            for kk=ending:length(data_obs(:,1))
                data_cali(rcd,:) = data_obs(data_rdm(kk),:);
                rcd = rcd + 1;
            end
        elseif ending == (length(data_obs(:,1)) + 1)
            for kk=1:(strting-1)
                data_cali(rcd,:) = data_obs(data_rdm(kk),:);
                rcd = rcd + 1;
            end
        else
            for kk=1:(strting-1)
                data_cali(rcd,:) = data_obs(data_rdm(kk),:);
                rcd = rcd + 1;
            end
            for kk=ending:length(data_obs(:,1))
                data_cali(rcd,:) = data_obs(data_rdm(kk),:);
                rcd = rcd + 1;
            end
        end
        resid = zeros(length(data_cali(:,1)),1);
        data_cali_effe_num(i,cc) = length(data_cali(:,1));
        for j=1:length(data_cali(:,1))
            for k=1:length(data_sim(:,1))
                if data_cali(j,2)==data_sim(k,1) && data_cali(j,3)==data_sim(k,2) && data_cali(j,4)==data_sim(k,3)
                    resid(j) = (data_cali(j,5)+ data_station_info(i,6)) - data_sim(k,4);
                    break;
                end
            end
        end
        data_out(i,cc+4) = mean(resid);
    end
end

data_station_info_str = readmatrix(input_station,"NumHeaderLines",1,"OutputType","string"); %No. ID lat long ele	Name Source
for i=30:62
    name_sim = fullfile(input_file_sim, strcat(num2str(i),'_daily.txt'));
    data_sim = readmatrix(name_sim,"NumHeaderLines",0);  %year,month,day,temp
    name_GHCN = fullfile(input_file_GHCN, strcat(data_station_info_str(i,2),'.xlsx'));
    data_obs = readmatrix(name_GHCN,"NumHeaderLines",0);  %year,month,day,Temp

    data_rdm = randperm(length(data_obs(:,1)));
    for cc=1:5
        strting = round(length(data_obs(:,1))*0.2*(cc-1) + 1);
        ending = round(length(data_obs(:,1))*0.2*cc + 1);

        if size(data_obs,1) >= 5
        output_vali_name = fullfile(output_vali, sprintf('fold_%d', cc), sprintf('%d.txt', i));
        fid_vali = fopen(output_vali_name,'w');
        for kk=strting:(ending-1)
            fprintf(fid_vali,'%d %d %d %f\n',data_obs(data_rdm(kk),1), data_obs(data_rdm(kk),2), ...
                data_obs(data_rdm(kk),3), data_obs(data_rdm(kk),4));
        end
        fclose(fid_vali);
        end
        %--

        if size(data_obs,1) >= 5
        num_cali = (strting - 1) + (length(data_obs(:,1)) - ending + 1);
        data_cali = zeros(num_cali,4);
        rcd = 1;
        if strting == 1
            for kk=ending:length(data_obs(:,1))
                data_cali(rcd,:) = data_obs(data_rdm(kk),:);
                rcd = rcd + 1;
            end
        elseif ending == (length(data_obs(:,1)) + 1)
            for kk=1:(strting-1)
                data_cali(rcd,:) = data_obs(data_rdm(kk),:);
                rcd = rcd + 1;
            end
        else
            for kk=1:(strting-1)
                data_cali(rcd,:) = data_obs(data_rdm(kk),:);
                rcd = rcd + 1;
            end
            for kk=ending:length(data_obs(:,1))
                data_cali(rcd,:) = data_obs(data_rdm(kk),:);
                rcd = rcd + 1;
            end
        end
        else
            data_cali = data_obs;
        end
        resid = zeros(length(data_cali(:,1)),1);
        data_cali_effe_num(i,cc) = length(data_cali(:,1));
        for j=1:length(data_cali(:,1))
            for k=1:length(data_sim(:,1))
                if data_cali(j,1)==data_sim(k,1) && data_cali(j,2)==data_sim(k,2) && data_cali(j,3)==data_sim(k,3)
                    resid(j) = data_cali(j,4) + data_station_info(i,6) - data_sim(k,4);
                    break;
                end
            end
        end
        data_out(i,cc+4) = mean(resid);
    end
end

listname = dir(fullfile(input_file_TPDC, '*.txt'));
for i=63:80
    station_id = data_station_info(i,1);
    name_TPDC = fullfile(input_file_TPDC, listname(i-62).name);
    data_obs = readmatrix(name_TPDC,"NumHeaderLines",1); % Year, month, day, hour, temperature.
    monthly_path = fullfile(input_file_sim, sprintf('%d_month.txt', station_id));
    daily_path = fullfile(input_file_sim, sprintf('%d_daily.txt', station_id));
    is_monthly = isfile(monthly_path) && ...
        (~isfile(daily_path) || all(~isfinite(data_obs(:,3)) | data_obs(:,3) < 1));
    if is_monthly
        name_sim = monthly_path;
    else
        name_sim = daily_path;
    end
    data_sim = readmatrix(name_sim,"NumHeaderLines",0);  %year,month,(day),temp

    data_rdm = randperm(length(data_obs(:,1)));
    for cc=1:5
        strting = round(length(data_obs(:,1))*0.2*(cc-1) + 1);
        ending = round(length(data_obs(:,1))*0.2*cc + 1);

        output_vali_name = fullfile(output_vali, sprintf('fold_%d', cc), sprintf('%d.txt', i));
        fid_vali = fopen(output_vali_name,'w');
        for kk=strting:(ending-1)
            fprintf(fid_vali,'%d %d %d %f\n',data_obs(data_rdm(kk),1), data_obs(data_rdm(kk),2), ...
                data_obs(data_rdm(kk),3), data_obs(data_rdm(kk),5));
        end
        fclose(fid_vali);
        %--

        num_cali = (strting - 1) + (length(data_obs(:,1)) - ending + 1);
        data_cali = zeros(num_cali,5);
        rcd = 1;
        if strting == 1
            for kk=ending:length(data_obs(:,1))
                data_cali(rcd,:) = data_obs(data_rdm(kk),:);
                rcd = rcd + 1;
            end
        elseif ending == (length(data_obs(:,1)) + 1)
            for kk=1:(strting-1)
                data_cali(rcd,:) = data_obs(data_rdm(kk),:);
                rcd = rcd + 1;
            end
        else
            for kk=1:(strting-1)
                data_cali(rcd,:) = data_obs(data_rdm(kk),:);
                rcd = rcd + 1;
            end
            for kk=ending:length(data_obs(:,1))
                data_cali(rcd,:) = data_obs(data_rdm(kk),:);
                rcd = rcd + 1;
            end
        end
        resid = zeros(length(data_cali(:,1)),1);
        data_cali_effe_num(i,cc) = length(data_cali(:,1));
        if is_monthly
            for j=1:length(data_cali(:,1))
            for k=1:length(data_sim(:,1))
                if data_cali(j,1)==data_sim(k,1) && data_cali(j,2)==data_sim(k,2)
                    resid(j) = data_cali(j,5) + data_station_info(i,6) - data_sim(k,3);
                    break;
                end
            end
            end
        else
            for j=1:length(data_cali(:,1))
            for k=1:length(data_sim(:,1))
                if data_cali(j,1)==data_sim(k,1) && data_cali(j,2)==data_sim(k,2) && data_cali(j,3)==data_sim(k,3)
                    resid(j) = data_cali(j,5) + data_station_info(i,6) - data_sim(k,4);
                    break;
                end
            end
            end
        end
        data_out(i,cc+4) = mean(resid);
    end
end

for i=81:83
    name_sim = fullfile(input_file_sim, strcat(num2str(data_station_info(i,1)),'_daily.txt'));
    data_sim = readmatrix(name_sim,"NumHeaderLines",0);  %year,month,day,temp

    name_CMA = fullfile(input_file_CMA, strcat(num2str(data_station_info(i,2)),'.txt'));
    data_obs = readmatrix(name_CMA,"NumHeaderLines",1);  %station,year,month,day,Temp
    

    data_rdm = randperm(length(data_obs(:,1)));
    for cc=1:5
        strting = round(length(data_obs(:,1))*0.2*(cc-1) + 1);
        ending = round(length(data_obs(:,1))*0.2*cc + 1);

        output_vali_name = fullfile(output_vali, sprintf('fold_%d', cc), sprintf('%d.txt', data_station_info(i,1)));
        fid_vali = fopen(output_vali_name,'w');
        for kk=strting:(ending-1)
            fprintf(fid_vali,'%d %d %d %f\n',data_obs(data_rdm(kk),2), data_obs(data_rdm(kk),3), ...
                data_obs(data_rdm(kk),4), data_obs(data_rdm(kk),5));
        end
        fclose(fid_vali);
        %--

        num_cali = (strting - 1) + (length(data_obs(:,1)) - ending + 1);
        data_cali = zeros(num_cali,5);
        rcd = 1;
        if strting == 1
            for kk=ending:length(data_obs(:,1))
                data_cali(rcd,:) = data_obs(data_rdm(kk),:);
                rcd = rcd + 1;
            end
        elseif ending == (length(data_obs(:,1)) + 1)
            for kk=1:(strting-1)
                data_cali(rcd,:) = data_obs(data_rdm(kk),:);
                rcd = rcd + 1;
            end
        else
            for kk=1:(strting-1)
                data_cali(rcd,:) = data_obs(data_rdm(kk),:);
                rcd = rcd + 1;
            end
            for kk=ending:length(data_obs(:,1))
                data_cali(rcd,:) = data_obs(data_rdm(kk),:);
                rcd = rcd + 1;
            end
        end
        resid = zeros(length(data_cali(:,1)),1);
        data_cali_effe_num(i,cc) = length(data_cali(:,1));
        for j=1:length(data_cali(:,1))
            for k=1:length(data_sim(:,1))
                if data_cali(j,2)==data_sim(k,1) && data_cali(j,3)==data_sim(k,2) && data_cali(j,4)==data_sim(k,3)
                    resid(j) = data_cali(j,5) + data_station_info(i,6) - data_sim(k,4);
                    break;
                end
            end
        end
        data_out(i,cc+4) = mean(resid);
    end
end
writematrix(data_out,output_name);
end

function downscale_era_pressure_level_temperature(ncfile_temp, ncfile_geop, outputfile, output_check, file_mask, file_dem, current_month, starttime, endtime)
% Interpolate pressure-level temperature to the target DEM.
if ~isfolder(outputfile), mkdir(outputfile); end

assert(mod(starttime-1,24)==0 && mod(endtime,24)==0, ...
    'Select complete days using one-based hourly indices.');
fileID = fopen(output_check,'w');

ncdata_temp = ncread(ncfile_temp, 't');
nctime_temp = ncread(ncfile_temp, 'time');
ncdata_geop = ncread(ncfile_geop, 'z');
nctime_geop = ncread(ncfile_geop, 'time');
[num_long,num_lat,num_level,num_time] = size(ncdata_temp);
[num_long2,num_lat2,num_level2,num_time2] = size(ncdata_geop);
assert(num_long==num_long2);
assert(num_lat==num_lat2);
assert(num_level==num_level2);
assert(num_time==num_time2);

downscale_temp_tif = cell(num_level,1);
downscale_geop_tif = cell(num_level,1);

[data_mask, proj_mask] = geotiffread(file_mask);
[rows_new, cols_new] = size(data_mask);
[data_dem,proj_dem] = geotiffread(file_dem);
reso_new = proj_mask.CellExtentInLatitude;
latmax_new = proj_mask.LatitudeLimits(2) - reso_new/2;
lonmin_new = proj_mask.LongitudeLimits(1) + reso_new/2;

output_lon = zeros(cols_new,1);
output_lat = zeros(rows_new,1);
for iii=1:cols_new
    output_lon(iii) = lonmin_new + reso_new*(iii-1);
end
for iii=1:rows_new
    output_lat(iii) = latmax_new - reso_new*(iii-1);
end
%---------------------------------------------------------------
for i = starttime:endtime

    if i>starttime    %
        chazhi = nctime_temp(i) - nctime_temp(i-1);
        assert(chazhi==1,'interval is 1hour, not %d hour',chazhi);
    end

    ii = find(nctime_geop == nctime_temp(i), 1);
    assert(~isempty(ii), 'No geopotential record at time %g.', nctime_temp(i));
    fprintf(fileID,'%d %d %d %d\n',i,ii,nctime_temp(i),nctime_geop(ii));
    date_str = strcat(num2str(i),' ',num2str(nctime_temp(i)));
    disp(date_str);
    output_data = single(data_dem);

    if mod(i-1,24) == 0
        day = floor(i/24) + 1;
        if day<10
            output_nc = fullfile(outputfile, strcat(current_month,'0',num2str(day),'.nc'));
        else
            output_nc = fullfile(outputfile, strcat(current_month,num2str(day),'.nc'));
        end
        nccreate(output_nc,"longitude","Dimensions",{"longitude",cols_new},"Datatype","single");
        nccreate(output_nc,"latitude","Dimensions",{"latitude",rows_new},"Datatype","single");
        nccreate(output_nc,"time","Dimensions",{"time",24},"Datatype","int32");
        nccreate(output_nc,"airtemp","Dimensions",{"longitude",cols_new,"latitude",rows_new,"time",24},"Datatype","single","DeflateLevel",5);
        ncwrite(output_nc,"longitude",output_lon);
        ncwrite(output_nc,"latitude",output_lat);
    end
    location = mod(i,24);
    if location == 0
        location =24;
    end
    ncwrite(output_nc,"time",nctime_temp(i),location);

    for j=1:num_level
        downscale_temp_tif{j} = zeros(num_lat,num_long);
        downscale_geop_tif{j} = zeros(num_lat,num_long);
    end
    for j=1:num_level
        ncdata_temp_each = ncdata_temp(:,:,j,i);
        ncdata_geop_each = ncdata_geop(:,:,j,ii);
        tifdata_temp_each = ncdata_temp_each';
        tifdata_geop_each = ncdata_geop_each';
        downscale_temp_tif{j} = downscale_tif(tifdata_temp_each, file_mask);
        downscale_geop_tif{j} = downscale_tif(tifdata_geop_each, file_mask);
    end
    disp('End downscaling');
    %------------------calculate cell by cell-----------------
    for row=1:rows_new
        for col=1:cols_new
            if data_mask(row,col) == 1 %glacier area
                if data_dem(row,col) > (downscale_geop_tif{8}(row,col)/9.80665)
                    if data_dem(row,col) > (downscale_geop_tif{7}(row,col)/9.80665)
                        if data_dem(row,col) > (downscale_geop_tif{6}(row,col)/9.80665)
                            if data_dem(row,col) > (downscale_geop_tif{5}(row,col)/9.80665)
                                if data_dem(row,col) > (downscale_geop_tif{4}(row,col)/9.80665)
                                    if data_dem(row,col) > (downscale_geop_tif{3}(row,col)/9.80665)
                                        if data_dem(row,col) > (downscale_geop_tif{2}(row,col)/9.80665)
                                            y_geop1 = downscale_geop_tif{1}(row,col)/9.80665;
                                            y_geop2 = downscale_geop_tif{2}(row,col)/9.80665;
                                            range_hpa = [1,2];
                                        else
                                            y_geop1 = downscale_geop_tif{2}(row,col)/9.80665;
                                            y_geop2 = downscale_geop_tif{3}(row,col)/9.80665;
                                            range_hpa = [2,3];
                                        end
                                    else
                                        y_geop1 = downscale_geop_tif{3}(row,col)/9.80665;
                                        y_geop2 = downscale_geop_tif{4}(row,col)/9.80665;
                                        range_hpa = [3,4];
                                    end
                                else
                                    y_geop1 = downscale_geop_tif{4}(row,col)/9.80665;
                                    y_geop2 = downscale_geop_tif{5}(row,col)/9.80665;
                                    range_hpa = [4,5];
                                end
                            else
                                y_geop1 = downscale_geop_tif{5}(row,col)/9.80665;
                                y_geop2 = downscale_geop_tif{6}(row,col)/9.80665;
                                range_hpa = [5,6];
                            end
                        else
                            y_geop1 = downscale_geop_tif{6}(row,col)/9.80665;
                            y_geop2 = downscale_geop_tif{7}(row,col)/9.80665;
                            range_hpa = [6,7];
                        end
                    else
                        y_geop1 = downscale_geop_tif{7}(row,col)/9.80665;
                        y_geop2 = downscale_geop_tif{8}(row,col)/9.80665;
                        range_hpa = [7,8];
                    end
                else
                    if data_dem(row,col) <= (downscale_geop_tif{9}(row,col)/9.80665)
                        if data_dem(row,col) <= (downscale_geop_tif{10}(row,col)/9.80665)
                            if data_dem(row,col) <= (downscale_geop_tif{11}(row,col)/9.80665)
                                if data_dem(row,col) <= (downscale_geop_tif{12}(row,col)/9.80665)
                                    if data_dem(row,col) <= (downscale_geop_tif{13}(row,col)/9.80665)
                                        if data_dem(row,col) <= (downscale_geop_tif{14}(row,col)/9.80665)
                                            y_geop1 = downscale_geop_tif{14}(row,col)/9.80665;
                                            y_geop2 = downscale_geop_tif{15}(row,col)/9.80665;
                                            range_hpa = [14,15];
                                        else
                                            y_geop1 = downscale_geop_tif{13}(row,col)/9.80665;
                                            y_geop2 = downscale_geop_tif{14}(row,col)/9.80665;
                                            range_hpa = [13,14];
                                        end
                                    else
                                        y_geop1 = downscale_geop_tif{12}(row,col)/9.80665;
                                        y_geop2 = downscale_geop_tif{13}(row,col)/9.80665;
                                        range_hpa = [12,13];
                                    end
                                else
                                    y_geop1 = downscale_geop_tif{11}(row,col)/9.80665;
                                    y_geop2 = downscale_geop_tif{12}(row,col)/9.80665;
                                    range_hpa = [11,12];
                                end
                            else
                                y_geop1 = downscale_geop_tif{10}(row,col)/9.80665;
                                y_geop2 = downscale_geop_tif{11}(row,col)/9.80665;
                                range_hpa = [10,11];
                            end
                        else
                            y_geop1 = downscale_geop_tif{9}(row,col)/9.80665;
                            y_geop2 = downscale_geop_tif{10}(row,col)/9.80665;
                            range_hpa = [9,10];
                        end
                    else
                        y_geop1 = downscale_geop_tif{8}(row,col)/9.80665;
                        y_geop2 = downscale_geop_tif{9}(row,col)/9.80665;
                        range_hpa = [8,9];
                    end
                end
                x_temp1 = downscale_temp_tif{range_hpa(1)}(row,col)-273.15;
                x_temp2 = downscale_temp_tif{range_hpa(2)}(row,col)-273.15;
                output_data(row,col) = (single(data_dem(row,col)) - y_geop2) * (x_temp1 - x_temp2) / (y_geop1 - y_geop2) + x_temp2;
            else
                output_data(row,col) = -32767;
            end
        end
    end
    ncwrite(output_nc,"airtemp",output_data',[1 1 location]);
end
fclose(fileID);
end

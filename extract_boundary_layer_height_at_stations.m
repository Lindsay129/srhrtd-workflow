function extract_boundary_layer_height_at_stations(input_blh1, input_blh2, input_blh3, input_blh4, input_blh5, input_file_station, input_station_location, file_mask, output_file)
% Extract boundary-layer height at the observation times of all stations.
if ~isfolder(output_file), mkdir(output_file); end

%input nc time read
time_blh1 = ncread(input_blh1,"time");
time_blh2 = ncread(input_blh2,"time");
time_blh3 = ncread(input_blh3,"time");
time_blh4 = ncread(input_blh4,"time");
time_blh5 = ncread(input_blh5,"time");
%station data read
fid_location = fopen(input_station_location,'r');
data_location = textscan(fid_location,'%d %f %f %f %s %s','Delimiter','\t','HeaderLines',1);
fclose(fid_location);
station_num = numel(data_location{1});
%tif data read
[data_ref, geo_ref] = geotiffread(file_mask);
[newrows, newcols] = size(data_ref);
resolution = geo_ref.CellExtentInLatitude;
lat_max_new = geo_ref.LatitudeLimits(2);
lon_min_new = geo_ref.LongitudeLimits(1);
%
for i=1:station_num
    %station_name
    station_file = sprintf('%03d.txt', data_location{1}(i));
    input_station_name = fullfile(input_file_station, station_file);
    output_name = fullfile(output_file, station_file);
    %station_data_read
    if ~isfile(input_station_name)
        warning('No observations for station %s.', station_file);
        continue;
    end
    fid = fopen(input_station_name,'r');
    station_data = textscan(fid,'%d %d %d %d %f %f');
    fclose(fid);

    fid_out = fopen(output_name,'w');
    %convert_time_2_hours, and locate time(nc file)
    for j=1:length(station_data{1})
        nc_data = [];
        hours = date_to_epoch_hours(station_data{1}(j),station_data{2}(j),station_data{3}(j),station_data{4}(j));
        if hours < time_blh2(1)
            for k=1:length(time_blh1)
                if hours == time_blh1(k)
                    nc_data = ncread(input_blh1,"blh",[1,1,k],[Inf,Inf,1]);
                    break;
                end
            end
        elseif hours < time_blh3(1)
            for k=1:length(time_blh2)
                if hours == time_blh2(k)
                    nc_data = ncread(input_blh2,"blh",[1,1,k],[Inf,Inf,1]);
                    break;
                end
            end
        elseif hours < time_blh4(1)
            for k=1:length(time_blh3)
                if hours == time_blh3(k)
                    nc_data = ncread(input_blh3,"blh",[1,1,k],[Inf,Inf,1]);
                    break;
                end
            end
        elseif hours < time_blh5(1)
            for k=1:length(time_blh4)
                if hours == time_blh4(k)
                    nc_data = ncread(input_blh4,"blh",[1,1,k],[Inf,Inf,1]);
                    break;
                end
            end
        else
            for k=1:length(time_blh5)
                if hours == time_blh5(k)
                    nc_data = ncread(input_blh5,"blh",[1,1,k],[Inf,Inf,1]);
                    break;
                end
            end
        end
        % Interpolate to the 1 km grid and locate the station.
        assert(~isempty(nc_data), 'No input record for station %s at hour %g.', station_file, hours);
        station_data_blh = NaN;
        tif_nc_data = nc_data';
        downscale_tif_data = downscale_tif(tif_nc_data,file_mask);

        long = data_location{3}(i);
        lati = data_location{2}(i);
        for mm=1:newrows
            newlat = lat_max_new - resolution/2 - resolution * (mm-1);
            if lati <= (newlat+resolution/2) && lati >= (newlat-resolution/2)
                for nn=1:newcols
                    newlon = lon_min_new + resolution/2 + resolution * (nn-1);
                    if long <= (newlon+resolution/2) && long >= (newlon-resolution/2)
                        station_data_blh = downscale_tif_data(mm,nn);
                        break;
                    end
                end
                break;
            end
        end
        fprintf(fid_out,'%d %d %d %d %f %f %f\n',station_data{1}(j),station_data{2}(j), ...
            station_data{3}(j),station_data{4}(j),station_data{5}(j),station_data{6}(j), ...
            station_data_blh);
    end
    fclose(fid_out);
    disp([num2str(i),'.txt']);
end
end

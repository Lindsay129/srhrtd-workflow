function extract_era_surface_temperature(ncfile, file_mask, input_station_location, output_file)
% Extract bilinearly interpolated near-surface temperature at stations.
if ~isfolder(output_file), mkdir(output_file); end

%station data read
fid_location = fopen(input_station_location,'r');
data_location = textscan(fid_location,'%d %f %f %f %s %s','Delimiter','\t','HeaderLines',1);
fclose(fid_location);

fid_out = zeros(length(data_location{1}),1);
for i=1:length(data_location{1})
    %station_name
    output_name = fullfile(output_file, sprintf('%03d.txt', data_location{1}(i)));
    fid_out(i) = fopen(output_name,'w');
end

[data_ref, geo_ref] = geotiffread(file_mask);
[newrows, newcols] = size(data_ref);
resolution = geo_ref.CellExtentInLatitude;
lat_max_new = geo_ref.LatitudeLimits(2);
lon_min_new = geo_ref.LongitudeLimits(1);

files=dir(ncfile);
ncFiles = {files(~[files.isdir] & endsWith({files.name}, '.nc')).name};
for kk=1:length(ncFiles)
    input_nc = fullfile(ncfile, strcat(ncFiles{kk}));
    nctime = ncread(input_nc,'time');
    ncdata = ncread(input_nc,'t2m');

    for i=1:length(nctime)
        instant = datetime(1900,1,1) + hours(double(nctime(i)));
        [record_year, record_month, record_day] = ymd(instant);
        record_hour = hour(instant);
        ncdata_each = ncdata(:,:,i);
        tifdata_each = ncdata_each';
        downscale_temp_tif = downscale_tif(tifdata_each, file_mask);

        for j=1:length(data_location{1})
            era5_orig_value = NaN;
            long = data_location{3}(j);
            lati = data_location{2}(j);
            for mm=1:newrows
                newlat = lat_max_new - resolution/2 - resolution * (mm-1);
                if lati <= (newlat+resolution/2) && lati >= (newlat-resolution/2)
                    for nn=1:newcols
                        newlon = lon_min_new + resolution/2 + resolution * (nn-1);
                        if long <= (newlon+resolution/2) && long >= (newlon-resolution/2)
                            era5_orig_value = downscale_temp_tif(mm,nn);
                            break;
                        end
                    end
                    break;
                end
            end
            fprintf(fid_out(j),'%d %d %d %d %f\n',record_year, record_month, record_day, record_hour, era5_orig_value);
        end
    end
end

for i=1:length(data_location{1})
    fclose(fid_out(i));
end
end

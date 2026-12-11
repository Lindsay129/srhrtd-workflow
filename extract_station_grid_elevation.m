function extract_station_grid_elevation(input_station, file_dem, output_station)
% Read DEM elevations at previously mapped stations.

fid = fopen(input_station,'r');
station_str = textscan(fid,'%d %f %f %f %d %d','HeaderLines',0);  %ID,long,lat,ele,lon_cell,lat_cell
fclose(fid);

[data_dem, proj_dem] = geotiffread(file_dem);

fid2 = fopen(output_station,'w');
for ss = 1:length(station_str{1}) 
    grid_ele = data_dem(station_str{6}(ss),station_str{5}(ss));
    fprintf(fid2,'%d %f %f %f %f\n', station_str{1}(ss), station_str{2}(ss), ...
        station_str{3}(ss), station_str{4}(ss), grid_ele);
end
fclose(fid2);
end

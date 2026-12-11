function map_stations_to_grid(input_station, input_nc, output)
% Find the reference grid cell for each station.

fid = fopen(input_station);
station_str = textscan(fid,'%d %f %f %f %s %s','HeaderLines',1);
fclose(fid);
lon = ncread(input_nc,"longitude");
lat = ncread(input_nc,"latitude");
output_data = zeros(length(station_str{1}),4);
for i=1:length(station_str{1})
    [~, column] = min(abs(lon - station_str{3}(i)));
    [~, row] = min(abs(lat - station_str{2}(i)));
    output_data(i,:) = [column, row, lon(column), lat(row)];
end
writematrix(output_data,output,"Delimiter",'tab');
end

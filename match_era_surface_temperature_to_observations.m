function matched = match_era_surface_temperature_to_observations(observation_path, simulation_dir, station_path, output_dir)
% Match ERA temperature records to station observations by location and hour.
% Observations contain year, month, day, hour, longitude, and latitude in
% columns 1:6. The station table starts with ID, latitude, and longitude.
% Station simulations are named by ID and contain date, hour, and kelvin.

observations = readmatrix(observation_path, 'NumHeaderLines', 0);
stations = readmatrix(station_path, 'NumHeaderLines', 1);
assert(size(observations, 2) >= 6 && size(stations, 2) >= 3, ...
    'Invalid observation or station table.');
[found, station_row] = ismember(observations(:,5:6), stations(:,[3,2]), 'rows');
assert(all(found) && numel(unique(stations(:,1))) == size(stations,1) && ...
    size(unique(stations(:,[3,2]), 'rows'),1) == size(stations,1), ...
    'Station IDs and coordinate pairs must uniquely identify the observations.');
if ~isfolder(output_dir), mkdir(output_dir); end
matched = [observations(:,1:6), nan(size(observations,1),1)];
for row = 1:size(stations,1)
    selected = station_row == row;
    filename = sprintf('%03d.txt', stations(row,1));
    if any(selected)
        simulation = readmatrix(fullfile(simulation_dir, filename), 'NumHeaderLines', 0);
        assert(size(simulation,2) == 5 && ...
            size(unique(simulation(:,1:4), 'rows'),1) == size(simulation,1), ...
            'Invalid or duplicate simulation timestamps in %s.', filename);
        [found, index] = ismember(observations(selected,1:4), simulation(:,1:4), 'rows');
        assert(all(found), 'Missing simulated hours in %s.', filename);
        matched(selected,7) = simulation(index,5);
        writematrix(matched(selected,:), fullfile(output_dir, filename), 'Delimiter', 'tab');
    else
        fid = fopen(fullfile(output_dir, filename), 'w');
        assert(fid >= 0, 'Cannot create station output %s.', filename);
        fclose(fid);
    end
end
writematrix(matched, fullfile(output_dir, 'merge_all.txt'), 'Delimiter', 'tab');
end

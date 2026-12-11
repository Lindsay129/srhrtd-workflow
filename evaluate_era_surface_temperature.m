function [overall, per_station] = evaluate_era_surface_temperature(observation_path, simulation_dir, output_path)
% Evaluate matched ERA station files against hourly measurements.
% The simulation files contain year, month, day, hour, longitude,
% latitude, and simulated kelvin. Observation column 8 is in Celsius.

observations = readmatrix(observation_path, 'NumHeaderLines', 0);
assert(size(observations,2) >= 8, 'The observation table needs at least eight columns.');
files = dir(fullfile(simulation_dir, '*.txt'));
station_ids = str2double(erase({files.name}, '.txt'));
files = files(isfinite(station_ids));
station_ids = station_ids(isfinite(station_ids));
[station_ids, order] = sort(station_ids);
assert(numel(unique(station_ids)) == numel(station_ids), 'Duplicate station IDs.');
assert(size(unique(observations(:,1:6),'rows'),1) == size(observations,1), ...
    'Duplicate observation timestamps at the same location.');

predictions = nan(size(observations,1),1);
per_station = [station_ids(:), nan(numel(station_ids),4)];
assigned = false(size(predictions));
for i = 1:numel(order)
    file = files(order(i));
    if file.bytes == 0, continue; end
    simulation = readmatrix(fullfile(simulation_dir, file.name), 'NumHeaderLines', 0);
    assert(size(simulation,2) == 7, 'Expected seven columns in %s.', file.name);
    [found, index] = ismember(simulation(:,1:6), observations(:,1:6), 'rows');
    assert(all(found) && numel(unique(index)) == numel(index) && ~any(assigned(index)), ...
        'Unmatched or duplicate observations in %s.', file.name);
    predictions(index) = simulation(:,7) - 273.15;
    assigned(index) = true;
    per_station(i,2:5) = temperature_validation_metrics(observations(index,8), predictions(index));
end
assert(all(assigned), 'Some observation rows have no matching ERA records.');
overall = temperature_validation_metrics(observations(:,8), predictions);
fprintf('NSE %.4f, RMSE %.4f, r %.4f, MBE %.4f\n', overall);
writematrix(per_station, output_path, 'Delimiter', 'tab');
end

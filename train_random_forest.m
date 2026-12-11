function train_random_forest(input_cali, input_vali, output_file, fold_ids)
% Train random forests and generate predictions for cross-validation folds.
if ~isfolder(output_file), mkdir(output_file); end

for kk=fold_ids(:).'
    input_cali_name = fullfile(input_cali, sprintf('training_fold_%d.txt', kk));
    input_vali_name = fullfile(input_vali, sprintf('validation_fold_%d.txt', kk));
    fid_cali = fopen(input_cali_name,'r');
    data_cali = textscan(fid_cali,'%d %d %d %f %f %f %f %f %f %f %f %f %f','HeaderLines',0);
    fclose(fid_cali);
    fid_vali = fopen(input_vali_name,'r');
    data_vali = textscan(fid_vali,'%d %d %d %f %f %f %f %f %f %f %f %f %f','HeaderLines',0);
    fclose(fid_vali);
    data_cali_mat = cell2mat(data_cali([4:7,9:13]));
    data_cali_temp = data_cali{8};
    data_vali_mat = cell2mat(data_vali([4:7,9:13]));
    RFModel = TreeBagger(200, data_cali_mat, data_cali_temp, ...
        'Method', 'regression', 'OOBPredictorImportance', 'on', 'MinLeafSize', 50);
    predictions = predict(RFModel, data_vali_mat);
    out_model = fullfile(output_file, sprintf('model_fold_%d.mat', kk));
    save(out_model, 'RFModel', '-v7.3');
    out_vali_sim = fullfile(output_file, sprintf('predictions_fold_%d.txt', kk));
    fid_out = fopen(out_vali_sim, 'w');
    assert(fid_out >= 0, 'Cannot write predictions for fold %d.', kk);
    fprintf(fid_out, '%.4f\n', predictions);
    fclose(fid_out);
    fprintf('Finished fold %d.\n', kk);
end
end

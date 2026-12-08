function write_regionprops_stats(stats, output_xlsx_file, row_number)
  %%%%%Not completed, as draft

  if ~isfile(output_xlsx_file)
    errorMessage = sprintf('Error: The output file: %s does not exist\n', output_xlsx_file);
    uiwait(warndlg(errorMessage));
  end

  sprintf("Stats field lenght: %d", length(fieldnames(stats)));
  fields = transpose(fieldnames(stats));

  A_col = double('A'); %ASCII code equalence. Now it is 65
  last_col = A_col + length(fieldnames(stats));


  stats_cell = struct2cell(stats);
  stats_mat = cell2mat(stats_cell);
  stats_transpose = transpose(stats_cell);
  # Writes number of eggs to the first row_number
  cell_A = sprintf( 'A%s',num2str(row_number + 1) );
  xlswrite(output_xlsx_file, row_number, 'valuesFromMatlab' , cell_A);

  cell_first_line = sprintf('B%s:%s%s',num2str(1), char(last_col), num2str(1));
  if row_number == 1
    xlswrite(output_xlsx_file, fields, 'valuesFromMatlab' , cell_first_line);
  end
  #Writes stats to te xlsx
  cell_B2end = sprintf('B%s:%s%s',num2str(row_number + 1), char(last_col), num2str(row_number + 1));
  xlswrite(output_xlsx_file, stats_transpose, 'valuesFromMatlab' , cell_B2end);


end

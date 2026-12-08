##GNU Octave 7.1.0 x64
##TO DO

##Clear old variables and cache
close all;
clc;
clearvars;

##This is necessary for Octave. Matlab does not need it.
  if exist('OCTAVE_VERSION', 'builtin') ~= 0
    pkg load image
    pkg load io
  end

##Be aware that you need to select your workspace folder.
##If not, replace your folder path with pwd
mainFolder = pwd;
cd(mainFolder);
input_images = 'input_images'; %Image folder which includes the source images.
xlsx_file = 'newtest.xlsx'; %The output xlsx file.
xlsx_file = fullfile(mainFolder, xlsx_file);
##adds all sub-folders as path.
addpath(genpath(mainFolder));

##checks if necessary folders exist, if not, creates a new one.
if ~isfolder('BW')
  sprintf('Error: The BW folder does not exist:\n%s');
  mkdir(mainFolder, 'BW');
end
BWFolder = fullfile(mainFolder,'test');
PhotosFolder = fullfile(mainFolder, input_images);

if ~isfolder(PhotosFolder)
  errorMessage = sprintf('Error: The following folder does not exist:\n%s', PhotosFolder);
  uiwait(warndlg(errorMessage));
  return;
end

##file extension is "*.jpg". Change it if it is needed.
filePattern = fullfile(PhotosFolder, '*.jpg');
jpgFiles = dir(filePattern);

##Sorting file names. It uses extra function under natsort folder.
##If it does not sort, it is evaluated like 1, 10, 2; not 1, 2, 10.
for k = 1:length(jpgFiles)
    names{k} = jpgFiles(k).name;
end
for k = 1:length(jpgFiles)
    namesSorted = natsortfiles(names);
    namesSortedStruct = cell2struct(namesSorted, 'name' ,1);
end

for k = 1:length(jpgFiles) %Main loop.
  ##Up to next comment, reads the input photos.
  baseFileName = namesSortedStruct(k).name;
  fullFileName = fullfile(PhotosFolder, baseFileName); %path of Photos
  BW_fullFileName = fullfile(BWFolder, baseFileName); %path of BW

  BW_image = get_bw_image(fullFileName, BWFolder);
  [stats, stats_of_location] = get_regionprops_stats(BW_image);
  write_regionprops_stats(stats, xlsx_file, k);

  ##cnverts stats to make it ready to write on xlsx file.
#  stats_cell = struct2cell(stats);
 # stats_mat = cell2mat(stats_cell);
 # stats_transpose = transpose(stats_cell);

 ## This block does not compatible with Octave. xlswrite has bugs and does not write char &string.
 ##Octave does not have cellwrite too. These params added manually.
 ## titles = {'Area','Eccentricity','Extent','FilledArea','MajorAxisLength','MinorAxisLength' ,'Perimeter'};
 ## cell_B12H1 = sprintf( 'B1:H1');
 ## xlswrite('Eccentricity.xlsx', cellstr(titles), 'valuesFromMatlab',cell_B12H1);

  # Writes number of eggs to the first column
 % cell_A = sprintf( 'A%s',num2str(k+1) );
 % xlswrite(xlsx_file, k, 'valuesFromMatlab' , cell_A);
  #Writes stats to te xlsx
%  cell_B2I = sprintf( 'B%s:I%s',num2str(k+1),num2str(k+1));
 % xlswrite(xlsx_file, stats_transpose, 'valuesFromMatlab' , cell_B2I);



end

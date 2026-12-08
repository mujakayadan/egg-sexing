##GNU Octave 7.1.0 x64
##TO DO
## Add Circularity to stats, then save it to the xlsx.

##Clear old variables and cache
close all;
clc;
clearvars;

##This is necessary for Octave. Matlab does not need it.
pkg load image
pkg load io

##Be aware that you need to select your workspace folder.
##If not, replace your folder path with pwd
mainFolder = pwd;
cd(mainFolder);
input_images = 'input_images'; %Image folder which includes the source images.
xlsx_file = 'Eccentricity.xlsx'; %The output xlsx file.

##adds all sub-folders as path.
addpath(genpath(mainFolder));

##checks if necessary folders exist, if not, creates a new one.
if ~isfolder('BW')
  sprintf('Error: The BW folder does not exist:\n%s');
  mkdir(mainFolder, 'BW');
end
BWFolder = fullfile(mainFolder,'BW');
PhotosFolder = fullfile(mainFolder, input_images);
if ~isfolder(PhotosFolder)
  errorMessage = sprintf('Error: The following folder does not exist:\n%s', PhotosFolder);
  uiwait(warndlg(errorMessage));
  return;
end

%%file extension is "*.jpg". Change it if it is needed.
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
  fprintf(1, 'Now reading %s\n', fullFileName);
  imageArray = imread(fullFileName); %read the image
  imageArray = im2double(imageArray); %convert image to double
  unresizedImages = imageArray;
  ##images = imresize(unresizedImages,[540 720]); ##Resize the photo
  images = unresizedImages; %For now, we are using unresized Images
  [imHeight, imWidth, ~ ] = size(images); %We will use some area & size operations.
  ## They had constants, but they are changed for resizing inaccuracies.

  gray = rgb2gray(images); %RGB to gray convertion. 3 channel -> 1 channel
  gray = imsharpen(gray, "Radius",5,"Amount",0); %To get sharper images. May need more work.
  #### BW EGG EDGES ARE NOT SATISFACTORY!!!!! ####
  threshold = graythresh(gray)-0.13; %threshold to be defined for BW convertion.
  ## Substraction of 0.15 is experimental. Heuristic.
  %thresholdByMeanGray = mean(mean(gray)); %Average value of gray image. Not used now.

  BW = im2bw(gray, threshold); %gray to BW convertion
  BW = bwareaopen(BW, (imHeight * imWidth) / 100); %Removes small white pixel groups.
  BW = imfill(BW, 'holes'); %Fills small black pixel groups

  ##Stats of Orientation. It is done earlier, because of having parameters of rotated image.
  statsOfOrientation = regionprops(BW,...
  'Orientation');%The angle between the x-axis and the major axis of the ellipse that has the same
  %normalized second central moments as the object (value in degrees between -90 and 90).
  BW = imrotate(BW, -max(statsOfOrientation.Orientation), 'nearest','crop');

  ##Gets locational info. These attributes are seperated from stats,
  ##because these consist matrix.
  statsOfLocation = regionprops(BW,...
  'BoundingBox', ... %The smallest rectangle that encloses the region.
  'Centroid', ...
  'Extrema'); %The coordinates for the region centre of mass.
  statsOfLocation = statsOfLocation(1);

  stats = regionprops(BW,...
  'Area',... %The number of pixels in the region.
  'Eccentricity', ... %The eccentricity of the ellipse that has the same normalized second central moments as the region
  'Extent',... %The area of the object divided by the area of the bounding box.
  'FilledArea',... %The area of the object including possible holes.
  'MajorAxisLength',...%The length of the major axis of the ellipse that has the same normalized second central moments as the object.
  'MinorAxisLength',...%The length of the minor axis of the ellipse that has the same normalized second central moments as the object.
  'Perimeter');%The length of the boundary of the object.
  ##will add also 'Circularity'. Now added by manually on Excel

  stats = stats(1); %If the image has more then one pixel cluster, takes the first one.
  stats.FilledArea = stats.FilledArea / ((imHeight * imWidth) / 12000); %FilledArea value is a huge number. For a 3000x4000 image, it divides to 1000
  stats = setfield(stats, 'Shape Index', stats.MinorAxisLength / stats.MajorAxisLength); % Shape Index (RP) is added to stats struct

  ##Puts a black dot on Centroid
##  BW(int64(statsOfLocation.Centroid(2)) - 10: int64(statsOfLocation.Centroid(2)) + 10,...
##  int64(statsOfLocation.Centroid(1)) - 10: int64(statsOfLocation.Centroid(1)) + 10) = 0;
  imwrite(BW, BW_fullFileName); %Saves BW image to BW folder.

  ##cnverts stats to make it ready to write on xlsx file.
  stats_cell = struct2cell(stats);
  stats_mat = cell2mat(stats_cell);
  stats_transpose = transpose(stats_cell);

 ## This block does not compatible with Octave. xlswrite has bugs and does not write char &string.
 ##Octave does not have cellwrite too. These params added manually.
 ## titles = {'Area','Eccentricity','Extent','FilledArea','MajorAxisLength','MinorAxisLength' ,'Perimeter'};
 ## cell_B12H1 = sprintf( 'B1:H1');
 ## xlswrite('Eccentricity.xlsx', cellstr(titles), 'valuesFromMatlab',cell_B12H1);

  # Writes number of eggs to the first column
  cell_A = sprintf( 'A%s',num2str(k+1) );
  xlswrite(xlsx_file, k, 'valuesFromMatlab' , cell_A);

  #Writes stats to te xlsx
  cell_B2I = sprintf( 'B%s:I%s',num2str(k+1),num2str(k+1));
  xlswrite(xlsx_file, stats_transpose, 'valuesFromMatlab' , cell_B2I);



end

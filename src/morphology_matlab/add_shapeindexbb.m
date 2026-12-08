##GNU Octave 7.1.0 x64

##Clear old variables and cache
close all;
clc;
clearvars;

pkg load image %%This is necessary for Octave. Matlab does not need it.
pkg load io %%also this

##Be aware that you need to select your workspace folder.
##If not, replace your folder path with pwd
mainFolder = pwd;
cd(mainFolder);
addpath(genpath(mainFolder)); %adds all sub-folders as path.

input_images = "input_images";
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
  'BoundingBox');  %The smallest rectangle that encloses the region.
  boundingBox = statsOfLocation.BoundingBox;

##  if size(statsOfLocation.BoundingBox, 1) > 1
##    boundingBox = statsOfLocation.BoundingBox(1);
##  elseif size(statsOfLocation.BoundingBox, 1) = 1
##    boundingBox = statsOfLocation.BoundingBox;
##  end
  longAxis_bb = boundingBox(3); ##long boundary of the rectangle
  shortAxis_bb = boundingBox(4); ##short boundary of the rectangle
  shapeIndex_bb = shortAxis_bb / longAxis_bb;
  boundingVars = [longAxis_bb, shortAxis_bb, shapeIndex_bb];

  fprintf(1,'Shape index is: %g \n',shapeIndex_bb);
  cell_K2M = sprintf( 'K%s:M%s',num2str(k+1),num2str(k+1));
  xlswrite('Eccentricity.xlsx', boundingVars, 'valuesFromMatlab' , cell_K2M);
end

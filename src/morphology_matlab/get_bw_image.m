function [BW_image] = get_bw_image(input_image, bw_output_folder)
  %This function gets RGB image and converts them to BW, and saves them. Will be used in loop
  %Inputs:
  %input_image: Input image as RGB
  %bw_output_folder: The folder to save BW images
  %Output:
  %BW_image: This function returns the BW image for another calculations.
  if !exist('bw_output_folder', 'var')
    writing_bw_condution = 0;
  else
    writing_bw_condution = 1;
    BWFolder = bw_output_folder;
  end

  writing_bw_condution = logical(writing_bw_condution);
  %This is necessary for Octave. Matlab does not need it.
  if exist('OCTAVE_VERSION', 'builtin') ~= 0
    pkg load image
    pkg load io
  end

  ##checks if necessary folders exist, if not, creates a new one.
  if writing_bw_condution
    if ~isfile(input_image)
      sprintf('Error: The input image does not exist:\n%s');
    end
    if !isfolder(BWFolder)
      fprintf(1, 'BW folder is being created!\n');
      mkdir(BWFolder);
    end
  end
  ##Up to next comment, reads the input photos.
  fullFileName = input_image; %path of Photos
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

  BW_image = im2bw(gray, threshold); %gray to BW convertion
  BW_image = bwareaopen(BW_image, (imHeight * imWidth) / 100); %Removes small white pixel groups.
  BW_image = imfill(BW_image, 'holes'); %Fills small black pixel groups

  ##Stats of Orientation. It is done earlier, because of having parameters of rotated image.
  statsOfOrientation = regionprops(BW_image,...
  'Orientation');%The angle between the x-axis and the major axis of the ellipse that has the same
  %normalized second central moments as the object (value in degrees between -90 and 90).
  BW_image = imrotate(BW_image, -max(statsOfOrientation.Orientation), 'nearest','crop');

  if writing_bw_condution
    fprintf(1, 'BW image is being saved!\n');
    [~ , file_name, file_extention] = fileparts(fullFileName);
    BW_fullFileName = fullfile(BWFolder, strcat(file_name,'.', file_extention));
    imwrite(BW_image, BW_fullFileName);
  end
end

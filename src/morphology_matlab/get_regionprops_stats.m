function [stats, stats_of_location] = get_regionprops_stats(BW_image)
  %% Compute regionprops morphometric statistics for segmented egg images
  %This function extract the parameters. stats and stats_of_location are different. stats_of_location elements are array.
  %Inputs:
  %BW_image: BW Image as input.
  %Outputs:
  %stats: Area, Eccentricity, Extent, FilledArea, MajorAxisLength, MinorAxisLength, Perimeter
  %stats_of_location: BoundingBox, Centroid, Extrema
  if exist('OCTAVE_VERSION', 'builtin') ~= 0
    pkg load image
    pkg load io
  end

  [imHeight, imWidth, ~ ] = size(BW_image); %We will use some area & size operations.

  ##Gets locational info. These attributes are seperated from stats,
  ##because these consist matrix. See the explanations: https://www.mathworks.com/help/images/ref/regionprops.html
  stats_of_location = regionprops(BW_image,...
  'BoundingBox', ... %The smallest rectangle that encloses the region.
  'Centroid', %The coordinates for the region centre of mass.
  'Extrema'); %Extrema points of the shape.
  if length(stats_of_location) > 1
    stats_of_location = stats_of_location(1);
  end

  stats = regionprops(BW_image,...
  'Area',... %The number of pixels in the region.
  'Eccentricity', ... %The eccentricity of the ellipse that has the same normalized second central moments as the region
  'Extent',... %The area of the object divided by the area of the bounding box.
  'MajorAxisLength',...%The length of the major axis of the ellipse that has the same normalized second central moments as the object.
  'MinorAxisLength',...%The length of the minor axis of the ellipse that has the same normalized second central moments as the object.
  'Perimeter');%The length of the boundary of the object.
  if length(stats) > 1
    stats = stats(1); %If the image has more then one pixel cluster, takes the first one.
  end

  boundingBox = int64(stats_of_location.BoundingBox);
  boundingBox_x = boundingBox(1); % x coordinate of top left corner
  boundingBox_y = boundingBox(2); % y coordinate of top left corner
  boundingBox_long = boundingBox(3); %long boundary of the rectangle
  boundingBox_short = boundingBox(4); %short boundary of the rectangle

  %---------------------------------------------------------%
  area_of_ellipse = boundingBox_long * boundingBox_short * pi / 4;

  %---------------------------------------------------------%

  %%%% Now with extrema points
  %extrema = transpose(stats_of_location.Extrema);
  %top_point = [(extrema(1) + extrema(3))/2 (extrema(2) + extrema(4))/2];
  %right_point = [(extrema(5) + extrema(7))/2 (extrema(6) + extrema(8))/2];
  %bottom_point = [(extrema(9) + extrema(11))/2 (extrema(10) + extrema(12))/2];
  %left_point = [(extrema(13) + extrema(15))/2 (extrema(14) + extrema(16))/2];

  extrema = stats_of_location.Extrema;
  E_X = int64((extrema(1) + extrema(2) + extrema(5) + extrema(6)) / 4); %x coordinate of E point in geometry.jpg
  left_side = BW_image(boundingBox_y : boundingBox_y + boundingBox_short , ...
  boundingBox_x : E_X);
  right_side = BW_image(boundingBox_y : boundingBox_y + boundingBox_short , ...
  E_X : boundingBox_x + boundingBox_long);
  area_of_left_side = sum(sum(left_side));
  area_of_right_side = sum(sum(right_side));

  ratio_of_left_right_areas = area_of_left_side / area_of_right_side;
  difference_of_right_left_areas= area_of_right_side - area_of_left_side;
  ratio_of_axis_as_left_all = double(E_X - boundingBox_x) / double(boundingBox_long); %|AE| / |EB|
  ratio_of_egg_and_ellipse_areas = double(stats.Area) / double(area_of_ellipse);

  stats = setfield(stats, 'Shape_Index_RP', stats.MinorAxisLength / stats.MajorAxisLength); % Shape Index (RP) is added to stats struct
  stats = setfield(stats, 'Circularity', (4 * stats.Area * pi ) / ((stats.Perimeter)^2));
  stats = setfield(stats, 'ratio_of_left_right_areas', ratio_of_left_right_areas);
  stats = setfield(stats, 'difference_of_right_left_areas', difference_of_right_left_areas);
  stats = setfield(stats, 'ratio_of_egg_and_ellipse_areas', ratio_of_egg_and_ellipse_areas);
  stats = setfield(stats, 'ratio_of_axis_as_left_all', ratio_of_axis_as_left_all);


end

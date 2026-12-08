%%Will be converted to a function!!
pkg load image;
pkg load io;

close all;
clear all;
clc;
clearvars;

photoFolder = "Photos_try";
photoPath = fullfile(photoFolder, "10.jpg");

im = imread(photoPath);

imgr = rgb2gray(im);
imgr = imsharpen(imgr, "Radius",5,"Amount",0); %To get sharper images. May need more work.
thresh = graythresh(imgr);
imbw = im2bw(imgr,thresh-0.15);
imbw = bwareaopen(imbw, 50000);
imbw = imfill(imbw,'holes');

%Stats of Orientation. It is done earlier, because of having parameters of rotated image.
statsOfOrientation = regionprops(imbw,...
'Orientation');%The angle between the x-axis and the major axis of the ellipse that has the same
%normalized second central moments as the object (value in degrees between -90 and 90).
imbw = imrotate(imbw, -max(statsOfOrientation.Orientation), 'nearest','crop');
imbw_as_double = double(imbw);
im3cha = 255 * repmat(uint8(imbw), 1, 1, 3); %BW image is converted to 3 channel image, to draw colorful ellipse

stats = regionprops(imbw,"Area","MajorAxisLength","MinorAxisLength", "Centroid", "BoundingBox");
area = stats.Area;
centroid = stats.Centroid;
majorAxis = stats.MajorAxisLength;
minorAxis = stats.MinorAxisLength;
boundingBox = stats.BoundingBox;
boundingBox_x = boundingBox(1); % x coordinate of top left corner
boundingBox_y = boundingBox(2); % y coordinate of top left corner
boundingBox_long = boundingBox(3); %long boundary of the rectangle
boundingBox_short = boundingBox(4); %short boundary of the rectangle

left_side = imbw(int64(boundingBox_y) : ...
int64(boundingBox_y) + int64(boundingBox_short) , ...
int64(boundingBox_x) : ...
int64(boundingBox_x) + int64(boundingBox_long / 2));
right_side = imbw(int64(boundingBox_y) : ...
int64(boundingBox_y) + int64(boundingBox_short) , ...
int64(boundingBox_x) + int64(boundingBox_long / 2) : ...
int64(boundingBox_x) + int64(boundingBox_long));

areaOfEllipse = boundingBox_long * boundingBox_short * pi / 4;
ratioOfEggArea2EllipseArea = area / areaOfEllipse;
ratioOfRightLeftSides = sum(sum(right_side)) / sum(sum(left_side));

t = linspace(0,2 * pi);
rp_e_la = majorAxis / 2; %regionprops ellipse long axis
rp_e_sa = minorAxis / 2;     %regionprops ellipse short axis
x_rp_e = rp_e_la * cos(t) + centroid(1); % x of regionprops ellipse
y_rp_e = rp_e_sa * sin(t) + centroid(2); % y of regionprops ellipse
bb_e_la = boundingBox_long / 2; %boundary box ellipse long axis
bb_e_sa = boundingBox_short / 2; %boundary box ellipse short axis
x_bb_e = bb_e_la * cos(t) + boundingBox_x + bb_e_la;
y_bb_e = bb_e_sa * sin(t) + boundingBox_y + bb_e_sa;

fig = figure;
imshow(im3cha);
hold on;
plot(x_bb_e,y_bb_e,'r','LineWidth',2);
%plot(x_rp_e,y_rp_e,'r','LineWidth',2);
hold on;
plot(boundingBox_x + bb_e_la, boundingBox_y + bb_e_sa,'r','LineWidth', 2);
%plot(centroid(1),centroid(2),'r','LineWidth',2);
saveas(fig, "trial.jpg");
hold off;


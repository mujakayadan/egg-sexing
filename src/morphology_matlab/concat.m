##GNU Octave 7.1.0 x64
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
input_images = 'Photos_try'; %Image folder which includes the source images.

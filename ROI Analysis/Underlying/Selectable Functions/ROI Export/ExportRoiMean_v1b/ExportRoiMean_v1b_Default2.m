%=========================================================
% 
%=========================================================

function [default] = ExportRoiMean_v1b_Default2(SCRPTPATHS)

m = 1;
default{m,1}.entrytype = 'Choose';
default{m,1}.labelstr = 'Type';
default{m,1}.entrystr = 'Abs';
default{m,1}.options = {'Real','Imag','Abs'};
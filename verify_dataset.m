function verify_dataset(source_dir)
%VERIFY_DATASET Recalculate the published metrics from saved measurements and solutions.
% Optional source_dir contains cameraman.tif, coins.png and fabric.png.
% The default resolves each example by name on the MATLAB path.
if nargin<1,source_dir='';end
base=fileparts(mfilename('fullpath'));
old=path;restore=onCleanup(@()path(old));
addpath(fullfile(base,'hardware'),fullfile(base,'benchmarks'),fullfile(base,'images'));
check_benchmarks();
check_hardware();
check_images(source_dir);
fprintf('Checked saved trajectories, signal statistics and image metrics.\n');
end

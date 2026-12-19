function [clean,b,U0,x,lambda,cfg]=load_image_case(id,source_dir)
%LOAD_IMAGE_CASE Recover unmodified primal estimates and multipliers from stored data.
% id: 'synthetic', 'cameraman', 'coins' or 'fabric'. Optional source_dir holds
% the three unmodified example files from a local MATLAB installation.
if nargin<2, source_dir=''; end
root=fileparts(mfilename('fullpath'));
old=path; restore=onCleanup(@()path(old)); addpath(fullfile(root,'core'));
cfg=jsondecode(fileread(fullfile(root,'config.json')));
data=load(fullfile(root,'endpoints.mat'));
id=string(id);
if id=="synthetic"
    clean=data.synthetic_clean;
    noise=data.noise8;
else
    sources=readtable(fullfile(root,'sources.csv'),'TextType','string');
    s=sources(sources.image==id,:);
    assert(height(s)==1,'Unrecognized image identifier.');
    if strlength(source_dir)==0
        file=which(char(s.filename));
    else
        file=fullfile(source_dir,s.filename);
    end
    assert(~isempty(file) && isfile(file),'Local example %s is required.',s.filename);
    assert(strcmpi(pilot_sha256(file),s.sha256),'Source hash differs for %s.',s.filename);
    pixels=imread(file);
    assert(isa(pixels,'uint8') && isequal(size(pixels,1:3),[s.height s.width s.channels]));
    if s.channels==3, pixels=rgb2gray(pixels);end
    clean=double(pixels(s.row_first:s.row_last,s.col_first:s.col_last))/255;
    noise=data.noise64;
end
cfg.image_size=size(clean);cfg.n=numel(clean);
b=clean(:)+noise(:);
x0=min(max(b,0),1);
U0=[x0;x0;zeros(2*cfg.n,1)];
x=struct('noisy',b);lambda=struct;
runs=readtable(fullfile(root,'runs.csv'),'TextType','string');
for method=["FISTA";"PG";runs.series(runs.image==id)].'
    key=method;
    if any(method==["FISTA","PG"]),key=id+"_"+method;end
    rec=data.(key);
    v=clean(:)+rec.error;
    if isfield(rec,'correction'),v=v+rec.correction;end
    x.(method)=v;
    if isfield(rec,'lambda'),lambda.(method)=rec.lambda;end
end
end

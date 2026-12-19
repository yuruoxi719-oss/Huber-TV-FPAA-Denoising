function row=calculate_metrics(x,clean,b,xref,cfg)
% Raw estimates and observations use unit peak intensity and dynamic range.
a=reshape(x,size(clean));
mse=mean((a-clean).^2,'all');
psnr_db=10*log10(cfg.peak_intensity^2/mse);
ssim_value=ssim(a,clean,'DynamicRange',cfg.peak_intensity,'Radius',cfg.ssim_radius, ...
    'Exponents',cfg.ssim_exponents(:).','RegularizationConstants',cfg.ssim_constants(:).');
[h,g]=planA_objective(x,b,cfg);
ropt=norm(cfg.L*(x-min(max(x-g/cfg.L,0),1)),inf)/(1+norm(b,inf));
feas=max([0;-x;x-1]);
eref=norm(x-xref)/max(1,norm(xref));
row=[mse psnr_db ssim_value h ropt feas eref min(x) max(x)];
end

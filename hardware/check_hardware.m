function check_hardware()
% Reproduce the simulation and separate voltage statistics from original CSVs.
root=fileparts(mfilename('fullpath'));
stats=@(name)readtable(fullfile(root,'statistics',name),'TextType','string');
sim=stats('scalar_simulation.csv');
meas=stats('table2_states.csv');
a=readmatrix(fullfile(root,'simulation','scalar.csv'),'NumHeaderLines',1);
ch=[4 1 3 2];
for i=1:4
    u=a(:,1+ch(i)); w=u(end-sim.final_window_samples(i)+1:end);
    assert(numel(u)==sim.samples_total(i));
    actual=[mean(w),std(w),max(w)-min(w),u(end)];
    expected=[sim.final_window_mean(i),sim.final_window_std(i),sim.final_window_p2p(i),sim.terminal_value(i)];
    assert(max(abs(actual-expected))<1e-12);
    [t,v]=capture(fullfile(root,'measurements',"state_"+meas.signal(i)+".csv"));
    assert(abs(t(2)-meas.sample_increment_s(i))<1e-14);
    w=v(end-139:end);
    actual=[mean(w),std(w),max(w)-min(w),abs(mean(w)-meas.equilibrium_target_V(i))];
    assert(max(abs(actual-meas{i,6:9}))<1e-12);
    fprintf('%s: mean %.6f, sample SD %.6f, range %.6f V\n',meas.signal(i),actual(1:3));
end
assert(abs(norm(meas.absolute_deviation_V)-0.081259)<5e-7);
F=stats('time_fits.csv'); B=stats('table4_comparison.csv');
results=zeros(6,5);
for j=1:6
    file=fullfile(root,F.source_csv(j));
    if j<=3
        raw=readmatrix(file,'NumHeaderLines',1);
        t=raw(:,1); v=raw(:,2);
    else
        [t,v]=capture(file);
    end
    assert(numel(v)==F.samples(j) && all(diff(t)>0));
    detected=movmedian(v,5,'Endpoints','shrink');
    origin=find(detected>0.75,1);
    tau=t-t(origin);
    fit=tau>=0 & v>1 & v<=2;
    tf=tau(fit);vf=v(fit);
    logGuess=polyfit(tf,log(vf),1);
    k=fminsearch(@(rate) fitSse(rate,tf,vf),logGuess(1),optimset('Display','off','TolX',1e-10));
    [sse,C]=fitSse(k,tf,vf);
    r2=1-sse/sum((vf-mean(vf)).^2);
    rmse=sqrt(sse/numel(vf));
    nTail=max(1,round(0.10*numel(v)));
    platform=median(v(end-nTail+1:end));
    inBand=abs(detected-platform)<=0.1;
    suffixFraction=flipud(cumsum(flipud(inBand)))./(numel(v):-1:1)';
    plateau=find(tau>=0 & inBand & suffixFraction>=0.99,1);
    assert(origin-1==F.growth_index_zero_based(j) && plateau-1==F.plateau_index_zero_based(j));
    assert(nnz(fit)==F.fit_samples(j) && abs(tf(1)*1e6-F.fit_start_us(j))<1e-8 && abs(tf(end)*1e6-F.fit_end_us(j))<1e-8);
    results(j,:)=[k,r2,rmse,platform,tau(plateau)*1e6];
    ref=[F.k_eff_s_inv(j),F.R_squared(j),F.RMSE_V(j),F.platform_V(j),F.operational_plateau_onset_us(j)];
    assert(all(abs(results(j,:)-ref)<[1e-3 1e-8 1e-8 1e-10 1e-8]) && abs(C-F.fit_C_V(j))<1e-6);
    assert(abs(k/F.gain_G(j)-F.k_eff_over_G_s_inv(j))<2e-3);
    fprintf('%s: k = %.3f /s, R^2 = %.6f, RMSE = %.6f V, plateau %.6f V at %.3f us\n',F.capture(j),results(j,:));
end
m=mean(results(4:6,:),1);sd=std(results(4:6,:),0,1);
assert(all(abs([results(2,:);m;sd]-B{:,2:4}.') < [1e-3 1e-8 1e-8 1e-10 1e-8],'all'));
fprintf('Physical growth at G=0.8: mean %.3f /s, relative SD %.4f percent\n',m(1),100*sd(1)/m(1));
end

function [t,v]=capture(file)
lines=readlines(file);
fields=split(lines(2),',');
dt=str2double(fields(5));
a=readmatrix(file,'NumHeaderLines',2);
assert(isequal(a(:,1),(0:1399)'));
t=a(:,1)*dt;
v=a(:,2)-a(:,3);
end

function [sse,C]=fitSse(rate,t,v)
% Eliminate the linear coefficient for each trial rate.
e=exp(rate*t);
C=(v'*e)/(e'*e);
sse=sum((v-C*e).^2);
end

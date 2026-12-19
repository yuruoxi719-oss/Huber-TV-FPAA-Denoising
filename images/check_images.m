function check_images(source_dir)
%CHECK_IMAGES Compare stored diagnostics with metrics reconstructed from endpoints.
if nargin<1, source_dir='';end
root=fileparts(mfilename('fullpath'));
old=path; restore=onCleanup(@()path(old)); addpath(fullfile(root,'core'));
readcsv=@(name)readtable(fullfile(root,name),'TextType','string','TreatAsMissing','NA');
runs=readcsv('runs.csv'); A=readcsv('attainment.csv'); M=readcsv('metrics.csv');
cfg=jsondecode(fileread(fullfile(root,'config.json')));
assert(height(runs)==7 && height(A)==7 && isequal(A.series,runs.series));
grid=(cfg.tspan(1):cfg.sample_step:cfg.tspan(2))';
for j=1:height(runs)
    id=runs.series(j);
    T=readcsv(fullfile('traces',id+".csv"));
    assert(height(T)==runs.samples(j) && max(abs(T.model_time-grid))<1e-12);
    common=T.ropt<=cfg.common_ropt & T.feas<=cfg.feasibility_target;
    joint=T.ropt<=cfg.strict_ropt & T.feas<=cfg.feasibility_target & ...
          T.relative_reference_error<=cfg.relative_reference_target;
    first=find(joint,1); start=NaN; later=NaN;
    if ~isempty(first),later=sum(~joint(first:end));end
    if joint(end),start=grid(find([true;~joint(1:end-1)],1,'last'));end
    actual=[first_time(grid,common),first_time(grid,joint),start,later,...
            nnz(joint(1:end-1)&~joint(2:end)),max(T.feas)];
    target=A{j,2:7};
    assert(all(abs(actual-target)<1e-12 | (isnan(actual)&isnan(target))));
    Q=M(M.method==id,:);
    assert(height(Q)==1 && max(abs([Q.ropt Q.feas Q.relative_reference_error]- ...
           [T.ropt(end) T.feas(end) T.relative_reference_error(end)]))<1e-12);
    if id=="cameraman_exp",primary=T;end
    if id=="cameraman_tight",tight=T;end
    fprintf('%s: t_s = %.2f, RHS = %d, terminal r_opt = %.6g, r_feas = %.6g\n',...
        id,start,runs.rhs_calls(j),T.ropt(end),T.feas(end));
end
assert(isequal(runs.rhs_calls,[54141;13156;12883;844;5173;10799;59462]));
assert(abs(max(abs(primary.ropt-tight.ropt))-4.10e-8)<5e-11);
for id=["synthetic","cameraman","coins","fabric"]
    [clean,b,U0,x,lambda,cfg]=load_image_case(id,source_dir);
    assert(all(U0(1:cfg.n)==min(max(b,0),1)) && all(U0(2*cfg.n+1:end)==0));
    S=M(M.image==id,:);
    for j=1:height(S)
        method=S.method(j); v=x.(method);
        metrics=calculate_metrics(v,clean,b,x.FISTA,cfg);
        assert(all(abs(metrics-S{j,4:12})<1e-12.*max(1,abs(metrics))),...
            'Metric discrepancy for %s, %s.',id,method);
        if any(method==["FISTA","PG"])
            assert(metrics(5)<=cfg.reference_acceptance_ropt && metrics(6)<=cfg.reference_acceptance_feasibility);
        elseif method~="noisy"
            [~,g]=planA_objective(v,b,cfg);
            lam=lambda.(method);
            T=readcsv(fullfile('traces',method+".csv"));
            stationarity=norm(v-max(v-g-lam,0),inf);
            complementarity=norm(lam.*(v-1),inf);
            assert(abs(stationarity-T.kkt_stationarity(end))<1e-12 && ...
                   abs(complementarity-T.kkt_complementarity(end))<1e-12);
            if method=="cameraman_exp" || method=="cameraman_tight"
                assert(nnz(abs(v)<=cfg.activity_tolerance)==142 && nnz(abs(v-1)<=cfg.activity_tolerance)==4);
            elseif method=="coins_exp" || method=="fabric_exp"
                assert(all(abs(v)>cfg.activity_tolerance & abs(v-1)>cfg.activity_tolerance));
            end
            fprintf('%s: PSNR = %.4f dB, SSIM = %.6f\n',method,metrics(2),metrics(3));
        end
    end
    if id=="cameraman"
        rel=norm(x.cameraman_exp-x.cameraman_tight)/max(1,norm(x.cameraman_tight));
        assert(abs(rel-4.49e-12)<5e-15);
        fprintf('Cameraman tolerance comparison: relative endpoint difference %.6g, maximum r_opt difference %.6g\n',...
            rel,max(abs(primary.ropt-tight.ropt)));
    end
end
end
function t=first_time(grid,mask)
t=NaN;
if any(mask),t=grid(find(mask,1));end
end

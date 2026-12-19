function check_benchmarks()
%CHECK_BENCHMARKS Recalculate the errors for Figures 4-6 and 11 from saved samples.
% The comparison grids are separate from the ode45 output used in the plots.
folder = fileparts(mfilename('fullpath'));
getdata = @(name) readmatrix(fullfile(folder,name),'NumHeaderLines',1);

% Benchmark I. alpha = 1, delta = 0.8, RelTol = 1e-8, AbsTol = 1e-10.
target = [0,0,0,-1];
cases = {'zero','perturbed'};
expectedD = [3.94256793878611e-8,1.15081159157879e-8; ...
             8.86510584550856e-8,4.65455032973138e-8];
for j = 1:2
    basename = ['scalar_' cases{j}];
    a = getdata([basename '.csv']);
    b = getdata([basename '_comparison.csv']);
    assert(a(1,1)==0 && a(end,1)==10 && all(diff(a(:,1))>0));
    assert(all(a(1,2:5)==j-1) && max(abs(b(:,1)-(0:0.001:10)')) < 1e-12);
    X = a(:,2:5);
    EX = vecnorm(X-target,2,2);
    Eh = 0.005*X(:,1).^2;
    assert(max(abs(Eh-a(:,7))) < 1e-13);
    assert(max(abs(X(end,:)-b(end,2:5))) < 1e-13);
    D = vecnorm(b(:,2:5)-b(:,6:9),2,2);
    values = [max(D),sqrt(mean(D.^2))];
    assert(max(abs(values-expectedD(j,:))) < 1e-13);
    if j==1
        assert(all(X(:,1:3)==0,'all') && abs(EX(end)-1.74e-9) < 5e-12);
    else
        terminal = [-0.0020810,-0.0026366,0.0001096,-1.0026576];
        assert(all(abs(X(end,:)-terminal)<5e-8));
        assert(abs(EX(end)-4.28455e-3) < 5e-9 && abs(Eh(end)-2.16532e-8) < 5e-14);
        step = diff(b(b(:,1)>=7,2:5),1,1);
        assert(all(step(:,3)<=0) && all(any(step(:,[1,2,4])>0,1)) ...
            && all(any(step(:,[1,2,4])<0,1)));
    end
    fprintf('Benchmark I (%s), t=10: E_X=%.9g, E_h=%.9g, D2 max=%.9g, D2 RMS=%.9g\n', ...
        cases{j},EX(end),Eh(end),values(1),values(2));
end

% Each group of three rows reports the primary ode15s run and two refinements.
tol = readtable(fullfile(folder,'scalar_ode15s_tolerances.csv'));
assert(isequal(tol.RelTol,repmat([1e-8;1e-9;1e-10],2,1)));
assert(isequal(tol.AbsTol,repmat([1e-10;1e-11;1e-12],2,1)));
assert(max(abs(vecnorm(tol{:,4:7}-target,2,2)-tol.E_X_T)) < 1e-13);
assert(max(abs(0.005*tol.x_T.^2-tol.E_h_T)) < 1e-18);

% Benchmark II. alpha = 1, delta = 1.5, RelTol = 1e-6, AbsTol = 1e-9.
a = getdata('two_dimensional.csv');
b = getdata('two_dimensional_comparison.csv');
assert(a(1,1)==0 && a(end,1)==6 && all(diff(a(:,1))>0));
assert(all(a(1,2:7)==0) && max(abs(b(:,1)-(0:0.001:6)')) < 1e-12);
S = a(:,2:7);
target = [-2,1,-2,1,0,-3];
Ex = norm(S(end,1:2)-target(1:2));
ES = norm(S(end,:)-target);
Eh = 0.05*(S(end,1)+2)^2 + 0.005*(S(end,2)-1)^2;
assert(all(sum(S(:,1:2),2)<2) && all(S(:,5)==0) && all(S(:,6)<=0));
assert(abs(Ex-3.60461e-2)<5e-8 && abs(ES-7.24369e-2)<5e-8);
assert(abs(Eh-3.77836e-5)<5e-11);
D = vecnorm(b(:,2:7),2,2);
assert(max(abs(D-b(:,8)))<1e-15 && abs(max(D)-2.81576e-5)<5e-11);
fprintf('Benchmark II, t=6: E_x=%.9g, E_h=%.9g, E_S=%.9g, D2 max=%.9g\n', ...
    Ex,Eh,ES,max(D));
end

function T = statistical_analysis(b,p,freq,alpha)
% Exploratory epoch-level tests; adjacent epochs are not independent.
n = numel(freq); pv = nan(n,1);
for k = 1:n
    a = b(:,k); d = p(:,k);
    a = a(isfinite(a)); d = d(isfinite(d));
    if numel(a)>=2 && numel(d)>=2
        [~,pv(k)] = ttest2(a,d,'Vartype','unequal');
    end
end
q = nan(n,1); ix = find(isfinite(pv));
[s,order] = sort(pv(ix)); m = numel(s);
if m>0
    adj = s.*m./(1:m)';
    adj = flipud(cummin(flipud(adj)));
    q(ix(order)) = min(adj,1);
end
mb = mean(b,1,'omitnan')'; mp = mean(p,1,'omitnan')';
sb = std(b,0,1,'omitnan')'./sqrt(sum(isfinite(b),1)');
sp = std(p,0,1,'omitnan')'./sqrt(sum(isfinite(p),1)');
T = table(freq(:),mb,mp,mp-mb,sb,sp,pv,q,q<alpha, ...
    'VariableNames',{'Hz','Baseline','Preictal','Difference','BaselineSEM','PreictalSEM','p','q','FDRFlag'});

T.BaselineN = sum(isfinite(b),1)';
T.PreictalN = sum(isfinite(p),1)';
end

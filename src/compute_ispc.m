function v = compute_ispc(a,b)
assert(isequal(size(a),size(b)),'Phase array sizes differ.');
u = exp(1i*(angle(a)-angle(b)));
u(abs(a)==0 | abs(b)==0) = NaN;
v = abs(mean(u,2,'omitnan'));
end

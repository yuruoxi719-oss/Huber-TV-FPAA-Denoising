function value=pilot_sha256(path)
f=fopen(path,'rb');assert(f>=0,'Cannot read hash input.');c=onCleanup(@()fclose(f));
md=java.security.MessageDigest.getInstance('SHA-256');
while ~feof(f),md.update(fread(f,1024*1024,'*uint8'));end
value=lower(reshape(dec2hex(typecast(md.digest(),'uint8'),2).',1,[]));
end

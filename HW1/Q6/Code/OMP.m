function [image, im_vec]=OMP(y, phi)
    image_size = 32;
    
    % Create DCT dictionary
    psi = dctmtx(image_size^2);
    psi=normc(psi);
    
    
    A=phi*psi;
    r=y;
    
    theta=zeros(image_size^2,1);
    T=[];
    i=0;
    
    while (norm(r)^2>0.000001)
        [~,j]=max(abs(r'*A./vecnorm(A)));
        T=union(T,j);
        i=i+1;
        theta(T)=pinv(A(:,T))*y;
        r=y-A(:,T)*theta(T);
    end
    
    im_vec=psi*theta;
    image=reshape(im_vec, [image_size, image_size]);
    image=(image-ones(32).*min(image,[],"all"));
    image=uint8(image./max(image,[],"all").*255);
end
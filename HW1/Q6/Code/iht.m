function [image, im_vec]=iht(y,phi,k)
    image_size = 32;
    
    % Create DCT dictionary
    psi = dctmtx(image_size^2);
    psi=normc(psi);
    
    x=zeros(1024,1);
    i=0;
    phi=phi*psi;
    %phi=phi./(norm(phi));

    while (norm(y-phi*x)^2>1e-10 && i<50000)
        i=i+1;
        x=Hs(x+phi'*(y-phi*x),k); %Equation given in the paper
    end
    
    im_vec=psi*x;
    image=reshape(im_vec, [image_size, image_size]);
    image=(image-ones(32).*min(image,[],"all"));
    image=uint8(image./max(image,[],"all").*255);
    
end
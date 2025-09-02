function X=OMP(y, A, U,im_x,im_y)
    [x_dim,y_dim]=size(A);
    n_frames=y_dim/(im_x*im_y);
    imv = im_x*im_y;
    
    r=y;
    
    theta=zeros(y_dim,1);
    T=[];
    i=0;
    X=zeros(im_x,im_y,n_frames);
    while (norm(r)^2>0.01)
        [~,j]=max(abs(r'*A./vecnorm(A)));
        T=union(T,j);
        i=i+1;
        theta(T)=pinv(A(:,T))*y;
        r=y-A(:,T)*theta(T);
    end

    for i=1:n_frames
        X(:,:,i)=reshape(U*theta(1+imv*(i-1):imv+imv*(i-1)),im_x,im_y);
    end

end
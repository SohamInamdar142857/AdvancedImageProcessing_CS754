function haar_reconstruct(x)

    Level=log2(64);
    H=[1];
    NC=1/sqrt(2);
    LP=[1 1]; 
    HP=[1 -1];
    for i=1:Level
     H=NC*[kron(H,LP);kron(eye(size(H)),HP)];
    end
    H1=H;
    H2=H;
    H3=H;
    H1=normc(H1);
    H2=normc(H2);
    H3=normc(H3);
    H=H1*H2*H3;
    
    
    % x=im2double(imread("..\..\barbara256.png"));
    % Here, we need to find theta in the equation y=psi*theta
    % take few max(abs()) and select those indices in theta to make it sparse
    [x_dim,y_dim]=size(x);
    
    % In y=x+n, y and x both have size of im1
    % thus, psi has dim=x_dim x x_dim and theta has dim= x_dim x y_dim
    % will be applying ista on ||y-psi*theta||
    
    %psi=normc(psi);
    phi=randn(32,64);
    % phi = phi ./ norm(phi);
    A=phi*H;
    %alpha=eigs(A'*A,1);
    % i=0;
    x_obtained=zeros(size(x));
    counter=zeros(size(x));
    theta_k_1=ones(64,1);
    alpha=eigs(A'*A,1);
    for patchx=1:256-7
        for patchy=1:256-7
            x_temp=x(patchx:patchx+7, patchy:patchy+7);
            x_theo=x_temp(:);
            y=phi*x_theo;
        
            theta_k=2*ones(64,1);
            i=0;
            while (norm(theta_k_1-theta_k)>1e-3)
                theta_k=theta_k_1;
                theta_k_1=soft(theta_k+A'*(y-A*theta_k)./alpha, 1/2/alpha.*ones(size(theta_k)));
                % theta_k_1=theta_k+A'*(y-A*theta_k)./alpha;
                i=i+1;
                if (mod(i, 100)==0)
                    disp([patchx, patchy]);
                    % norm(theta_k_1-theta_k)
    
                end
            end
            
            x_obtained(patchx:patchx+7, patchy:patchy+7)=x_obtained(patchx:patchx+7, patchy:patchy+7)+reshape(H*theta_k, [8,8]);
            counter(patchx:patchx+7, patchy:patchy+7)=counter(patchx:patchx+7, patchy:patchy+7)+ones(8,8);
        end
    end
    x_obtained=x_obtained./counter;
    
    
    rmse=norm(x-x_obtained)/norm(x)
    
    im_new=x_obtained;
    im_new=im_new-ones(x_dim, y_dim).*min(min(im_new));
    im_new=uint8(im_new*255/max(max(im_new)));
    figure;
    imshow(im_new);

end
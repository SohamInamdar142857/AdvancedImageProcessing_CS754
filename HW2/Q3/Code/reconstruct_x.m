function reconstruct_x(x)
    
    % Here, we need to find theta in the equation y=psi*theta
    % take few max(abs()) and select those indices in theta to make it sparse
    [x_dim,y_dim]=size(x);
    
    % In y=x+n, y and x both have size of im1
    % thus, psi has dim=x_dim x x_dim and theta has dim= x_dim x y_dim
    % will be applying ista on ||y-psi*theta||
    U=kron(dctmtx(8)',dctmtx(8)');
    %psi=normc(psi);
    phi=randn(32,64);
    % phi = phi ./ norm(phi);
    A=phi*U;
    alpha=eigs(A'*A,1);
    % i=0;
    x_obtained=zeros(size(x));
    counter=zeros(size(x));
    theta_k_1=ones(64,1);
    
    
    for patchx=1:256-7
        for patchy=1:256-7
            x_temp=x(patchx:patchx+7, patchy:patchy+7);
            x_theo=x_temp(:);
            y=phi*x_theo;
        
            theta_k=2*ones(64,1);
            % i=0;
            while (norm(theta_k_1-theta_k)>1e-5)
                theta_k=theta_k_1;
                theta_k_1=soft(theta_k+A'*(y-A*theta_k)./alpha, 1/2/alpha.*ones(size(theta_k)));
                % theta_k_1=theta_k+A'*(y-A*theta_k)./alpha;
                % i=i+1;
                % if (mod(i, 100)==0)
                %     disp([patchx, patchy]);
                %     % norm(theta_k_1-theta_k)
                % 
                % end
            end
            
            x_obtained(patchx:patchx+7, patchy:patchy+7)=x_obtained(patchx:patchx+7, patchy:patchy+7)+reshape(U*theta_k, [8,8]);
            counter(patchx:patchx+7, patchy:patchy+7)=counter(patchx:patchx+7, patchy:patchy+7)+ones(8,8);
        end
    end
    x_obtained=x_obtained./counter;
    
    
    rmse=norm(x-x_obtained)/norm(x)
    
    im_new=x_obtained;
    im_new=im_new-ones(x_dim, y_dim).*min(min(im_new));
    im_new=uint8(im_new*255/max(max(im_new)));
    figure;
    imshow(x_obtained);
    
    



end
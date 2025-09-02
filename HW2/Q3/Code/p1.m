x=im2double(imread("..\..\barbara256.png"));

sigma1=4;

y=x+2/255*randn(size(x));
figure;
imshow(y);
% Here, we need to find theta in the equation y=psi*theta
% take few max(abs()) and select those indices in theta to make it sparse
[x_dim,y_dim]=size(x);

% In y=x+n, y and x both have size of im1
% thus, psi has dim=x_dim x x_dim and theta has dim= x_dim x y_dim
% will be applying ista on ||y-psi*theta||

psi = dctmtx(64);
%psi=normc(psi);
phi=randn(64,64);
% phi = phi ./ norm(phi);
A=phi*psi;
alpha=eigs(A'*A,1);
i=0;
x_obtained=zeros(size(x));
counter=zeros(size(x));
theta_k_1=ones(64,1);


for patchx=1:256-7
    for patchy=1:256-7
        x_temp=y(patchx:patchx+7, patchy:patchy+7);
        x_theo=x_temp(:);
            
        theta_k=2*ones(64,1);
        % i=0;
        while (norm(theta_k_1-theta_k)>1e-4)
            theta_k=theta_k_1;
            theta_k_1=soft(theta_k+A'*(x_theo-A*theta_k)./alpha, 1/2/alpha.*ones(size(theta_k)));
            % theta_k_1=theta_k+A'*(y-A*theta_k)./alpha;
            % i=i+1;
            if (mod(i, 100)==0)
                disp([patchx, patchy]);
                % norm(theta_k_1-theta_k)

            end
        end
        [vals, index] = sort(abs(theta_k(:)), 'descend');
        selected_index = index(1:uint32(0.5*64));
        theta_new = 0 * theta_k;   %same size and type but all 0
        theta_new(selected_index) = theta_k(selected_index);
        x_obtained(patchx:patchx+7, patchy:patchy+7)=x_obtained(patchx:patchx+7, patchy:patchy+7)+reshape(A*theta_new, [8,8]);
        counter(patchx:patchx+7, patchy:patchy+7)=counter(patchx:patchx+7, patchy:patchy+7)+ones(8,8);
    end
end
x_obtained=x_obtained./counter;

%theta_new=theta_k;
% [vals, index] = sort(abs(theta_k(:)), 'descend');
% selected_index = index(1:uint32(x_dim*y_dim));
% theta_new = 0 * theta_k;   %same size and type but all 0
% theta_new(selected_index) = theta_k(selected_index);
im_new=x_obtained;
rmse=norm(y-x_obtained)/norm(y)
rmse=norm(x-x_obtained)/norm(x)
% im_new=phi*psi*theta_new;
im_new=im_new-ones(x_dim, y_dim).*min(min(im_new));
im_new=uint8(im_new*255/max(max(im_new)));
figure;
imshow(im_new);





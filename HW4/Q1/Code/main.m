
% Set image size
image_size = 500;
n=image_size;
m=300;
lambda = [0.0001, 0.0005, 0.001, 0.005, 0.01, 0.05, 0.1, 0.5, 1, 2, 5, 10, 15, 20, 30, 50, 100];
lg=1;
z1=cell(1,2*4);
z2=cell(1,2*4);
for k=5:5:20
    

    
    % Generate random indices for k basis vectors
    selected_indices = randperm(image_size, k);
    
    % Generate 2D DCT basis vectors
    psi = (dctmtx(image_size));
    
    %Generating the coefficient matrix
    theta = unifrnd(0,1000,[n,1]);    
    theta(setdiff(1:image_size, selected_indices),1)=0;
    
    x=psi*theta;
    
    phi=(randi(2,m,n)-1.5).*(2/sqrt(m));
    
    y=phi*x;
    sigma=0.025*sum(abs(y))/m;
    y=y+sigma*randn(size(y));
    train_set_i=randperm(m,0.9*m);
    val_set_i=setdiff(1:m, train_set_i);
    
    y_train=y(train_set_i,:);
    y_val=y(val_set_i, :);
    phi_train=phi(train_set_i,:);     
    phi_val=phi(val_set_i,:);     
    
    A=phi_train*psi;
    alpha=eigs(A'*A,1);
    
    theta_k_1=ones(n,1);
    
    
    
    for j=1:size(lambda,2)
        theta_k=2*ones(n,1);
    
        while (norm(theta_k_1-theta_k)>1e-3)
            theta_k=theta_k_1;
            theta_k_1=soft(theta_k+A'*(y_train-A*theta_k)./alpha, lambda(j)/2/alpha.*ones(size(theta_k)));
            
            
        end
        VE(j)=sum((y_val-phi_val*psi*theta_k).^2)/size(y_val,1);
        rmse(j)=norm(psi*theta_k-x)/norm(x);
        % When Train and validate are same
        TE(j)=sum((y_train-phi_train*psi*theta_k).^2)/size(y_train,1);
        morozov(j)=abs(norm((y-phi*psi*theta_k)).^2-m*sigma^2);
    end

    [M,I]=min(VE);
    disp(M);
    disp(lambda(I));

    [M,I]=min(rmse);
    disp(M);
    disp(lambda(I));

    [M,I]=min(TE);
    disp(M);
    disp(lambda(I));

    [M,I]=min(morozov);
    disp(M);
    disp(lambda(I));

    figure(1);
    semilogy(log10(lambda), VE, log10(lambda), rmse);
    z1{lg}=sprintf('VE: %d', k);
    z1{lg+1}=sprintf('RMSE: %d', k);
    hold on

    figure(2);
    semilogy(log10(lambda), TE);
    hold on

    figure(3);
    semilogy(log10(lambda), morozov, log10(lambda), rmse);
    z2{lg}=sprintf('Morozov: %d', k);
    z2{lg+1}=sprintf('RMSE: %d', k);
    hold on
    lg=lg+2;
end
figure(1);
xlabel('Log of all lambda');
ylabel('Error in log scale');
title('Variation of VE and RMSE with lambda for different ||\theta||_0');
legend(z1);
hold off

figure(2);
legend(string(5:5:20));
xlabel('Log of all lambda');
ylabel('Training error');
title('Variation of TE with lambda for different ||\theta||_0 (for part2)');
hold off

figure(3);
xlabel('Log of all lambda');
ylabel('Morozov and RMSE');
title('Variation of Morozov and RMSE with lambda (for part e)');
legend(z2);
hold off

function out=soft(y,l)
    [m,n]=size(y);
    out=zeros(size(y));
    for i=1:m
        for j=1:n
            if y(i,j)>l(i,j)
                out(i,j)=y(i,j)-l(i,j);
            elseif y(i,j)<-l(i,j)
                out(i,j)=y(i,j)+l(i,j);
            else
                out(i,j)=0;
            end
        end
    end
end
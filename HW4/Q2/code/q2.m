%CS754-HW4 q2

%Constants
n=200; %Size of matrix

%Cross validation
tau_arr=[1e1, 1e2, 1e3, 5e3, 1e4, 5e4, 1e5];
rank_cv=10;
n_elements=0.4*n*n;
rmse_arr=zeros(size(tau_arr));
for idx_tau=1:size(tau_arr, 2)
    X_cv=create_rand_matrix(n, rank_cv);
    [M_train, M_val, P_train, P_val]=cross_validate(X_cv, n_elements);
    X_hat_cv=SVT(M_train, P_train, tau_arr(idx_tau), 1);
    rmse_arr(idx_tau)=norm(M_val-P_val.*X_hat_cv, "fro")/sum(P_val, "all");
end
[~,min_idx]=min(rmse_arr);
disp(["Optimal value of tau using cross validation is:", tau_arr(min_idx)]);
%Optimal value of tau is 5e3
%Now we plot rmse vs tau graph

figure(1);
grid on
semilogx(tau_arr, rmse_arr);
xlabel('Tau');
ylabel('Validation Error (RMSE)');
title('Cross Validation');
hold off

%Array consisting of values of r
r_arr=[1, 2, 3, 5, 10, 15, 20, 25, 50];
%m=fn^2
f_arr=[0.05, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8];
rmse_mat=zeros(size(r_arr,2), size(f_arr,2));

for idx_r=1:size(r_arr,2)
    %Random matrix of rank r
    X=create_rand_matrix(n,r_arr(idx_r));
    for idx_f=1:size(f_arr,2)
        %Sample m=fn^2 entries from X
        m=f_arr(idx_f)*n*n;
        support_set=get_support_set(X,m);
        P=get_mask_matrix(X, support_set);
        X_samp=P.*X;
        M=add_noise(X_samp, 0.02);
        X_hat=SVT(M, P, 5e3, 1);
        rmse_mat(idx_r, idx_f)=(norm(X-X_hat, "fro"))/(norm(X, "fro"));
        %Noisy incomplete matrix M has been created
    end
end

figure(2);
rmse_color_plot = pcolor(f_arr*n*n, r_arr, rmse_mat);
set(rmse_color_plot, 'EdgeColor', 'none');
colorbar();
%colormap('gray');
title('Variation of RMSE with r and m');
ylabel('Rank(r)');
xlabel('Number of Measurements(m)');
hold off


%To create this, we use A=USV^T
function rand_matrix=create_rand_matrix(N, r)
    mat=random("Uniform",0,100,[N,N]);
    [U,S,V]=svd(mat);
    for i=r+1:N
        S(i,i)=0;
    end
    rand_matrix=U*S*V';
end

%Add noise to matrix
function noisy_matrix=add_noise(matrix, alpha)
    %M,N dimensions of matrix
    %alpha is the multiplication factor
    sigma=((alpha*sum(abs(matrix(:))))/(size(matrix,1)*size(matrix,2)));
    noise=sigma*randn(size(matrix));
    noisy_matrix=matrix+noise;
end

%Create mask matrix given a set of indices 
function mask_matrix=get_mask_matrix(matrix, nums)
    mask_matrix=zeros(size(matrix));
    for idx=1:size(nums,2)
        q=floor(nums(idx)/size(matrix,1));
        rem=mod(nums(idx), size(matrix,1));
        %Calculate row no.
        %Calculate col no.
        if (rem==0)
            row=q;
            col=size(matrix,1);
        else
            row=q+1;
            col=rem;
        end
        %disp(row);
        %disp(col);
        mask_matrix(row,col)=1;
    end
end
   
%Generate a set of indices uniformly at random
function support_set=get_support_set(matrix, n_samples)
    tot_entries=size(matrix, 1)*size(matrix, 2);
    %Choose m=fn^2 unique integers from 1 to n^2
    %Matrix elements are numbered 1 to n^2 
    support_set=randperm(tot_entries, n_samples);
end

%SVT algorithm
function reconst_matrix=SVT(M, P_omega, tau, delta)
    %M is the incomplete matrix, tau is the regularization parameter
    Y_curr=zeros(size(M));
    phi_curr=zeros(size(M));
    Y_prev=ones(size(M));
    epsilon=1e-2;
    k=1;
    while((k<200) && (norm(Y_prev-Y_curr, "fro")>epsilon))
        %disp(norm(phi_prev-phi_curr, "fro"));
        Y_prev=Y_curr;
        phi_curr=soft_threshold(Y_curr, tau);
        %disp(k);
        %disp(samp_res);
        Y_curr=Y_curr+delta*P_omega.*(M-phi_curr);
        %disp(phi_curr);
        k=k+1;
        
    end
    reconst_matrix=phi_curr;
end


%Soft Thresholding
function Y_opt=soft_threshold(Y, tau)
    [U,S,V]=svd(Y);
    for k=1:rank(Y)
        S(k,k)=max(0, S(k,k)-tau);
    end
    Y_opt=U*S*V';
end

%Cross validation
function [X_train, X_val, P_train, P_val]=cross_validate(matrix, n_of_elements)
    support_set_full=get_support_set(matrix, n_of_elements);
    X_train=zeros(size(matrix));
    X_val=zeros(size(matrix));
    n_of_elements_train=int32(0.9*n_of_elements);
    support_set_train=support_set_full(1:n_of_elements_train);
    P_train=get_mask_matrix(matrix, support_set_train);
    X_train= P_train.*matrix;
    support_set_val=support_set_full(n_of_elements_train+1:n_of_elements);
    P_val=get_mask_matrix(matrix, support_set_val);
    X_val=P_val.*matrix;
    X_train=add_noise(X_train, 0.02);
end





    
    
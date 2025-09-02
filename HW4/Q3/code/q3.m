%CS754-HW4 q3

sand_img=im2double(imread("..\..\media\textture_sand.tiff"));
brick_img=im2double(imread("..\..\media\texture_brick.tiff"));

figure(1);
imshow(sand_img);

figure(2);
imshow(brick_img);

%No. of pixels
n_pixels=128;
sand_img_crop=sand_img(1:n_pixels, 1:n_pixels);
brick_img_crop=brick_img(1:n_pixels, 1:n_pixels);

%Number of measurements
m=int32(0.3*n_pixels*n_pixels);
support_set_sand=get_support_set(sand_img_crop, m);
support_set_brick=get_support_set(brick_img_crop, m);
P_sand=get_mask_matrix(sand_img_crop, support_set_sand);
P_brick=get_mask_matrix(brick_img_crop, support_set_brick);

%Generate incomplete images
incomplete_sand=P_sand.*sand_img_crop;
incomplete_brick=P_brick.*brick_img_crop;

figure(5);
imshow(incomplete_sand)
figure(6);
imshow(incomplete_brick);

%Complete Images
sand_new=complete_img(incomplete_sand, P_sand);
figure(3);
imshow(sand_new);
disp(["RMSE for sand image=", norm(sand_new-sand_img_crop, "fro")/norm(sand_img_crop, "fro")]);

%Complete Images
brick_new=complete_img(incomplete_brick, P_brick);
figure(4);
imshow(brick_new);
disp(["RMSE for brick image=", norm(brick_new-brick_img_crop, "fro")/norm(brick_img_crop, "fro")]);

function reconst_img=complete_img(input_img, P_omega)
    reconst_img=zeros(size(input_img));
    n=size(input_img, 1);
    coord_freq=zeros(size(input_img));
    %f = waitbar(0, 'Processing');
    for x=4:n-3
        for y=4:n-3
            %waitbar(((x+3)*(n-3)+(y+3))/(n-3)^2, f, sprintf('Progress: %d %%', round(((x+3)*(n-3)+(y+3))*100/(n-3)^2)-3));
            %Generate boundaries of 21x21 neighbourhood
            x_l=max(1, x-10);
            x_h=min(x+10, n);
            y_l=max(1, y-10);
            y_h=min(y+10, n);
            k=1;
            col_idx=1;
            %Select all 7x7 patches from the neighbourhood ([x_l, x_h], 
            for i=x_l+3:x_h-3
                for j=y_l+3:y_h-3
                    matrix_patch(:, k)=reshape(input_img(i-3:i+3, j-3:j+3), [49,1]);
                    matrix_mask(:, k)=reshape(P_omega(i-3:i+3, j-3:j+3), [49,1]);
                    if ((i==x) && (j==y))
                        col_idx=k;
                    end
                    k=k+1;
                end
            end
            %Reconstruct matrix
            matrix_recon=SVT(matrix_patch, matrix_mask, 100, 1);
            patch_7x7=matrix_recon(:, col_idx);
            reconst_img(x-3:x+3, y-3:y+3)=reconst_img(x-3:x+3, y-3:y+3) + reshape(patch_7x7, [7,7]);
            coord_freq(x-3:x+3, y-3:y+3)=coord_freq(x-3:x+3, y-3:y+3) + 1;
        end
    end
    %Averaging
    reconst_img=reconst_img./coord_freq;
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
    epsilon=1;
    k=1;
    while((k<25) && (norm(Y_prev-Y_curr, "fro")>epsilon))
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

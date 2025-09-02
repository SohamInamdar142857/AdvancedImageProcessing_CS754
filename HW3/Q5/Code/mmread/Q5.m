A = mmread('cars.avi');
T = 3;
for i=1:T
    X(:,:,i) = double(rgb2gray(A.frames(i).cdata));
end
[H,W,T] = size(X);
Ct = randi([0 1], H,W,T);
E_u_3 = Ct.*X;
E_u = sum(E_u_3,3);
sigma=2/255;
E_u1 = E_u + randn(size(E_u))*sigma;
figure
imshow(E_u1);

U=kron(dctmtx(8)',dctmtx(8)');

x_obtained=zeros(size(X));
counter=zeros(size(X));


for patchx=1:H-7
    for patchy=1:W-7
        
        ct_temp=Ct(patchx:patchx+7, patchy:patchy+7,:);
        y_2d=E_u1(patchx:patchx+7, patchy:patchy+7);
        y=y_2d(:);

        A=zeros(8*8,8*8*T);
        for i=1:T
            Ai=ct_temp(:,:,i);
            Ai=Ai(:);
            A(:,8*8*(i-1)+1:8*8*i)=diag(Ai)*U;
        end
        x_constructed=OMP(y, A, U,8,8);

        x_obtained(patchx:patchx+7, patchy:patchy+7,:)=x_obtained(patchx:patchx+7, patchy:patchy+7,:)+x_constructed;
        counter(patchx:patchx+7, patchy:patchy+7,:)=counter(patchx:patchx+7, patchy:patchy+7,:)+ones(8,8,T);
    end
end
x_obtained=x_obtained./counter;


rmse=norm(X-x_obtained,"fro")/norm(X,"fro")

im_new=x_obtained;
im_new=im_new-ones(H,W,T).*min(im_new,[],'all');
im_new=uint8(im_new*255/max(im_new,[],'all'));
for i=1:T
    figure;
    imshow(x_obtained(:,:,i));
    figure;
    imshow(x_obtained(:,:,i),[]);
end

    


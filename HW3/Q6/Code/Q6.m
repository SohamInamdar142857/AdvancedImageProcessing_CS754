im=imread("cryoem.png");
im=im2double(im);
[Rows,Columns]=size(im);
N=500;
theta=random('Uniform',0,360,[1,N]);

[R,xp] = radon(im,theta);
s=zeros(size(R));
L=R;
s(:,1)=L(:,1);
L(:,1)=[];
for i=2:N
  Lr=flip(L);
  ll=[L Lr];
  ll_t=ll-s(:,i-1);
  r=vecnorm(ll_t);
  [M,I] = min(r);
  s(:,i)=ll(:,I);
  if I> N-i+1
      I=I-(N-i+1);
  end
  L(:,I)=[];
end
step=180/N;
theta1=[0:step:180];
theta1=theta1(1:N);
imr = iradon(s,theta1,Rows,Columns);

imr=imr-ones(Rows,Columns).*min(imr,[],'all'); %imr contains some negative values as well
imr=imr/max(imr,[],'all');

% Reconstructed image is sometimes flipped also. RMSE is calculated taken
% this into consideration
rmse_v=zeros(1,720);
for i=1:360
    im_rotated=imrotate(im,i,'crop');
    rmse_v(i)=norm(imr-im_rotated,"fro")/norm(im_rotated,"fro");
end
for i=1:360
    im_rotated=imrotate(flip(im),i,'crop');
    rmse_v(i+360)=norm(imr-im_rotated,"fro")/norm(im_rotated,"fro");
end
[rmse,angle]=min(rmse_v);
disp(rmse);

figure
imshow(im);

figure
imshow(imr);

% Rotated images with same orientation as original image
if angle>360
    figure
    imshow(imrotate(flip(imr),angle-360,'crop'));
else
    figure
    imshow(imrotate(imr,360-angle,'crop'));
end


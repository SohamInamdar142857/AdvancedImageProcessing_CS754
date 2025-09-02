x=im2double(imread("..\..\barbara256.png"));
haar_reconstruct(x);

%%
x=im2double(imread("..\..\goldhill.png"));

haar_reconstruct(x(1:256, 1:256));
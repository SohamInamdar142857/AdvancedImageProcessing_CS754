x=im2double(imread("..\..\barbara256.png"));

reconstruct_x(x);

%%
x=im2double(imread("..\..\goldhill.png"));
reconstruct_x(x(1:256,1:256));
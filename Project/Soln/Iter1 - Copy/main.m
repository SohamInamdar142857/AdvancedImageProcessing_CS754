x=im2double(imread('./Dataset/Study1_Rest/data001.png'));
x1=im2double(imread('./Dataset/Study1_Rest/data002.png'));
x2=im2double(imread('./Dataset/Study1_Rest/data003.png'));
x3=im2double(imread('./Dataset/Study1_Rest/data004.png'));
x4=im2double(imread('./Dataset/Study1_Rest/data005.png'));
x5=im2double(imread('./Dataset/Study1_Rest/data006.png'));
[m,n]=size(x);

num_proj=40;

disp('Start making A');
x=x(:);
[A,theta]=radon_matrix(m,n,num_proj);
disp('A made');
y=A*x;

disp('Start making A');
x1=x1(:);
[A1,theta1]=radon_matrix(m,n,num_proj);
disp('A made');
y1=A1*x1;

disp('Start making A');
x2=x2(:);
[A1,theta2]=radon_matrix(m,n,num_proj);
disp('A made');
y2=A1*x2;
disp('Start making A');
x3=x3(:);
[A1,theta3]=radon_matrix(m,n,num_proj);
disp('A made');
y3=A1*x3;
disp('Start making A');
x4=x4(:);
[A1,theta4]=radon_matrix(m,n,num_proj);
disp('A made');
y4=A1*x4;
disp('Start making A');
x5=x5(:);
[A1,theta5]=radon_matrix(m,n,num_proj);
disp('A made');
y5=A1*x5;

% x_prev=ones(size(x));
% x_next=zeros(size(x));
% xp=iradon([reshape(y,[],num_proj),reshape(y1,[],num_proj),reshape(y2,[],num_proj),reshape(y3,[],num_proj),reshape(y4,[],num_proj),reshape(y5,[],num_proj)],[theta,theta1,theta2,theta3,theta4,theta5], m,n);
% imshow(xp);
% xp=xp(:);
% xp=xp-min(xp,[],'all');
% xp=xp/max(xp,[], 'all');

%%
x0=im2double(imread('./Dataset/Study1_Rest/data007.png'));
x1=im2double(imread('./Dataset/Study1_Rest/data008.png'));
x2=im2double(imread('./Dataset/Study1_Rest/data009.png'));
x3=im2double(imread('./Dataset/Study1_Rest/data010.png'));
[m,n]=size(x0);

num_proj=40;

disp('Start making A');
x0=x0(:);
[A1,theta0]=radon_matrix(m,n,num_proj);
disp('A made');
y0=A1*x0;

disp('Start making A');
x1=x1(:);
[A1,theta11]=radon_matrix(m,n,num_proj);
disp('A made');
y11=A1*x1;

disp('Start making A');
x2=x2(:);
[A1,theta22]=radon_matrix(m,n,num_proj);
disp('A made');
y22=A1*x2;
disp('Start making A');
x3=x3(:);
[A1,theta33]=radon_matrix(m,n,num_proj);
disp('A made');
y33=A1*x3;

%%
x_prev=ones(size(x));
x_next=zeros(size(x));
xp=iradon([reshape(y,[],num_proj),reshape(y1,[],num_proj),reshape(y2,[],num_proj),reshape(y3,[],num_proj),reshape(y4,[],num_proj),reshape(y5,[],num_proj),reshape(y0,[],num_proj),reshape(y11,[],num_proj),reshape(y22,[],num_proj),reshape(y33,[],num_proj)],[theta,theta1,theta2,theta3,theta4,theta5,theta0,theta11,theta22,theta33],m,n);
xp=xp(33:224,:);
figure
imshow(xp);
%%
xp=xp(:);
xp=xp-min(xp,[],'all');
xp=xp/max(xp,[], 'all');
l_art=1;
l_gd=10;
x_next=xp;
while norm(A*x_next-y)>90
    tp=x_prev;
    x_prev=x_next;
    if norm(A*x_next-y)>norm(A*tp-y)
        % if l_gd<=1e-10
        %     l_gd=0.01;
        % end
        if l_art<1
            l_art=l_art*10;
        end
        % x_next=tp;
        
        l_gd=l_gd/10;
        disp("L GD changed to")
        disp(l_gd);


    end
    

    %%%% ART step %%%%
    x_next=ART_update(A,y,x_next,l_art);
    % x_next=(x_next-min(min(x_next,[], 'all'),0));
    % x_next=x_next/max(max(x_next,[], 'all'),1);
    % % disp(norm(-x));
    disp(norm(A*x_next-y));
    

    tp=x_prev;
    x_prev=x_next;
    if norm(A*x_next-y)>norm(A*tp-y)
        % l_art=0.01;z
        % if l_art<=1e-10
        %     l_art=0.01;
        % end
        if l_gd<1
            l_gd=l_gd*10;
        end
        % x_next=tp;
        l_art=l_art/10;
        disp("L ART changed to")
        disp(l_art);


    end
    



    %%%% Constrained steepest descent %%%%
    x_next=next_x(x_next, xp,0.9,l_gd,m);
    % disp(norm(x_next-min(x_next,[], 'all')-x));
    % x_next=(x_next-min(min(x_next,[], 'all'),0));
    % x_next=x_next/max(max(x_next,[], 'all'),1);
    disp(norm(A*x_next-y));


    figure;
    imshow(reshape(x_next,m,n));


end
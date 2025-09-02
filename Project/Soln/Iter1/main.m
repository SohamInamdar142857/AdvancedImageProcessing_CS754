x=phantom(128);
x=x+10/255*randn(size(x));
[m,n]=size(x);

num_proj=20;

disp('Start making A');
x=x(:);
[A,theta]=radon_matrix(m,n,num_proj);
disp('A made');
y=A*x;
x_prev=ones(size(x));
x_next=zeros(size(x));
xp=iradon(reshape(y,[],num_proj), theta, m,n);
xp=xp(:);
xp=xp-min(xp,[],'all');
xp=xp/max(xp,[], 'all');

A_mul=A'*A;
Ay=A'*y;
Axp=norm(A*xp)^2;

%%
l_art=.1;
l_gd=1;
x_next=xp;
while norm(x_next-x)>0.01
    tp=x_prev;
    x_prev=x_next;
    if norm(x_next-x)>norm(tp-x)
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
    disp(norm(x_next-x));
    

    tp=x_prev;
    x_prev=x_next;
    if norm(x_next-x)>norm(tp-x)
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
    x_next=next_x(x_next, xp,0.9,l_gd,m, Ay,A_mul, Axp);
    % disp(norm(x_next-min(x_next,[], 'all')-x));
    % x_next=(x_next-min(min(x_next,[], 'all'),0));
    % x_next=x_next/max(max(x_next,[], 'all'),1);
    disp(norm(x_next-x));


    figure;
    imshow(reshape(x_next,m,n));


end
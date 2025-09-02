


function x_out=sart(A,b,x_in,w,epsilon)
    M=size(A,1);
    N=size(A,2);
    Aiplus=transpose(sum(A,2)+0.001);
    Aplusj=sum(A,1)+0.01;
    disp(Aiplus);
    disp(Aplusj);
    x_prev=inf(size(x_in));
    x_next=x_in;
    update_vec=zeros(size(x_prev));
    while (norm(x_prev-x_next)>epsilon)
        x_prev=x_next;
        b_new=A*x_prev;
        for j=1:N
            update_vec(j)=0;
            for i=1:M
                update_vec(j)=update_vec(j)+((A(i,j)/Aiplus(i))*(b(i)-b_new(i)));
            end
            update_vec(j)=(w/Aplusj(j))*update_vec(j);
        end
        x_next=x_prev+update_vec;
        disp(norm(x_prev-x_next));
    end
    x_out=x_next;

end
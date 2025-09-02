%Implementation of ART
%Iterative solution to Ax=y, A is sparse

%Number of iterations
niter=0;

%Convergence threshold
epsilon=1e-2;

A=sprand(25,100,0.5);
x_in=rand(100,1);
x=zeros(size(x_in));
y=A*x_in;
x1=ART(A,x,y,0.01,100,1e-2,0);
disp(norm(x_in-x1));

function x_out = ART(A,x,y,lambda,niter,epsilon, fixediter)
    x_prev=zeros(size(x));
    x=ones(size(x_prev));
    k=0;
    m=size(A,1);
    while (((fixediter==0) & (norm(A*x-y)>epsilon)) || ((fixediter==1) & (k<niter)))
        x_prev=x;
        i=mod(k,m)+1;
        disp(size(A(i,:)));
        %disp(size(x_prev));
        res=(y(i,:)-dot(x_prev,A(i,:))/(norm(A(i,:)))^2);
        x=x_prev+lambda*res*transpose(A(i,:));
        disp(norm(x-x_prev));
        k=k+1;
    end
    x_out=x;
end
       



   
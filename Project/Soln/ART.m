%% REFERENCE
% https://en.wikipedia.org/wiki/Algebraic_reconstruction_technique

%% ART Equation
% x^(k+1) = x^k + lambda * AT(b - A(x))/ATA



%%
A=rand(25,100);
x_in=rand(100,1);
x=zeros(size(x_in));
y=A*x_in;
x1=ART1(A,transpose(A),y,x,1,100,0);
disp(norm(x-x1));
%%
function x  = ART1(A,AT,b,x,lambda,niter,bpos)

if (nargin < 7)
    bpos	= true;
end

if (nargin < 6)
    niter       = 1e2;
end

ATA	= AT*A;

for i = 1:niter
    
    x  	= x + lambda*AT*(b - A*(x))./ATA;
    
    if (bpos)
        x(x < 0) = 0;
    end

    figure(1); colormap gray;
    imagesc(x);
    axis image off;
    title(num2str([i, niter], '%d / %d'));
    drawnow();
end

x   = gather(x);

end
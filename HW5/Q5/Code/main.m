matrix_size = 128;

U = RandOrthMat(matrix_size);


m = [40, 50, 64, 80, 100, 120];
alpha = [0,3];


figure;
for alp=1:length(alpha)
    diagonal = zeros(matrix_size,matrix_size);
    for i=1:matrix_size
        diagonal(i,i) = sqrt(i^(-alpha(alp)));
    end
    A = U*diagonal;
    Sigma_x=A*U';
    rmse = zeros(length(m));
    for i = 1:length(m)
        for j=1:10
            x = A*randn(matrix_size,1);    
            phi = sqrt(1/m(i))*randn(m(i), matrix_size);   
            y = phi*x;
            sigma = 0.01*mean(abs(y));
            noise = sigma*randn(m(i),1);
            y = y + noise;
            x_MAP = (inv(phi'*phi./2/sigma^2+inv(Sigma_x)./2))*phi'*y./2./sigma^2;
            rmse(i) = rmse(i)+norm(x_MAP-x)/norm(x)/10;
        end
        
    end
    plot(m, rmse);   
    hold on
end
ylabel('Average RMSE');
xlabel('Number of measurements');
title('Average RMSE vs number of measurements')
legend('0','3');
hold off


function M=RandOrthMat(n, tol)
% M = RANDORTHMAT(n)
% generates a random n x n orthogonal real matrix.
%
% M = RANDORTHMAT(n,tol)
% explicitly specifies a thresh value that measures linear dependence
% of a newly formed column with the existing columns. Defaults to 1e-6.
%
% In this version the generated matrix distribution *is* uniform over the manifold
% O(n) w.r.t. the induced R^(n^2) Lebesgue measure, at a slight computational 
% overhead (randn + normalization, as opposed to rand ). 
% 
% (c) Ofek Shilon , 2006.


    if nargin==1
	  tol=1e-6;
    end
    
    M = zeros(n); % prealloc
    
    % gram-schmidt on random column vectors
    
    vi = randn(n,1);  
    % the n-dimensional normal distribution has spherical symmetry, which implies
    % that after normalization the drawn vectors would be uniformly distributed on the
    % n-dimensional unit sphere.

    M(:,1) = vi ./ norm(vi);
    
    for i=2:n
	  nrm = 0;
	  while nrm<tol
		vi = randn(n,1);
		vi = vi -  M(:,1:i-1)  * ( M(:,1:i-1).' * vi )  ;
		nrm = norm(vi);
	  end
	  M(:,i) = vi ./ nrm;

    end %i
        
end  % RandOrthMat
    
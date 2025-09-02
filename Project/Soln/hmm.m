
psi = dctmtx(64);
%psi=normc(psi);
phi=randn(64,64);
% phi = phi ./ norm(phi);
A=phi*psi;
%x=im2double(imread("..\..\HW2\barbara256.png"));
%x=x(1:8,1:8);
x=phantom(8);
figure;
imshow(x);

x=x(:);
b=A*x;
x_recons=ART_update(A,b,0.5);
figure;
imshow(reshape(x_recons,8,8));
disp(norm(x-x_recons));


function x = ART_update(A,b, lambda)
    % Number of projections
    [x1,y]=size(A);
    x=zeros(y,1);
    m = 4000;

    % Iterate through each projection
    for k = 1:m
        % Calculate correction term
        i=mod(k,x1)+1;
        r = b(i) - dot(transpose(A(i,:)), x);

        % Update x
        x = x + lambda * (r / norm(A(i,:))^2) * transpose(A(i,:));
    end
end


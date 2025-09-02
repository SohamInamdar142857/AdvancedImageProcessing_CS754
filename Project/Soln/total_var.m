
%x is input image
function TV=total_var(x, epsilon, M, N)
    total_var=0;
    x_vec=x;
    for i=1:M*(N-1)
        if (mod(i,M)~=0)
            TV=total_var+sqrt((x_vec(i+1)-x_vec(i))^2+(x_vec(i+M)-x_vec(i))^2+epsilon^2);
        end
    end    
end



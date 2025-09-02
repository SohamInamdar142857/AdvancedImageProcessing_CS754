function x=next_x(x_in,xp,alpha, l)
    x=x_in+1;
    while (abs(x-x_in)>0.001)
        x=x_in-alpha*l*grad_tot_var(x_in-xp)-(1-alpha)*l*grad_tot_var(x);
        x_in=x;
    end
    
end
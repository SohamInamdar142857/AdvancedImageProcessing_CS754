function [y, f, phi]=y_calc(m,f)
    
    phi=(randi(2,m,1024)-1.5).*2;
    phi=phi./(norm(phi));
    f=f(:);
    y=phi*f;
end
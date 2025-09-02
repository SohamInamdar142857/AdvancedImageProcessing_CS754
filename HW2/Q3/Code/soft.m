function out=soft(y,l)
    [m,n]=size(y);
    out=zeros(size(y));
    for i=1:m
        for j=1:n
            if y(i,j)>l(i,j)
                out(i,j)=y(i,j)-l(i,j);
            elseif y(i,j)<-l(i,j)
                out(i,j)=y(i,j)+l(i,j);
            else
                out(i,j)=0;
            end
        end
    end
end
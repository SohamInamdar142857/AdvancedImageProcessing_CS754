%% OMP All combinations
k=[5, 10, 20, 30, 50, 100, 150, 200];
f=cell(32,1);
figure;
%generating and storing images for all k
for g=1:size(k,2)
    f{g}=synthesize_f(k(g));
    tp=(f{g}-ones(32).*min(f{g},[],"all"));
    tp=uint8(tp./max(tp,[],"all").*255);
    subplot(2, size(k,2)/2, g), imshow(tp);
    title(append('k=', num2str(k(g))));
end
sgtitle("Synthesized images");
for g=1:size(k,2)
    
    rmse=zeros(10,1);
    figure;
    for m=100:100:1000
        [y, f2,phi]=y_calc(m,f{g}); % Finding y
        [image, im_vec]=OMP(y,phi); %OMP started
        rmse(m/100)=norm(f2-im_vec)/norm(f2);
        subplot(2,5,m/100), imshow(image);
        title(append('m=',num2str(m)));
    end
    sgtitle(append("Restored images for k=", num2str(k(g))));
end
%% OMP: RMSE vs m
k=[5,50,200];
for g=1:3
    
    
    f=synthesize_f(k(g));
    % Display the synthetic image
    figure;
    imshow(f, []);
    title(append('Synthesized Image k=', num2str(k(g))));
    rmse=zeros(10,1);
    figure;
    for m=100:100:1000
        [y, f,phi]=y_calc(m,f);
        [image, im_vec]=OMP(y,phi);
        rmse(m/100)=norm(f-im_vec)/norm(f);
        subplot(2,5,m/100), imshow(image);
        title(append('k=',num2str(k(g)),' m=',num2str(m)));
    end
    sgtitle(append("Restored images for k=", num2str(k(g))));
    figure;
    plot(100:100:1000, rmse);
    xlabel('m');
    ylabel('RMSE');
    title(append('RMSE vs m for k=', num2str(k(g))));
end
%% OMP RMSE vs k
k=[5, 10, 20, 30, 50, 100, 150, 200];
f=cell(32,1);
figure;
for g=1:size(k,2)
    f{g}=synthesize_f(k(g));
    tp=(f{g}-ones(32).*min(f{g},[],"all"));
    tp=uint8(tp./max(tp,[],"all").*255);
    subplot(2, size(k,2)/2, g), imshow(tp);
    title(append('k=', num2str(k(g))));
end
sgtitle("Synthesized images");
for m=500:200:700
    
    rmse=zeros(size(k,2),1);
    figure;
    for g=1:size(k,2)
        [y, f2,phi]=y_calc(m,f{g});
        [image, im_vec]=OMP(y,phi);
        subplot(2, size(k,2)/2, g), imshow(image);
        title(append('k=',num2str(k(g)),' and m=',num2str(m)));
        rmse(g)=norm(f2-im_vec)/norm(f2);
    end
    sgtitle(append("Restored images for m=", num2str(m)));
    figure;
    plot(k, rmse);
    xlabel('k');
    ylabel('RMSE');
    title(append('RMSE vs k for m=', num2str(m)));
end

%% IHT All combinations
k=[5, 10, 20, 30, 50, 100, 150, 200];
f=cell(32,1);
figure;
for g=1:size(k,2)
    f{g}=synthesize_f(k(g));
    tp=(f{g}-ones(32).*min(f{g},[],"all"));
    tp=uint8(tp./max(tp,[],"all").*255);
    subplot(2, size(k,2)/2, g), imshow(tp);
    title(append('k=', num2str(k(g))));
end
sgtitle("Synthesized images");
for g=1:size(k,2)
    
    rmse=zeros(10,1);
    figure;
    for m=100:100:1000
        [y, f2,phi]=y_calc(m,f{g});
        [image, im_vec]=iht(y,phi,k(g));
        rmse(m/100)=norm(f2-im_vec)/norm(f2);
        subplot(2,5,m/100), imshow(image);
        title(append('m=',num2str(m)));
    end
    sgtitle(append("Restored images for k=", num2str(k(g))));
end

%% IHT RMSE vs m
for g=1:3
    
    k=[5,50,200];
    f=synthesize_f(k(g));
    % Display the synthetic image
    figure;
    imshow(f, []);
    title(append('Synthesized Image k=', num2str(k(g))));
    rmse=zeros(10,1);
    figure;
    for m=100:100:1000
        [y,f, phi]=y_calc(m,f);
        [image,im_vec]=iht(y, phi, k(g));
        subplot(2,5,m/100), imshow(image);
        title(append('k=',num2str(k(g)),' m=',num2str(m)));
        rmse(m/100)=norm(f-im_vec)/norm(f);
    end
    sgtitle(append("Restored images for k=", num2str(k(g))));
    figure;
    plot(100:100:1000, rmse);
    xlabel('m');
    ylabel('RMSE');
    title(append('RMSE vs m for k=', num2str(k(g))));
end

%% IHT RMSE vs k
k=[5, 10, 20, 30, 50, 100, 150, 200];
f=cell(32,1);
figure;
for g=1:size(k,2)
    f{g}=synthesize_f(k(g));
    tp=(f{g}-ones(32).*min(f{g},[],"all"));
    tp=uint8(tp./max(tp,[],"all").*255);

    subplot(2, size(k,2)/2, g), imshow(tp);
    title(append('k=', num2str(k(g))));
end
sgtitle("Synthesized images");
for m=500:200:700
    rmse=zeros(size(k,2),1);
    figure;
    for g=1:size(k,2)
        
        [y, f2,phi]=y_calc(m,f{g});
        [image, im_vec]=iht(y,phi, k(g));
        subplot(2, size(k,2)/2, g), imshow(image);
        title(append('k=',num2str(k(g)),' and m=',num2str(m)));
        rmse(g)=norm(f2-im_vec)/norm(f2);
    end
    sgtitle(append("Restored images for m=", num2str(m)));
    figure;
    plot(k, rmse);
    xlabel('k');
    ylabel('RMSE');
    title(append('RMSE vs k for m=', num2str(m)));
end
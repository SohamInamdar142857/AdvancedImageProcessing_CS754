function f=synthesize_f(k)
    % Set image size
    image_size = 32;
    
    
    % Generate random indices for k basis vectors
    selected_indices = randperm(image_size^2, k);
    
    % Generate 2D DCT basis vectors
    basis_vectors = normc(dctmtx(image_size^2));
    
    %Generating the coefficient matrix
    c = randn(image_size^2,1);
    c(setdiff(1:image_size^2, selected_indices),1)=0;
    
    f=reshape(basis_vectors*c, [image_size,image_size]);
    
    
end

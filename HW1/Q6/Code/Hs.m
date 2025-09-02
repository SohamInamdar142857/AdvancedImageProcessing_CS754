function result = Hs(matrix, s)
    % Sort the absolute values of the matrix
    [~, sorted_indices] = sort(abs(matrix(:)), 'descend');

    % Set all but the largest s elements to zero
    thresholded_indices = sorted_indices((s+1):end);
    matrix(thresholded_indices) = 0;

    % Reshape the matrix to its original shape
    result = reshape(matrix, size(matrix));
end
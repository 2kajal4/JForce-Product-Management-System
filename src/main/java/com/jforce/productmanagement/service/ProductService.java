package com.jforce.productmanagement.service;

import java.util.List;

import com.jforce.productmanagement.dto.request.ProductRequest;
import com.jforce.productmanagement.dto.response.ProductResponse;

public interface ProductService {

    ProductResponse addProduct(ProductRequest request);

    ProductResponse updateProduct(Long productId, ProductRequest request);

    ProductResponse getProductById(Long productId);

    List<ProductResponse> getAllProducts();

    List<ProductResponse> getProductsByCategory(Long categoryId);

    List<ProductResponse> searchProducts(String keyword);

    void enableProduct(Long productId);

    void disableProduct(Long productId);
    
    List<ProductResponse> getAllProductsForAdmin();
}
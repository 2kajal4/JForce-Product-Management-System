package com.jforce.productmanagement.service;

import java.util.List;

import com.jforce.productmanagement.dto.request.CategoryRequest;
import com.jforce.productmanagement.dto.response.CategoryResponse;

public interface CategoryService {

    CategoryResponse createCategory(CategoryRequest request);

    CategoryResponse updateCategory(Long categoryId, CategoryRequest request);

    CategoryResponse getCategoryById(Long categoryId);

    List<CategoryResponse> getAllCategories();

    void activateCategory(Long categoryId);

    void deactivateCategory(Long categoryId);
}
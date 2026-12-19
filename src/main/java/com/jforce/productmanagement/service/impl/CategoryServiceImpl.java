
package com.jforce.productmanagement.service.impl;

import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.jforce.productmanagement.dto.request.CategoryRequest;
import com.jforce.productmanagement.dto.response.CategoryResponse;
import com.jforce.productmanagement.entity.Category;
import com.jforce.productmanagement.exception.ResourceNotFoundException;
import com.jforce.productmanagement.repository.CategoryRepository;
import com.jforce.productmanagement.service.CategoryService;

@Service
public class CategoryServiceImpl implements CategoryService {

    private final CategoryRepository categoryRepository;

    public CategoryServiceImpl(CategoryRepository categoryRepository) {
        this.categoryRepository = categoryRepository;
    }

    @Override
    @Transactional
    public CategoryResponse createCategory(CategoryRequest request) {

        if (categoryRepository.existsByCategoryName(request.getCategoryName())) {
            throw new IllegalArgumentException("Category already exists");
        }

        Category category = new Category();
        category.setCategoryName(request.getCategoryName());
        category.setDescription(request.getDescription());
        category.setActive(true);

        return mapToResponse(categoryRepository.save(category));
    }

    @Override
    @Transactional
    public CategoryResponse updateCategory(Long categoryId,
                                           CategoryRequest request) {

        Category category = findCategory(categoryId);

        category.setCategoryName(request.getCategoryName());
        category.setDescription(request.getDescription());

        return mapToResponse(categoryRepository.save(category));
    }

    @Override
    public CategoryResponse getCategoryById(Long categoryId) {
        return mapToResponse(findCategory(categoryId));
    }

    @Override
    public List<CategoryResponse> getAllCategories() {
        return categoryRepository.findAll()
                .stream()
                .map(this::mapToResponse)
                .toList();
    }

    @Override
    @Transactional
    public void activateCategory(Long categoryId) {
        Category category = findCategory(categoryId);
        category.setActive(true);
        categoryRepository.save(category);
    }

    @Override
    @Transactional
    public void deactivateCategory(Long categoryId) {
        Category category = findCategory(categoryId);
        category.setActive(false);
        categoryRepository.save(category);
    }

    private Category findCategory(Long categoryId) {
        return categoryRepository.findById(categoryId)
                .orElseThrow(() ->
                    new ResourceNotFoundException("Category not found"));
    }

    private CategoryResponse mapToResponse(Category category) {
        CategoryResponse response = new CategoryResponse();
        response.setCategoryId(category.getCategoryId());
        response.setCategoryName(category.getCategoryName());
        response.setDescription(category.getDescription());
        response.setActive(category.getActive());
        return response;
    }
}

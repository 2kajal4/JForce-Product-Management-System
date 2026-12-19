
package com.jforce.productmanagement.controller;

import java.util.List;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import com.jforce.productmanagement.dto.request.CategoryRequest;
import com.jforce.productmanagement.dto.response.CategoryResponse;
import com.jforce.productmanagement.service.CategoryService;

import jakarta.validation.Valid;

@RestController
@RequestMapping("/api/admin/categories")
public class CategoryController {

    private final CategoryService categoryService;

    public CategoryController(CategoryService categoryService) {
        this.categoryService = categoryService;
    }

    @PostMapping
    public ResponseEntity<CategoryResponse> createCategory(
            @Valid @RequestBody CategoryRequest request) {

        return ResponseEntity.status(HttpStatus.CREATED)
                .body(categoryService.createCategory(request));
    }

    @PutMapping("/{categoryId}")
    public ResponseEntity<CategoryResponse> updateCategory(
            @PathVariable Long categoryId,
            @Valid @RequestBody CategoryRequest request) {

        return ResponseEntity.ok(
                categoryService.updateCategory(categoryId, request));
    }

    @GetMapping("/{categoryId}")
    public ResponseEntity<CategoryResponse> getCategoryById(
            @PathVariable Long categoryId) {

        return ResponseEntity.ok(
                categoryService.getCategoryById(categoryId));
    }

    @GetMapping
    public ResponseEntity<List<CategoryResponse>> getAllCategories() {

        return ResponseEntity.ok(categoryService.getAllCategories());
    }

    @PutMapping("/{categoryId}/activate")
    public ResponseEntity<String> activateCategory(
            @PathVariable Long categoryId) {

        categoryService.activateCategory(categoryId);
        return ResponseEntity.ok("Category activated successfully");
    }

    @PutMapping("/{categoryId}/deactivate")
    public ResponseEntity<String> deactivateCategory(
            @PathVariable Long categoryId) {

        categoryService.deactivateCategory(categoryId);
        return ResponseEntity.ok("Category deactivated successfully");
    }
}

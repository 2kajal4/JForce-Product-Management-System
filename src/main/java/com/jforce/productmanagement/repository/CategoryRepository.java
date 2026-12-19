package com.jforce.productmanagement.repository;

import org.springframework.data.jpa.repository.JpaRepository;

import com.jforce.productmanagement.entity.Category;

public interface CategoryRepository
        extends JpaRepository<Category, Long> {

    boolean existsByCategoryName(String categoryName);

    Category findByCategoryName(String categoryName);
}
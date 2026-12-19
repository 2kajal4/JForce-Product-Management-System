package com.jforce.productmanagement.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import com.jforce.productmanagement.entity.Product;

public interface ProductRepository
        extends JpaRepository<Product, Long> {

    List<Product> findByCategory_CategoryId(Long categoryId);

    List<Product> findByEnabledTrue();

    List<Product> findByCategory_CategoryIdAndEnabledTrue(
            Long categoryId);

    List<Product> findByProductNameContainingIgnoreCase(
            String productName);

}

package com.jforce.productmanagement.controller;

import java.util.List;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import com.jforce.productmanagement.dto.request.ProductRequest;
import com.jforce.productmanagement.dto.response.ProductResponse;
import com.jforce.productmanagement.service.ProductService;

import jakarta.validation.Valid;

@RestController
@RequestMapping("/api")
public class ProductController {

    private final ProductService productService;

    public ProductController(ProductService productService) {
        this.productService = productService;
    }

    // ADMIN and SUPER_ADMIN: Add product
    @PostMapping("/admin/products")
    public ResponseEntity<ProductResponse> addProduct(
            @Valid @RequestBody ProductRequest request) {

        return ResponseEntity.status(HttpStatus.CREATED)
                .body(productService.addProduct(request));
    }

    // ADMIN and SUPER_ADMIN: Update product
    @PutMapping("/admin/products/{productId}")
    public ResponseEntity<ProductResponse> updateProduct(
            @PathVariable Long productId,
            @Valid @RequestBody ProductRequest request) {

        return ResponseEntity.ok(
                productService.updateProduct(productId, request));
    }

    // USER, ADMIN and SUPER_ADMIN: Get all enabled products
    @GetMapping("/user/products")
    public ResponseEntity<List<ProductResponse>> getAllProducts() {

        return ResponseEntity.ok(productService.getAllProducts());
    }

    // USER, ADMIN and SUPER_ADMIN: Get product by ID
    @GetMapping("/user/products/{productId}")
    public ResponseEntity<ProductResponse> getProductById(
            @PathVariable Long productId) {

        return ResponseEntity.ok(
                productService.getProductById(productId));
    }

    // USER, ADMIN and SUPER_ADMIN: Products by category
    @GetMapping("/user/products/category/{categoryId}")
    public ResponseEntity<List<ProductResponse>> getProductsByCategory(
            @PathVariable Long categoryId) {

        return ResponseEntity.ok(
                productService.getProductsByCategory(categoryId));
    }

    // USER, ADMIN and SUPER_ADMIN: Search products
    @GetMapping("/user/products/search")
    public ResponseEntity<List<ProductResponse>> searchProducts(
            @RequestParam String keyword) {

        return ResponseEntity.ok(
                productService.searchProducts(keyword));
    }

    // ADMIN and SUPER_ADMIN: Enable product
    @PutMapping("/admin/products/{productId}/enable")
    public ResponseEntity<String> enableProduct(
            @PathVariable Long productId) {

        productService.enableProduct(productId);
        return ResponseEntity.ok("Product enabled successfully");
    }

    // ADMIN and SUPER_ADMIN: Disable product
    @PutMapping("/admin/products/{productId}/disable")
    public ResponseEntity<String> disableProduct(
            @PathVariable Long productId) {

        productService.disableProduct(productId);
        return ResponseEntity.ok("Product disabled successfully");
        
        
    }
    
 // ADMIN and SUPER_ADMIN: Get all products
    @GetMapping("/admin/products")
    public ResponseEntity<List<ProductResponse>> getAllProductsForAdmin() {

        return ResponseEntity.ok(
                productService.getAllProductsForAdmin());
    }
}

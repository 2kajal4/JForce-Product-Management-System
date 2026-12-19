
package com.jforce.productmanagement.service.impl;

import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.jforce.productmanagement.dto.request.ProductRequest;
import com.jforce.productmanagement.dto.response.ProductResponse;
import com.jforce.productmanagement.entity.Category;
import com.jforce.productmanagement.entity.Inventory;
import com.jforce.productmanagement.entity.Product;
import com.jforce.productmanagement.exception.ResourceNotFoundException;
import com.jforce.productmanagement.repository.CategoryRepository;
import com.jforce.productmanagement.repository.InventoryRepository;
import com.jforce.productmanagement.repository.ProductRepository;
import com.jforce.productmanagement.service.ProductService;

@Service
public class ProductServiceImpl implements ProductService {

    private final ProductRepository productRepository;
    private final CategoryRepository categoryRepository;
    private final InventoryRepository inventoryRepository;

    public ProductServiceImpl(
            ProductRepository productRepository,
            CategoryRepository categoryRepository,
            InventoryRepository inventoryRepository) {

        this.productRepository = productRepository;
        this.categoryRepository = categoryRepository;
        this.inventoryRepository = inventoryRepository;
    }

    @Override
    @Transactional
    public ProductResponse addProduct(ProductRequest request) {

        Category category = findCategory(request.getCategoryId());

        if (!Boolean.TRUE.equals(category.getActive())) {
            throw new IllegalArgumentException("Category is inactive");
        }

        Product product = new Product();

        product.setProductName(request.getProductName());
        product.setDescription(request.getDescription());
        product.setPrice(request.getPrice());
        product.setCategory(category);
        product.setEnabled(true);

        Product savedProduct = productRepository.save(product);

        Inventory inventory = new Inventory();
        inventory.setProduct(savedProduct);
        inventory.setAvailableQuantity(request.getAvailableQuantity());

        inventoryRepository.save(inventory);

        return mapToResponse(savedProduct);
    }

    @Override
    @Transactional
    public ProductResponse updateProduct(
            Long productId, ProductRequest request) {

        Product product = findProduct(productId);
        Category category = findCategory(request.getCategoryId());

        product.setProductName(request.getProductName());
        product.setDescription(request.getDescription());
        product.setPrice(request.getPrice());
        product.setCategory(category);

        Inventory inventory = inventoryRepository
                .findByProduct_ProductId(productId)
                .orElseThrow(() ->
                    new ResourceNotFoundException("Inventory not found"));

        inventory.setAvailableQuantity(request.getAvailableQuantity());

        return mapToResponse(productRepository.save(product));
    }

    @Override
    @Transactional(readOnly = true)
    public ProductResponse getProductById(Long productId) {
        return mapToResponse(findProduct(productId));
    }

    @Override
    @Transactional(readOnly = true)
    public List<ProductResponse> getAllProducts() {

        return productRepository.findByEnabledTrue()
                .stream()
                .map(this::mapToResponse)
                .toList();
    }

    @Override
    @Transactional(readOnly = true)
    public List<ProductResponse> getAllProductsForAdmin() {

        return productRepository.findAll()
                .stream()
                .map(this::mapToResponse)
                .toList();
    }
    
    @Override
    @Transactional(readOnly = true)
    public List<ProductResponse> getProductsByCategory(Long categoryId) {

        return productRepository
                .findByCategory_CategoryIdAndEnabledTrue(categoryId)
                .stream()
                .map(this::mapToResponse)
                .toList();
    }

    @Override
    @Transactional(readOnly = true)
    public List<ProductResponse> searchProducts(String keyword) {

        return productRepository
                .findByProductNameContainingIgnoreCase(keyword)
                .stream()
                .filter(product ->
                    Boolean.TRUE.equals(product.getEnabled()))
                .map(this::mapToResponse)
                .toList();
    }

    @Override
    @Transactional
    public void enableProduct(Long productId) {

        Product product = findProduct(productId);
        product.setEnabled(true);

        productRepository.save(product);
    }

    @Override
    @Transactional
    public void disableProduct(Long productId) {

        Product product = findProduct(productId);
        product.setEnabled(false);

        productRepository.save(product);
    }

    private Product findProduct(Long productId) {

        return productRepository.findById(productId)
                .orElseThrow(() ->
                    new ResourceNotFoundException("Product not found"));
    }

    private Category findCategory(Long categoryId) {

        return categoryRepository.findById(categoryId)
                .orElseThrow(() ->
                    new ResourceNotFoundException("Category not found"));
    }

    private ProductResponse mapToResponse(Product product) {

        ProductResponse response = new ProductResponse();

        response.setProductId(product.getProductId());
        response.setProductName(product.getProductName());
        response.setDescription(product.getDescription());
        response.setPrice(product.getPrice());

        response.setCategoryId(
                product.getCategory().getCategoryId());

        response.setCategoryName(
                product.getCategory().getCategoryName());

        response.setEnabled(product.getEnabled());

        Integer quantity = inventoryRepository
                .findByProduct_ProductId(product.getProductId())
                .map(Inventory::getAvailableQuantity)
                .orElse(0);

        response.setAvailableQuantity(quantity);

        return response;
    }
}

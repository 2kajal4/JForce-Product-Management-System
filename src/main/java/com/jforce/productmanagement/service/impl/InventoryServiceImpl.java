
package com.jforce.productmanagement.service.impl;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.jforce.productmanagement.dto.request.InventoryRequest;
import com.jforce.productmanagement.entity.Inventory;
import com.jforce.productmanagement.entity.Product;
import com.jforce.productmanagement.exception.ResourceNotFoundException;
import com.jforce.productmanagement.repository.InventoryRepository;
import com.jforce.productmanagement.repository.ProductRepository;
import com.jforce.productmanagement.service.InventoryService;

@Service
public class InventoryServiceImpl implements InventoryService {

    private final InventoryRepository inventoryRepository;
    private final ProductRepository productRepository;

    public InventoryServiceImpl(InventoryRepository inventoryRepository,
                                ProductRepository productRepository) {
        this.inventoryRepository = inventoryRepository;
        this.productRepository = productRepository;
    }

    @Override
    @Transactional
    public void addInventory(InventoryRequest request) {

        Product product = productRepository.findById(request.getProductId())
                .orElseThrow(() ->
                    new ResourceNotFoundException("Product not found"));

        if (inventoryRepository.existsByProduct_ProductId(
                request.getProductId())) {
            throw new IllegalArgumentException(
                    "Inventory already exists for this product");
        }

        Inventory inventory = new Inventory();
        inventory.setProduct(product);
        inventory.setAvailableQuantity(request.getAvailableQuantity());

        inventoryRepository.save(inventory);
    }

    @Override
    @Transactional
    public void updateInventory(Long productId, InventoryRequest request) {

        Inventory inventory = inventoryRepository
                .findByProduct_ProductId(productId)
                .orElseThrow(() ->
                    new ResourceNotFoundException("Inventory not found"));

        if (request.getAvailableQuantity() < 0) {
            throw new IllegalArgumentException(
                    "Inventory quantity cannot be negative");
        }

        inventory.setAvailableQuantity(request.getAvailableQuantity());
        inventoryRepository.save(inventory);
    }

    @Override
    public Integer getAvailableQuantity(Long productId) {

        return inventoryRepository.findByProduct_ProductId(productId)
                .map(Inventory::getAvailableQuantity)
                .orElseThrow(() ->
                    new ResourceNotFoundException("Inventory not found"));
    }
}

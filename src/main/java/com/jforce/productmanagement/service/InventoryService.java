package com.jforce.productmanagement.service;

import com.jforce.productmanagement.dto.request.InventoryRequest;

public interface InventoryService {

    void addInventory(InventoryRequest request);

    void updateInventory(Long productId, InventoryRequest request);

    Integer getAvailableQuantity(Long productId);
}
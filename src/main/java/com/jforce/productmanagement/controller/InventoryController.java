
package com.jforce.productmanagement.controller;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import com.jforce.productmanagement.dto.request.InventoryRequest;
import com.jforce.productmanagement.service.InventoryService;

import jakarta.validation.Valid;

@RestController
@RequestMapping("/api/admin/inventory")
public class InventoryController {

    private final InventoryService inventoryService;

    public InventoryController(InventoryService inventoryService) {
        this.inventoryService = inventoryService;
    }

    @PostMapping
    public ResponseEntity<String> addInventory(
            @Valid @RequestBody InventoryRequest request) {

        inventoryService.addInventory(request);

        return ResponseEntity.status(HttpStatus.CREATED)
                .body("Inventory added successfully");
    }

    @PutMapping("/{productId}")
    public ResponseEntity<String> updateInventory(
            @PathVariable Long productId,
            @Valid @RequestBody InventoryRequest request) {

        inventoryService.updateInventory(productId, request);

        return ResponseEntity.ok("Inventory updated successfully");
    }

    @GetMapping("/{productId}")
    public ResponseEntity<Integer> getAvailableQuantity(
            @PathVariable Long productId) {

        return ResponseEntity.ok(
                inventoryService.getAvailableQuantity(productId));
    }
}

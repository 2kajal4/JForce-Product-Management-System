
package com.jforce.productmanagement.controller;

import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import com.jforce.productmanagement.dto.request.CartItemRequest;
import com.jforce.productmanagement.dto.response.CartResponse;
import com.jforce.productmanagement.security.CustomUserDetails;
import com.jforce.productmanagement.service.CartService;

import jakarta.validation.Valid;

@RestController
@RequestMapping("/api/user/cart")
public class CartController {

    private final CartService cartService;

    public CartController(CartService cartService) {
        this.cartService = cartService;
    }

    @GetMapping
    public ResponseEntity<CartResponse> getCart(
            @AuthenticationPrincipal CustomUserDetails user) {

        return ResponseEntity.ok(
                cartService.getCart(user.getUserId()));
    }

    @PostMapping("/items")
    public ResponseEntity<CartResponse> addItem(
            @AuthenticationPrincipal CustomUserDetails user,
            @Valid @RequestBody CartItemRequest request) {

        return ResponseEntity.ok(
                cartService.addItem(user.getUserId(), request));
    }

    @PutMapping("/items/{productId}")
    public ResponseEntity<CartResponse> updateItem(
            @AuthenticationPrincipal CustomUserDetails user,
            @PathVariable Long productId,
            @Valid @RequestBody CartItemRequest request) {

        return ResponseEntity.ok(
                cartService.updateItem(
                        user.getUserId(), productId, request));
    }

    @DeleteMapping("/items/{productId}")
    public ResponseEntity<String> removeItem(
            @AuthenticationPrincipal CustomUserDetails user,
            @PathVariable Long productId) {

        cartService.removeItem(user.getUserId(), productId);

        return ResponseEntity.ok("Item removed from cart successfully");
    }

    @DeleteMapping
    public ResponseEntity<String> clearCart(
            @AuthenticationPrincipal CustomUserDetails user) {

        cartService.clearCart(user.getUserId());

        return ResponseEntity.ok("Cart cleared successfully");
    }
}

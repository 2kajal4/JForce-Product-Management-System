package com.jforce.productmanagement.service;

import com.jforce.productmanagement.dto.request.CartItemRequest;
import com.jforce.productmanagement.dto.response.CartResponse;

public interface CartService {

    CartResponse getCart(Long userId);

    CartResponse addItem(Long userId, CartItemRequest request);

    CartResponse updateItem(Long userId, Long cartItemId, CartItemRequest request);

    void removeItem(Long userId, Long cartItemId);

    void clearCart(Long userId);
}
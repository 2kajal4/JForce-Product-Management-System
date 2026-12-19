package com.jforce.productmanagement.service;

import java.util.List;

import com.jforce.productmanagement.dto.request.CheckoutRequest;
import com.jforce.productmanagement.dto.response.OrderResponse;

public interface OrderService {

    OrderResponse checkout(Long userId, CheckoutRequest request);
    OrderResponse getOrderById(Long userId, Long orderId);

    List<OrderResponse> getUserOrders(Long userId);

    List<OrderResponse> getAllOrders();
}
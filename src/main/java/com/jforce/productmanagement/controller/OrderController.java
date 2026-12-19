
package com.jforce.productmanagement.controller;

import java.util.List;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import com.jforce.productmanagement.dto.request.CheckoutRequest;
import com.jforce.productmanagement.dto.response.OrderResponse;
import com.jforce.productmanagement.security.CustomUserDetails;
import com.jforce.productmanagement.service.OrderService;

import jakarta.validation.Valid;

@RestController
@RequestMapping("/api")
public class OrderController {

    private final OrderService orderService;

    public OrderController(OrderService orderService) {
        this.orderService = orderService;
    }

    // USER: Place order
    @PostMapping("/user/orders/checkout")
    public ResponseEntity<OrderResponse> checkout(
            @AuthenticationPrincipal CustomUserDetails user,
            @Valid @RequestBody CheckoutRequest request) {

        return ResponseEntity.status(HttpStatus.CREATED)
                .body(orderService.checkout(user.getUserId(), request));
    }

    // USER: View own orders
    @GetMapping("/user/orders")
    public ResponseEntity<List<OrderResponse>> getUserOrders(
            @AuthenticationPrincipal CustomUserDetails user) {

        return ResponseEntity.ok(
                orderService.getUserOrders(user.getUserId()));
    }

    // SUPER_ADMIN: View all orders
    @GetMapping("/super-admin/orders")
    public ResponseEntity<List<OrderResponse>> getAllOrders() {

        return ResponseEntity.ok(orderService.getAllOrders());
    }

    @GetMapping("/user/orders/{orderId}")
    public ResponseEntity<OrderResponse> getOrderById(
            @AuthenticationPrincipal CustomUserDetails user,
            @PathVariable Long orderId) {

        return ResponseEntity.ok(
                orderService.getOrderById(
                        user.getUserId(), orderId));
    }
}
